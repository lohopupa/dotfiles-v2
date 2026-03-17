local M = {}
-- Config
local MODEL = "qwen2.5-coder:7b"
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
local auto_enabled = true

local function log_entry(entry)
  local line = vim.fn.json_encode(entry) .. "\n"
  local f = io.open(LOG_FILE, "a")
  if f then
    f:write(line)
    f:close()
  end
end

-- 1. TreeSitter-aware context collection
local function get_ts_node_text(node, bufnr)
  if not node then
    return nil
  end
  local start_row, _, end_row, _ = node:range()
  local lines = vim.api.nvim_buf_get_lines(bufnr, start_row, end_row + 1, false)
  return table.concat(lines, "\n")
end

local function get_imports(bufnr, root, lang)
  local import_types = {
    -- covers most languages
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
  if #node_types == 0 then
    return ""
  end

  local results = {}
  -- Walk top-level children only (imports are always at file scope)
  for child in root:iter_children() do
    for _, t in ipairs(node_types) do
      if child:type() == t then
        local lines = vim.api.nvim_buf_get_lines(
          bufnr,
          (child:range()),
          (select(3, child:range())) + 1,
          false
        )
        table.insert(results, table.concat(lines, "\n"))
      end
    end
  end
  return table.concat(results, "\n")
end

-- Walk up the syntax tree to find the nearest meaningful scope
-- (function, method, class, block — whatever the language calls it)
local SCOPE_TYPES = {
  "function_definition", -- python
  "function_declaration", -- js/ts/c/cpp
  "method_definition", -- js/ts
  "method_declaration", -- java/cs
  "arrow_function", -- js/ts
  "function_item", -- rust
  "func_literal", -- go
  "function", -- lua / generic
  "local_function", -- lua
  "class_definition", -- python
  "class_declaration", -- js/ts/java
  "impl_item", -- rust
  "struct_item", -- rust
  "if_statement",
  "for_statement",
  "while_statement",
  "block",
}

local SCOPE_SET = {}
for _, t in ipairs(SCOPE_TYPES) do
  SCOPE_SET[t] = true
end

local function find_scope(node)
  local cur = node
  while cur do
    if SCOPE_SET[cur:type()] then
      return cur
    end
    cur = cur:parent()
  end
  return nil
end

local function get_context()
  local bufnr = vim.api.nvim_get_current_buf()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local cursor_row = row - 1 -- TS is 0-indexed

  -- Current line split at cursor
  local current_line = vim.api.nvim_get_current_line()
  local current_line_prefix = current_line:sub(1, col)
  local current_line_suffix = current_line:sub(col + 1)

  -- Try TreeSitter first
  local ok_parser, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok_parser or not parser then
    -- Fallback: plain line-based context
    local prefix_lines =
      vim.api.nvim_buf_get_lines(0, math.max(0, row - 15), row - 1, false)
    table.insert(prefix_lines, current_line_prefix)
    local suffix_lines = vim.api.nvim_buf_get_lines(0, row, row + 5, false)
    return table.concat(prefix_lines, "\n"),
      current_line_suffix .. "\n" .. table.concat(suffix_lines, "\n"),
      current_line_prefix
  end

  local tree = parser:parse()[1]
  local root = tree:root()
  local lang = parser:lang()

  -- Node under cursor
  local node_at_cursor =
    root:named_descendant_for_range(cursor_row, col, cursor_row, col)

  -- Nearest enclosing scope
  local scope = find_scope(node_at_cursor)

  local scope_text = ""
  local scope_start_row = 0
  if scope then
    scope_start_row = (scope:range())
    local scope_lines =
      vim.api.nvim_buf_get_lines(bufnr, scope_start_row, cursor_row, false)
    -- Replace the last line with only the prefix up to cursor
    if #scope_lines > 0 then
      scope_lines[#scope_lines] = current_line_prefix
    else
      table.insert(scope_lines, current_line_prefix)
    end
    scope_text = table.concat(scope_lines, "\n")
  else
    -- No scope found: fall back to 15 lines
    local prefix_lines =
      vim.api.nvim_buf_get_lines(0, math.max(0, row - 15), row - 1, false)
    table.insert(prefix_lines, current_line_prefix)
    scope_text = table.concat(prefix_lines, "\n")
  end

  -- Imports / top-level declarations as extra context header
  local imports = get_imports(bufnr, root, lang)

  -- Suffix: rest of current line + lines until end of scope (max 10)
  local scope_end_row = scope and (select(3, scope:range())) or (row + 5)
  local suffix_end = math.min(scope_end_row, row + 10)
  local suffix_lines = vim.api.nvim_buf_get_lines(bufnr, row, suffix_end, false)
  local suffix = current_line_suffix
  if #suffix_lines > 0 then
    suffix = suffix .. "\n" .. table.concat(suffix_lines, "\n")
  end

  -- Build final prefix: imports (if not already in scope) + scope
  local prefix
  if imports ~= "" and scope_start_row > 5 then
    -- imports are far above the scope, worth including
    prefix = imports .. "\n\n" .. scope_text
  else
    prefix = scope_text
  end

  return prefix, suffix, current_line_prefix
end

-- 2. Clear suggestion and kill any in-flight job
function M.clear()
  -- If there's a pending log entry that was never accepted, flush it now
  if M._pending_log then
    log_entry(M._pending_log)
    M._pending_log = nil
  end
  current_suggestion = ""
  vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
end

local function cancel_active_job()
  if active_job then
    pcall(vim.fn.jobstop, active_job)
    active_job = nil
  end
end
local function cursor_is_at_line_end()
  local line = vim.api.nvim_get_current_line()
  local _, col = unpack(vim.api.nvim_win_get_cursor(0))
  -- everything after cursor must be empty or only whitespace
  return line:sub(col + 1):match("^%s*$") ~= nil
end
-- 3. Async request to Ollama
-- 3. Async request to Ollama
function M.show_suggestion()
  cancel_active_job()
  M.clear()

  local prefix, suffix, current_line_prefix = get_context()

  if current_line_prefix:gsub("%s", ""):len() < MIN_TRIGGER_LEN then
    return
  end
  if ONLY_AT_LINE_END and not cursor_is_at_line_end() then
    return
  end
  -- Correct FIM tokens for qwen2.5-coder
  -- Do NOT put anything after <|fim_middle|> — that's where the model writes
  local prompt = string.format(
    "<|fim_prefix|>%s<|fim_suffix|>%s<|fim_middle|>",
    prefix,
    suffix
  )

  local body = vim.fn.json_encode({
    model = MODEL,
    prompt = prompt,
    stream = false,
    raw = true, -- bypass Ollama's chat template, use tokens as-is
    options = {
      stop = { "<|endoftext|>", "<|fim_pad|>", "\n" },
      num_predict = NUM_PREDICT,
      temperature = 0.1,
      top_p = 0.9,
    },
  })

  local request_prefix = prefix
  local request_suffix = suffix
  local request_start = vim.uv.hrtime() -- nanoseconds

  active_job = vim.fn.jobstart(
    { "curl", "-s", "-X", "POST", OLLAMA_URL, "-d", body },
    {
      stdout_buffered = true,
      on_stdout = function(_, data)
        active_job = nil
        if not data or #data == 0 or data[1] == "" then
          return
        end
        local ok, response = pcall(vim.fn.json_decode, table.concat(data))
        if not ok or not response or not response.response then
          return
        end

        local elapsed_ms = (vim.uv.hrtime() - request_start) / 1e6

        local suggestion = response.response
          :gsub("^%s+", "")
          :gsub("%s+$", "")
          :gsub("[\r\n].*", "")

        -- Log every response (accepted = false until user presses Tab)
        -- We store the entry reference so we can flip accepted later
        local entry = {
          timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"), -- UTC ISO-8601
          model = MODEL,
          filetype = vim.bo.filetype,
          filename = vim.fn.expand("%:t"),
          prefix = request_prefix,
          suffix = request_suffix,
          response = suggestion,
          raw_response = response.response,
          elapsed_ms = math.floor(elapsed_ms),
          -- Ollama eval stats when available
          eval_count = response.eval_count or nil,
          eval_duration = response.eval_duration or nil, -- nanoseconds
          tokens_per_s = (response.eval_count and response.eval_duration)
              and math.floor(
                response.eval_count / (response.eval_duration / 1e9)
              )
            or nil,
          accepted = false,
        }

        -- Keep pending entry so accept() can update it
        M._pending_log = entry

        if suggestion == "" then
          log_entry(entry) -- log even empty responses (useful to know)
          return
        end

        current_suggestion = suggestion

        vim.schedule(function()
          local r, c = unpack(vim.api.nvim_win_get_cursor(0))
          vim.api.nvim_buf_set_extmark(0, ns_id, r - 1, c, {
            virt_text = { { current_suggestion, "Comment" } },
            virt_text_pos = "inline",
          })
        end)
      end,
    }
  )
end

-- 4. Debounced auto-trigger
local function trigger_debounced()
  -- Cancel any pending timer
  if debounce_timer then
    debounce_timer:stop()
    debounce_timer:close()
    debounce_timer = nil
  end

  debounce_timer = vim.uv.new_timer()
  debounce_timer:start(DEBOUNCE_MS, 0, function()
    debounce_timer:close()
    debounce_timer = nil
    vim.schedule(M.show_suggestion)
  end)
end

-- 5. Accept suggestion
function M.accept()
  if current_suggestion == "" then
    return
  end
  -- Flush log with accepted = true
  if M._pending_log then
    M._pending_log.accepted = true
    log_entry(M._pending_log)
    M._pending_log = nil
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  vim.api.nvim_buf_set_text(
    0,
    row - 1,
    col,
    row - 1,
    col,
    { current_suggestion }
  )
  vim.api.nvim_win_set_cursor(0, { row, col + #current_suggestion })
  M.clear()
end

-- ── Keymaps ───────────────────────────────────────────────────────────────

-- Tab accepts; falls back to real Tab when no suggestion
vim.keymap.set("i", "<Tab>", function()
  if current_suggestion ~= "" then
    M.accept()
  else
    vim.api.nvim_feedkeys(
      vim.api.nvim_replace_termcodes("<Tab>", true, false, true),
      "n",
      false
    )
  end
end, { noremap = true, silent = true, desc = "Accept Ollama suggestion" })

-- Keep manual trigger as a fallback
-- vim.keymap.set(
--   "i",
--   "<C-j>",
--   M.show_suggestions,
--   { desc = "Ollama Suggest (manual)" }
-- )

-- ── Autocmds ──────────────────────────────────────────────────────────────

-- Auto-trigger on every insert-mode change (debounced)
vim.api.nvim_create_autocmd({ "TextChangedI", "InsertEnter" }, {
  callback = function()
    if auto_enabled then -- <-- guard
      trigger_debounced()
    end
  end,
})

-- Clear + cancel when leaving insert mode or moving cursor
vim.api.nvim_create_autocmd({ "CursorMovedI", "InsertLeave" }, {
  callback = function()
    cancel_active_job()
    -- Cancel pending timer too so a queued request doesn't fire after leave
    if debounce_timer then
      debounce_timer:stop()
      debounce_timer:close()
      debounce_timer = nil
    end
    M.clear()
  end,
})

local function set_auto(enabled)
  auto_enabled = enabled
  if not enabled then
    -- Clean up anything in-flight
    cancel_active_job()
    if debounce_timer then
      debounce_timer:stop()
      debounce_timer:close()
      debounce_timer = nil
    end
    M.clear()
  end
  vim.notify(
    "[ollama] auto-suggest " .. (enabled and "enabled" or "disabled"),
    vim.log.levels.INFO
  )
end

vim.api.nvim_create_user_command("Autosuggest", function(opts)
  local arg = opts.args:lower()
  if arg == "enable" then
    set_auto(true)
  elseif arg == "disable" then
    set_auto(false)
  elseif arg == "toggle" then
    set_auto(not auto_enabled)
  elseif arg == "lineend on" then
    ONLY_AT_LINE_END = true
    vim.notify("[ollama] line-end only: on", vim.log.levels.INFO)
  elseif arg == "lineend off" then
    ONLY_AT_LINE_END = false
    vim.notify("[ollama] line-end only: off", vim.log.levels.INFO)
  elseif arg == "lineend toggle" then
    ONLY_AT_LINE_END = not ONLY_AT_LINE_END
    vim.notify(
      "[ollama] line-end only: " .. (ONLY_AT_LINE_END and "on" or "off"),
      vim.log.levels.INFO
    )
  else
    vim.notify(
      "[ollama] usage: :Autosuggest enable|disable|toggle|lineend on|lineend off|lineend toggle",
      vim.log.levels.WARN
    )
  end
end, {
  nargs = "+", -- changed from 1 to + to allow "lineend on" etc.
  complete = function(arg_lead, cmd_line)
    local args = vim.split(cmd_line, "%s+")
    if #args == 2 then
      return { "enable", "disable", "toggle", "lineend" }
    elseif #args == 3 and args[2] == "lineend" then
      return { "on", "off", "toggle" }
    end
  end,
  desc = "Enable/disable/toggle Ollama auto-suggestions",
})

return M
