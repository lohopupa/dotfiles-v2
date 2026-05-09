-- ============================================================================
-- Autocommands
-- ============================================================================

local DEVICE_NAME = "cx-2.4g-wireless-receiver"
local ENGLISH_LAYOUT = 0

local function get_current_layout()
  local output = vim.fn.system("hyprctl devices -j")
  local keyboards = vim.fn.json_decode(output)
  for _, kb in ipairs(keyboards.keyboards) do
    if kb.name == DEVICE_NAME then
      return kb.active_layout_index or ENGLISH_LAYOUT
    end
  end
  return ENGLISH_LAYOUT
end

local function switch_layout(layout)
  vim.fn.system("hyprctl switchxkblayout " .. DEVICE_NAME .. " " .. layout)
end

local M = {}

function M.setup()
  local insert_layout = get_current_layout()

  vim.api.nvim_create_autocmd("FileType", {
    callback = function()
      pcall(vim.treesitter.start)
    end,
  })
  -- ============ HIGHLIGHT ON YANK ============
  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight yanked text",
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
      vim.hl.on_yank()
    end,
  })

  -- -- ============ MODE CHANGE (keyboard layout) ============
  -- vim.api.nvim_create_autocmd("ModeChanged", {
  --   desc = "Switch keyboard layout on mode change",
  --   group = vim.api.nvim_create_augroup("mode-layout", { clear = true }),
  --   pattern = { "*:*" },
  --   callback = function()
  --     local mode = vim.api.nvim_get_mode().mode
  --
  --     if mode == "i" then
  --       if insert_layout ~= ENGLISH_LAYOUT then
  --         switch_layout(insert_layout)
  --       end
  --     else
  --       local current = get_current_layout()
  --       if mode == "n" or mode == "v" then
  --         insert_layout = current
  --       end
  --       if current ~= ENGLISH_LAYOUT then
  --         switch_layout(ENGLISH_LAYOUT)
  --       end
  --     end
  --   end,
  -- })
  --
  -- ============ FOLD LEVEL FOR KULALA ============
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "kulala",
    callback = function()
      vim.opt.foldlevel = 99
    end,
  })

  -- ============ QF WINDOW ============
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    command = "wincmd L",
  })

  -- ============ AUTO REVERT ============
  vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
    command = "silent! checktime"
  })

  -- ============ AUTO VENV ACTIVATION ============
  vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged" }, {
    callback = function()
      local cwd = vim.fn.getcwd()
      local venv = cwd .. "/.venv"
      if vim.fn.isdirectory(venv) == 1 then
        vim.env.VIRTUAL_ENV = venv
        vim.env.PATH = venv .. "/bin:" .. vim.env.PATH
        vim.g.python3_host_prog = venv .. "/bin/python"
        vim.notify("venv: " .. venv, vim.log.levels.INFO)
      end
    end,
  })

  -- ============ USER COMMANDS ============
  vim.api.nvim_create_user_command("ExecuteLine", function()
    local line = vim.fn.getline(".")
    local output = vim.fn.systemlist(line)
    vim.fn.append(vim.fn.line("."), output)
  end, {})
end

-- ============ AUTOSUGGEST AUTO COMMANDS ============
-- (moved from autosuggest.lua - these run the debounce logic)
local MODEL = "gemma4:e4b"
local OLLAMA_URL = "http://lab.lab:11434/api/generate"
local DEBOUNCE_MS = 50
local MIN_TRIGGER_LEN = 2
local ONLY_AT_LINE_END = true
local NUM_PREDICT = 40
local LOG_FILE = vim.fn.stdpath("data") .. "/ollama_suggestions.jsonl"

local ns_id = vim.api.nvim_create_namespace("ollama_suggest")
local current_suggestion = ""
local debounce_timer = nil
local active_job = nil
local auto_enabled = false
local pending_log = nil

-- Context collection (same as original)
local function get_ts_node_text(node, bufnr)
  if not node then return nil end
  local s, _, e = node:range()
  local lines = vim.api.nvim_buf_get_lines(bufnr, s, e + 1, false)
  return table.concat(lines, "\n")
end

