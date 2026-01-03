local M = {}

-- Helper function to split string into words
local function split_words(str)
  local words = {}
  str = str:gsub("[-_]", " ")
  str = str:gsub("(%l)(%u)", "%1 %2")
  str = str:gsub("(%u)(%u%l)", "%1 %2")

  for word in str:gmatch("%S+") do
    table.insert(words, word:lower())
  end

  return words
end

-- Convert to UPPER CASE
function M.to_upper(text)
  return text:upper()
end

-- Convert to lower case
function M.to_lower(text)
  return text:lower()
end

-- Convert to snake_case
function M.to_snake_case(text)
  local words = split_words(text)
  return table.concat(words, "_")
end

-- Convert to PascalCase
function M.to_pascal_case(text)
  local words = split_words(text)
  local result = {}

  for _, word in ipairs(words) do
    local capitalized = word:sub(1, 1):upper() .. word:sub(2)
    table.insert(result, capitalized)
  end

  return table.concat(result, "")
end

-- Convert to camelCase
function M.to_camel_case(text)
  local words = split_words(text)
  local result = { words[1] }

  for i = 2, #words do
    local capitalized = words[i]:sub(1, 1):upper() .. words[i]:sub(2)
    table.insert(result, capitalized)
  end

  return table.concat(result, "")
end

-- Apply conversion to word under cursor (normal mode)
function M.convert_word(converter_fn)
  local save_pos = vim.fn.getcurpos()

  -- Check if vim-visual-multi is active and has multiple cursors
  if vim.fn.exists("*vm#get") == 1 then
    local ok, vm = pcall(vim.fn["vm#get"])
    if ok and vm and not vim.tbl_isempty(vm or {}) then
      -- Get all cursors and apply conversion to each
      local cursors = vm.cursors:all()

      for _, cursor in ipairs(cursors) do
        vim.fn.cursor(cursor.line, cursor.column)
        local word = vim.fn.expand("<cword>")
        if word and word ~= "" then
          local converted = converter_fn(word)
          vim.cmd("normal! ciw" .. converted)
        end
      end

      vim.fn.setcurpos(save_pos)
      return
    end
  end

  -- Fallback to single cursor mode
  local word = vim.fn.expand("<cword>")
  local converted = converter_fn(word)
  vim.cmd("normal! ciw" .. converted)
end -- Apply conversion to visual selection
function M.convert_selection(converter_fn)
  -- Get the start and end of visual selection
  local start_line = vim.fn.line("'<")
  local start_col = vim.fn.col("'<")
  local end_line = vim.fn.line("'>")
  local end_col = vim.fn.col("'>")

  -- Get selected lines
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  if #lines == 0 then
    return
  end

  -- Extract the selected text
  local selected_text
  if #lines == 1 then
    selected_text = lines[1]:sub(start_col, end_col)
  else
    lines[1] = lines[1]:sub(start_col)
    lines[#lines] = lines[#lines]:sub(1, end_col)
    selected_text = table.concat(lines, "\n")
  end

  -- Convert the text
  local converted = converter_fn(selected_text)

  -- Replace using nvim_buf_set_text (0-indexed)
  if start_line == end_line then
    vim.api.nvim_buf_set_text(0, start_line - 1, start_col - 1, end_line - 1, end_col, { converted })
  else
    local converted_lines = vim.split(converted, "\n")
    vim.api.nvim_buf_set_text(0, start_line - 1, start_col - 1, end_line - 1, end_col, converted_lines)
  end
end

return M
