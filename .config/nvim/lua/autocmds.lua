-- ============================================
-- Neovim Autocommands
-- ============================================

local M = {}

function M.setup()
  -- ============ HIGHLIGHT ON YANK ============
  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup(
      "kickstart-highlight-yank",
      { clear = true }
    ),
    callback = function()
      vim.hl.on_yank()
    end,
  })

  -- ============ EXECUTE LINE COMMAND ============
  vim.api.nvim_create_user_command("ExecuteLine", function()
    local line = vim.fn.getline(".")
    local output = vim.fn.systemlist(line)
    vim.fn.append(vim.fn.line("."), output)
  end, {})
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "kulala",
    callback = function()
      vim.opt.foldlevel = 99
    end,
  })
end

return M