local function get_imports(bufnr, root, lang)
  local import_types = {
    lua = { "require" },
    python = { "import_statement", "import_from_statement" },
    javascript = { "import_declaration", "import_statement" },
    typescript = { "import_declaration", "import_statement" },
    go = { "import_declaration" },
    rust = { "use_declaration" },
    c = { "preproc_include" },
    cpp = { "preproc_include" },
  }
  local node_types = import_types[lang] or {}
  if #node_types == 0 then return "" end
  local results = {}
  for child in root:iter_children() do
    for _, t in ipairs(node_types) do
      if child:type() == t then
        local lines = vim.api.nvim_buf_get_lines(bufnr, child:range(), select(3, child:range()) + 1, false)
        table.insert(results, table.concat(lines, "\n"))
      end
    end
  end
  return table.concat(results, "\n")
end

local SCOPE_SET = {}
for _, t in ipairs({ "function_definition", "function_declaration", "method_definition", "method_declaration", "arrow_function", "function_item", "func_literal", "function", "local_function", "class_definition", "class_declaration", "impl_item", "struct_item", "if_statement", "for_statement", "while_statement", "block" }) do
  SCOPE_SET[t] = true
end

local function find_scope(node)
  local cur = node
  while cur do
    if SCOPE_SET[cur:type()] then return cur end
    cur = cur:parent()
  end
  return nil
end

