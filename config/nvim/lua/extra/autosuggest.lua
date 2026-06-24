-- ============================================================================
-- Infill Autosuggest
-- ============================================================================

local M = {}

local INFILL_URL = "http://lab.lab:1234/infill"
local DEBOUNCE_MS = 50
local MIN_TRIGGER_LEN = 2
local ONLY_AT_LINE_END = true
local NUM_PREDICT = 128
local LOG_FILE = vim.fn.stdpath("data") .. "/infill_suggestions.jsonl"

local ns_id = vim.api.nvim_create_namespace("infill_suggest")
local current_suggestion = ""
local debounce_timer = nil
local active_job = nil
local auto_enabled = false
local pending_log = nil

-- Debug window
local debug_bufnr = nil
local debug_winid = nil
local debug_log = {}
local MAX_LOG_ENTRIES = 200
local debug_open = false

local function debug_log_add(entry)
  local ts = os.date("%H:%M:%S")
  table.insert(debug_log, { timestamp = ts, entry = entry })
  if #debug_log > MAX_LOG_ENTRIES then
    table.remove(debug_log, 1)
  end
  if debug_bufnr and vim.api.nvim_buf_is_valid(debug_bufnr) and render_debug_window then
    render_debug_window()
  end
end

local function render_debug_window()
  if not debug_bufnr or not vim.api.nvim_buf_is_valid(debug_bufnr) then return end
  local lines = {}
  for i, entry in ipairs(debug_log) do
    if #lines < 60 then
      table.insert(lines, entry.timestamp .. "  " .. entry.entry)
    end
  end
  table.sort(lines, function(a, b)
    local ta = a:match("^(%d%d:%d%d:%d%d)")
    local tb = b:match("^(%d%d:%d%d:%d%d)")
    return ta > tb
  end)
  vim.api.nvim_buf_set_lines(debug_bufnr, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(debug_bufnr, "modifiable", false)
end

local function open_debug_window()
  if debug_winid and vim.api.nvim_win_is_valid(debug_winid) then
    vim.api.nvim_win_close(debug_winid, true)
    debug_winid = nil
    debug_open = false
    return
  end

  debug_log = {}
  debug_bufnr = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(debug_bufnr, "filetype", "infill-debug")
  vim.api.nvim_buf_set_option(debug_bufnr, "modifiable", true)
  vim.api.nvim_buf_set_option(debug_bufnr, "buftype", "nofile")
  vim.api.nvim_buf_set_option(debug_bufnr, "bufhidden", "wipe")

  local w = math.floor(vim.o.columns * 0.4)
  vim.cmd("vsplit")
  debug_winid = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(debug_winid, debug_bufnr)
  vim.api.nvim_win_set_width(debug_winid, w)
  vim.api.nvim_win_set_option(debug_winid, "number", false)
  vim.api.nvim_win_set_option(debug_winid, "relativenumber", false)
  vim.api.nvim_win_set_option(debug_winid, "statuscolumn", "")
  vim.api.nvim_win_set_option(debug_winid, "spell", false)
  vim.api.nvim_win_set_option(debug_winid, "wrap", true)
  vim.api.nvim_win_set_option(debug_winid, "winhighlight", "Normal:NormalFloat,FloatBorder:NormalFloat")
  vim.api.nvim_win_set_option(debug_winid, "winfixwidth", true)
  vim.api.nvim_win_set_option(debug_winid, "cursorline", true)

  vim.api.nvim_win_set_cursor(debug_winid, { 1, 0 })

  local border_lines = {
    "┌ Debug — infill ──────────────────────────────────────────────────────────────┐",
  }
  local pad = string.rep(" ", 60 - #border_lines[1] + 1)
  table.insert(border_lines, ("│%s"):format(pad))
  vim.api.nvim_buf_set_lines(debug_bufnr, 0, 2, false, border_lines)
  vim.api.nvim_buf_set_option(debug_bufnr, "modifiable", false)

  debug_open = true
  debug_log_add("[init] debug window opened")
end

local function format_snippet(text, max_len)
  if not text then return "(nil)" end
  if max_len == nil then max_len = 300 end
  if #text > max_len then
    text = text:sub(1, max_len) .. "..."
  end
  return text:gsub("\n", "\\n"):gsub("\t", "→"):gsub("\r", "")
end

-- Context collection
local function get_project_files(bufnr)
  local current_buf = vim.api.nvim_buf_get_name(bufnr)
  if current_buf == "" then return {} end

  local files = {}
  local seen = {}

  local function add_file(path, text)
    if path == "" or seen[path] then return end
    seen[path] = true
    table.insert(files, { filename = vim.fn.fnamemodify(path, ":t"), text = text })
  end

  for _, other_buf in ipairs(vim.api.nvim_list_bufs()) do
    if other_buf ~= bufnr and vim.api.nvim_buf_is_loaded(other_buf) then
      local other_path = vim.api.nvim_buf_get_name(other_buf)
      if other_path ~= "" and vim.api.nvim_buf_get_option(other_buf, "modified") == false then
        local lines = vim.api.nvim_buf_get_lines(other_buf, 0, -1, false)
        add_file(other_path, table.concat(lines, "\n"))
      end
    end
  end

  local max_extra = 3
  local count = 0
  local cwd = vim.fn.getcwd()
  local escaped_cwd = cwd:gsub("\\", "\\\\"):gsub("'", "\\'")
  local handle = io.popen("find '" .. escaped_cwd .. "' -maxdepth 3 -type f 2>/dev/null | head -30")
  if handle then
    for fpath in handle:lines() do
      if count >= max_extra then break end
      if fpath ~= current_buf and not seen[fpath] then
        local fh = io.open(fpath, "r")
        if fh then
          local lines = {}
          local line_count = 0
          for line in fh:lines() do
            line_count = line_count + 1
            if line_count <= 200 then table.insert(lines, line) end
          end
          fh:close()
          add_file(fpath, table.concat(lines, "\n"))
          count = count + 1
        end
      end
    end
    handle:close()
  end

  return files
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
  local cursor = vim.api.nvim_win_get_cursor(0)
  local row, col = cursor[1], cursor[2]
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

  local input_extra = get_project_files(bufnr)
  return prefix, suffix, prefix_text, input_extra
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
  local cursor = vim.api.nvim_win_get_cursor(0)
  local c = cursor and cursor[2] or 0
  return line:sub(c + 1):match("^%s*$")
end

function M.show_suggestion(manual)
  cancel_job()

  local prefix, suffix, prefix_text, input_extra = get_context()
  if prefix_text:gsub("%s", ""):len() < MIN_TRIGGER_LEN then
    if manual and debug_open then debug_log_add("[skip] prefix too short: " .. #prefix_text .. " chars") end
    return
  end
  if ONLY_AT_LINE_END and not at_line_end() then
    if manual and debug_open then debug_log_add("[skip] not at line end") end
    return
  end

  if manual and debug_open then
    debug_log_add("[request] filetype=" .. vim.bo.filetype .. " | prefix=" .. format_snippet(prefix, 150) .. " | suffix=" .. format_snippet(suffix, 100))
    if #input_extra > 0 then
      for _, f in ipairs(input_extra) do
        debug_log_add("[extra] " .. f.filename .. " (" .. #f.text .. " bytes)")
      end
    else
      debug_log_add("[extra] none")
    end
  end

  local body = vim.fn.json_encode({
    input_prefix = prefix,
    input_suffix = suffix,
    input_extra = input_extra,
    prompt = "",
    n_predict = NUM_PREDICT,
    temperature = 0.2,
    stop = { '"', "\n" },
    stream = false,
  })

  local req_start = vim.uv.hrtime()

  if manual and debug_open then debug_log_add("[http] POST " .. INFILL_URL) end

  active_job = vim.fn.jobstart(
    { "curl", "-s", "-X", "POST", INFILL_URL, "-H", "Content-Type: application/json", "-d", body },
    {
      stdout_buffered = true,
      on_stdout = function(_, data)
        active_job = nil
        if not data or #data == 0 or data[1] == "" then
          if debug_open then debug_log_add("[error] empty response") end
          return
        end

        local ok, response = pcall(vim.fn.json_decode, table.concat(data))
        if not ok then
          if debug_open then debug_log_add("[error] json decode failed") end
          return
        end
        if not response then
          if debug_open then debug_log_add("[error] nil response") end
          return
        end

        local elapsed = (vim.uv.hrtime() - req_start) / 1e6

        if not response.content or response.content == "" then
          if debug_open then debug_log_add("[empty] no content (stop=" .. tostring(response.stop_type) .. " pred=" .. tostring(response.tokens_predicted or "?") .. ")") end
          return
        end

        local suggestion = response.content
          :gsub("^%s+", "")
          :gsub("%s+$", "")
          :gsub("[\r\n].*", "")

        if debug_open then
          local timings = response.timings and " predicted_ms=" .. string.format("%.0f", response.timings.predicted_ms or 0) or ""
          debug_log_add("[response] " .. format_snippet(suggestion, 200) .. " tokens_pred=" .. tostring(response.tokens_predicted or "?") .. " eval=" .. tostring(response.tokens_evaluated or "?") .. timings .. " " .. string.format("%.0f", elapsed) .. "ms")
        end

        local entry = {
          timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
          content = suggestion,
          filetype = vim.bo.filetype,
          filename = vim.fn.expand("%:t"),
          response = suggestion,
          elapsed_ms = math.floor(elapsed),
          tokens_predicted = response.tokens_predicted,
          tokens_evaluated = response.tokens_evaluated,
          predicted_ms = response.timings and response.timings.predicted_ms,
          accepted = false,
        }

        pending_log = entry

        if suggestion == "" then
          log_entry(entry)
          return
        end

        current_suggestion = suggestion

        vim.schedule(function()
          local cursor = vim.api.nvim_win_get_cursor(0)
          vim.api.nvim_buf_set_extmark(0, ns_id, (cursor[1] or 1) - 1, cursor[2] or 0, {
            virt_text = { { current_suggestion, "Comment" } },
            virt_text_pos = "inline",
          })
        end)
      end,
      on_stderr = function(_, data)
        if debug_open then debug_log_add("[curl err] " .. tostring(data[1] or "")) end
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
vim.api.nvim_create_user_command("Infill", function(opts)
  local arg = opts.args:lower()
  if arg == "enable" then
    auto_enabled = true
    vim.notify("[infill] auto-suggest enabled", vim.log.levels.INFO)
  elseif arg == "disable" then
    auto_enabled = false
    cancel_job()
    if debounce_timer then debounce_timer:stop(); debounce_timer:close(); debounce_timer = nil end
    current_suggestion = ""
    vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
    vim.notify("[infill] auto-suggest disabled", vim.log.levels.INFO)
  elseif arg == "toggle" then
    auto_enabled = not auto_enabled
    if not auto_enabled then
      cancel_job()
      if debounce_timer then debounce_timer:stop(); debounce_timer:close(); debounce_timer = nil end
      current_suggestion = ""
      vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
    end
    vim.notify("[infill] auto-suggest " .. (auto_enabled and "enabled" or "disabled"), vim.log.levels.INFO)
  elseif arg == "lineend on" then
    ONLY_AT_LINE_END = true
    vim.notify("[infill] line-end: on", vim.log.levels.INFO)
  elseif arg == "lineend off" then
    ONLY_AT_LINE_END = false
    vim.notify("[infill] line-end: off", vim.log.levels.INFO)
  elseif arg == "lineend toggle" then
    ONLY_AT_LINE_END = not ONLY_AT_LINE_END
    vim.notify("[infill] line-end: " .. (ONLY_AT_LINE_END and "on" or "off"), vim.log.levels.INFO)
  elseif arg == "debug" then
    open_debug_window()
    vim.notify("[infill] debug " .. (debug_open and "opened" or "closed"), vim.log.levels.INFO)
  elseif arg == "manual" then
    M.show_suggestion(true)
    vim.notify("[infill] manual trigger", vim.log.levels.INFO)
  elseif arg == "clear-debug" then
    debug_log = {}
    if debug_bufnr and vim.api.nvim_buf_is_valid(debug_bufnr) then
      vim.api.nvim_buf_set_lines(debug_bufnr, 0, -1, false, {})
    end
    vim.notify("[infill] debug log cleared", vim.log.levels.INFO)
  else
    vim.notify("[infill] usage: :Infill enable|disable|toggle|lineend on/off/toggle|debug|manual|clear-debug", vim.log.levels.WARN)
  end
end, { nargs = "+" })

M.current_suggestion = current_suggestion
M.debug_open = false
M.debug_log = debug_log
M._open_debug_window = open_debug_window
M._manual_trigger = function() M.show_suggestion(true) end

return M
