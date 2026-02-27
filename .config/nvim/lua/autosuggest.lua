local M = {}

local lorem_text = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."

local ns_id = vim.api.nvim_create_namespace("lorem_suggest")

local function show_suggestion()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row - 1 -- convert to 0-indexed

  vim.api.nvim_buf_set_extmark(0, ns_id, row, col, {
    virt_text = { { lorem_text, "Comment" } },
    virt_text_pos = "inline",
  })
end

local function accept_suggestion()
  vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { lorem_text })
end

local function clear_suggestion()
  vim.api.nvim_buf_clear_namespace(0, ns_id, 0, -1)
end
-- vim.keymap.set("i", "<C-j>", show_suggestion, { noremap = true, silent = true })
-- vim.keymap.set(
--   "i",
--   "<Tab>",
--   accept_suggestion,
--   { noremap = true, silent = true }
-- )

-- vim.keymap.set(
--   "i",
--   "<Esc>",
--   clear_suggestion,
--   { noremap = true, silent = true }
-- )

M.show = show_suggestion
M.accept = accept_suggestion
M.clear = clear_suggestion

return M