local function get_context()
  local bufnr = vim.api.nvim_get_current_buf()
  local row, col = vim.api.nvim_win_get_cursor(0)
  local cursor_row = row - 1

  local current_line = vim.api.nvim_get_current_line()
  local prefix_text = current_line:sub(1, col)
  local suffix_text = current_line:sub(col + 1)

  local ok_parser, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok_parser or not parser then
    local pl = vim.api.nvim_buf_get_lines(bufnr, math.max(0, row - 15), row - 1, false)
    table.insert(pl, prefix_text)
    local sl = vim.api.nvim_buf_get_lines(bufnr, row, row + 5, false)
    return table.concat(pl, "\n"),
      suffix_text .. "\n" .. table.concat(sl, "\n"),
      prefix_text
  end

  local tree = parser:parse()[1]
  local root = tree:root()
  local lang = parser:lang()
  local node_at_cursor = root:named_descendant_for_range(cursor_row, col, cursor_row, col)
  local scope = find_scope(node_at_cursor)

  local scope_text = ""
  local scope_start = 0
  if scope then
    scope_start = scope:range()
    local lines = vim.api.nvim_buf_get_lines(bufnr, scope_start, cursor_row, false)
    if #lines > 0 then
      lines[#lines] = prefix_text
    else
      table.insert(lines, prefix_text)
    end
    scope_text = table.concat(lines, "\n")
  else
    local pl = vim.api.nvim_buf_get_lines(bufnr, math.max(0, row - 15), row - 1, false)
    table.insert(pl, prefix_text)
    scope_text = table.concat(pl, "\n")
  end

  local imports = get_imports(bufnr, root, lang)
  local scope_end = scope and select(3, scope:range()) or (row + 5)
  local suffix_end = math.min(scope_end, row + 10)
  local sl = vim.api.nvim_buf_get_lines(bufnr, row, suffix_end, false)
  local suffix = suffix_text
  if #sl > 0 then
    suffix = suffix .. "\n" .. table.concat(sl, "\n")
  end

  local prefix = imports ~= "" and scope_start > 5 and (imports .. "\n\n" .. scope_text) or scope_text
  return prefix, suffix, prefix_text
end

-- Functions for autosuggest
local function log_entry(entry)
  local f = io.open(LOG_FILE, "a")
  if f then
    f:write(vim.fn.json_encode(entry) .. "\n")
    f:close()
  end
end

local function cancel_job()
  if active_job then
    pcall(vim.fn.jobstop, active_job)
    active_job = nil
  end
end

local function at_line_end()
  local line = vim.api.nvim_get_current_line()
  local _, c = vim.api.nvim_win_get_cursor(0)
  return line:sub(c + 1):match("^%s*$")
end

function M.show_suggestion()
  cancel_job()

  local prefix, suffix, prefix_text = get_context()
  if prefix_text:gsub("%s", ""):len() < MIN_TRIGGER_LEN then return end
  if ONLY_AT_LINE_END and not at_line_end() then return end

  local prompt = string.format("▂▁▁%s▂▂%s▂▁▁", prefix, suffix)

  local body = vim.fn.json_encode({
    model = MODEL,
    prompt = prompt,
    stream = false,
    raw = true,
    options = {
      stop = { '"', '\n', '  ' },
      num_predict = NUM_PREDICT,
      temperature = 0.1,
      top_p = 0.9,
    },
  })

  local req_start = vim.uv.hrtime()

  active_job = vim.fn.jobstart(
    { "curl", "-s", "-X", "POST", OLLAMA_URL, "-d", body },
    {
      stdout_buffered = true,
      on_stdout = function(_, data)
        active_job = nil
        if not data or #data == 0 or data[1] == "" then return end

        local ok, response = pcall(vim.fn.json_decode, table.concat(data))
        if not ok or not response or not response.response then return end

        local elapsed = (vim.uv.hrtime() - req_start) / 1e6

        local suggestion = response.response
          :gsub("^%s+", "")
          :gsub("%s+$", "")
          :gsub("[\r\n].*", "")

        local entry = {
          timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
          model = MODEL,
          filetype = vim.bo.filetype,
          filename = vim.fn.expand("%:t"),
          response = suggestion,
          raw_response = response.response,
          elapsed_ms = math.floor(elapsed),
          eval_count = response.eval_count,
          eval_duration = response.eval_duration,
          tokens_per_s = (response.eval_count and response.eval_duration)
            and math.floor(response.eval_count / (response.eval_duration / 1e9)),
          accepted = false,
        }

        pending_log = entry

        if suggestion == "" then
          log_entry(entry)
          return
        end

        current_suggestion = suggestion

        vim.schedule(function()
          local r, c = vim.api.nvim_win_get_cursor(0)
          vim.api.nvim_buf_set_extmark(0, ns_id, r - 1, c, {
            virt_text = { { current_suggestion, "Comment" } },
            virt_text_pos = "inline",
          })
        end)
      end,
    }
  )
end

function M.accept()
  if current_suggestion == "" then return end
  if pending_log then
    pending_log.accepted = true
    log_entry(pending_log)
    pending_log = nil
  end
  local row, col = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { current_suggestion })
  vim.api.nvim_win_set_cursor(0, { row, col + #current_suggestion })

  current_suggestion = ""
  vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
end

local function trigger_debounce()
  if debounce_timer then
    debounce_timer:stop()
    debounce_timer:close()
    debounce_timer = nil
  end

  debounce_timer = vim.uv.new_timer()
  debounce_timer:start(DEBOUNCE_MS, 0, function()
    debounce_timer:stop()
    debounce_timer:close()
    debounce_timer = nil
    vim.schedule(M.show_suggestion)
  end)
end

-- Autosuggest autocmds
vim.api.nvim_create_autocmd({ "TextChangedI", "InsertEnter" }, {
  callback = function()
    if auto_enabled then trigger_debounce() end
  end,
})

vim.api.nvim_create_autocmd({ "CursorMovedI", "InsertLeave" }, {
  callback = function()
    cancel_job()
    if debounce_timer then
      debounce_timer:stop()
      debounce_timer:close()
      debounce_timer = nil
    end
    current_suggestion = ""
    vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
  end,
})

-- Autosuggest user command
vim.api.nvim_create_user_command("Autosuggest", function(opts)
  local arg = opts.args:lower()
  if arg == "enable" then
    auto_enabled = true
    vim.notify("[ollama] auto-suggest enabled", vim.log.levels.INFO)
  elseif arg == "disable" then
    auto_enabled = false
    cancel_job()
    if debounce_timer then debounce_timer:stop(); debounce_timer:close(); debounce_timer = nil end
    current_suggestion = ""
    vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
    vim.notify("[ollama] auto-suggest disabled", vim.log.levels.INFO)
  elseif arg == "toggle" then
    auto_enabled = not auto_enabled
    if not auto_enabled then
      cancel_job()
      if debounce_timer then debounce_timer:stop(); debounce_timer:close(); debounce_timer = nil end
      current_suggestion = ""
      vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
    end
    vim.notify("[ollama] auto-suggest " .. (auto_enabled and "enabled" or "disabled"), vim.log.levels.INFO)
  elseif arg == "lineend on" then
    ONLY_AT_LINE_END = true
    vim.notify("[ollama] line-end: on", vim.log.levels.INFO)
  elseif arg == "lineend off" then
    ONLY_AT_LINE_END = false
    vim.notify("[ollama] line-end: off", vim.log.levels.INFO)
  elseif arg == "lineend toggle" then
    ONLY_AT_LINE_END = not ONLY_AT_LINE_END
    vim.notify("[ollama] line-end: " .. (ONLY_AT_LINE_END and "on" or "off"), vim.log.levels.INFO)
  else
    vim.notify("[ollama] usage: :Autosuggest enable|disable|toggle|lineend on/off/toggle", vim.log.levels.WARN)
  end
end, { nargs = "+" })

M.current_suggestion = current_suggestion

return M
