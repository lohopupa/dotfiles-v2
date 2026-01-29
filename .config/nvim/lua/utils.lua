local M = {}

-- Helper function to split string into words
local function split_words(str)
  local words = {}
  
  -- Handle empty or whitespace-only strings
  if not str or str:match("^%s*$") then
    return words
  end
  
  -- Replace separators with spaces
  str = str:gsub("[-_]", " ")
  -- Split camelCase: lowercase followed by uppercase
  str = str:gsub("(%l)(%u)", "%1 %2")
  -- Split acronyms: uppercase followed by uppercase+lowercase
  str = str:gsub("(%u)(%u%l)", "%1 %2")
  -- Split numbers from letters: letter followed by number
  str = str:gsub("(%l)(%d)", "%1 %2")
  -- Split numbers from letters: number followed by letter  
  str = str:gsub("(%d)(%l)", "%1 %2")

  for word in str:gmatch("%S+") do
    -- Only add non-empty words
    if word and word ~= "" then
      table.insert(words, word:lower())
    end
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
  
  -- Handle empty word list
  if #words == 0 then
    return text
  end
  
  return table.concat(words, "_")
end

-- Convert to PascalCase
function M.to_pascal_case(text)
  local words = split_words(text)
  
  -- Handle empty word list
  if #words == 0 then
    return text
  end
  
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
  
  -- Handle empty word list
  if #words == 0 then
    return text
  end
  
  local result = { words[1] }

  for i = 2, #words do
    local capitalized = words[i]:sub(1, 1):upper() .. words[i]:sub(2)
    table.insert(result, capitalized)
  end

  return table.concat(result, "")
end

-- Helper function to replace word at cursor with precise boundary detection
function M._replace_word_at_cursor(original_word, new_word)
  -- Get current cursor position
  local cursor_line = vim.fn.line(".")
  local cursor_col = vim.fn.col(".")
  
  -- Get the current line
  local line = vim.api.nvim_get_current_line()
  
  -- Find word boundaries more precisely
  local word_start, word_end = M._find_word_boundaries(line, cursor_col, original_word)
  
  if word_start and word_end then
    -- Replace using precise boundaries (0-indexed for nvim_buf_set_text)
    vim.api.nvim_buf_set_text(0, cursor_line - 1, word_start - 1, cursor_line - 1, word_end, { new_word })
    
    -- Adjust cursor position to account for length difference
    local len_diff = string.len(new_word) - string.len(original_word)
    if cursor_col > word_start then
      -- If cursor was inside the word, place it at the end of the new word
      vim.fn.cursor(cursor_line, word_end + len_diff)
    end
  else
    -- Fallback to vim's ciw if boundary detection fails
    vim.cmd("normal! ciw")
    vim.cmd("normal! i" .. new_word)
    vim.cmd("normal! l")
  end
end

-- Helper function to find exact word boundaries on current line
function M._find_word_boundaries(line, cursor_col, word)
  -- Escape special pattern characters in the word
  local escaped_word = word:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
  
  -- Look for word boundaries around cursor position
  -- Word boundaries are defined as start of line, whitespace, or non-word characters
  local pattern = "()%f[%w]" .. escaped_word .. "%f[^%w]()"
  
  local start_pos = 1
  while true do
    local word_start, word_end = line:find(pattern, start_pos)
    if not word_start then
      break
    end
    
    -- Check if cursor is within this word occurrence
    if cursor_col >= word_start and cursor_col <= word_end then
      return word_start, word_end
    end
    
    start_pos = word_end + 1
  end
  
  -- If pattern matching fails, try a simpler approach
  -- Find the word that contains the cursor position
  local before_cursor = line:sub(1, cursor_col - 1)
  local at_and_after_cursor = line:sub(cursor_col)
  
  -- Find start of word (go backwards from cursor)
  local word_start = before_cursor:find("%w[%w]*$")
  if word_start then
    -- Find end of word (go forwards from start)
    local remaining = line:sub(word_start)
    local _, word_end_offset = remaining:find("^%w*")
    if word_end_offset then
      local word_end = word_start + word_end_offset - 1
      local found_word = line:sub(word_start, word_end)
      if found_word == word then
        return word_start, word_end
      end
    end
  end
  
  return nil, nil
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
          -- Use more precise word boundary detection
          M._replace_word_at_cursor(word, converted)
        end
      end

      vim.fn.setcurpos(save_pos)
      return
    end
  end

  -- Fallback to single cursor mode
  local word = vim.fn.expand("<cword>")
  if word and word ~= "" then
    local converted = converter_fn(word)
    M._replace_word_at_cursor(word, converted)
  end
end

-- Apply conversion to visual selection
function M.convert_selection(converter_fn)
  -- Get the start and end of visual selection
  local start_line = vim.fn.line("'<")
  local start_col = vim.fn.col("'<")
  local end_line = vim.fn.line("'>")
  local end_col = vim.fn.col("'>")

  -- Validate selection bounds
  if start_line < 1 or end_line < 1 or start_col < 1 or end_col < 1 then
    return
  end

  -- Get selected lines
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  if #lines == 0 then
    return
  end

  -- Extract the selected text with proper boundary handling
  local selected_text
  if start_line == end_line then
    -- Single line selection - handle inclusive end column properly
    selected_text = lines[1]:sub(start_col, end_col)
  else
    -- Multi-line selection
    if #lines == 1 then
      -- Edge case: only one line returned for multi-line selection
      selected_text = lines[1]:sub(start_col, end_col)
    else
      -- First line: from start_col to end of line
      lines[1] = lines[1]:sub(start_col)
      -- Last line: from beginning to end_col (inclusive)
      lines[#lines] = lines[#lines]:sub(1, end_col)
      selected_text = table.concat(lines, "\n")
    end
  end

  -- Don't convert empty selections
  if selected_text == "" then
    return
  end

  -- Convert the text
  local converted = converter_fn(selected_text)

  -- Replace using nvim_buf_set_text (0-indexed)
  -- Note: nvim_buf_set_text expects end_col to be exclusive, but vim's col() returns inclusive
  local end_col_exclusive = end_col
  if start_line == end_line then
    -- For single line, we need to make end_col exclusive
    end_col_exclusive = end_col + 1
    vim.api.nvim_buf_set_text(0, start_line - 1, start_col - 1, end_line - 1, end_col_exclusive - 1, { converted })
  else
    local converted_lines = vim.split(converted, "\n", { plain = true })
    vim.api.nvim_buf_set_text(0, start_line - 1, start_col - 1, end_line - 1, end_col, converted_lines)
  end
end

return M
