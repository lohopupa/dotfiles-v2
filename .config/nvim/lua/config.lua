-- ============================================================================
-- Neovim Configuration Settings
-- ============================================================================

local M = {}

-- ============ GLOBAL CONSTANTS ============
M.line_length = 80

function M.setup()
  -- Leader key (MUST be before plugin loading)
  vim.g.mapleader = " "

  -- ============ GENERAL SETTINGS ============
  vim.opt.number = true
  vim.opt.relativenumber = true
  vim.opt.expandtab = true
  vim.opt.shiftwidth = 4
  vim.opt.tabstop = 2
  vim.opt.ignorecase = true
  vim.opt.smartcase = true
  vim.opt.cursorline = true
  vim.opt.scrolloff = 10
  vim.opt.confirm = true
  vim.opt.colorcolumn = tostring(M.line_length)
  vim.opt.list = true
  vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
  vim.opt.inccommand = "split"
  vim.opt.whichwrap:append("h,l")
  vim.opt.spell = false
  vim.opt.spelllang = { "en", "ru" }
  vim.opt.exrc = true
  vim.opt.secure = true
  -- vim.opt.have_nerd_font = true
  -- Better swap file handling
  vim.opt.updatetime = 250 -- Faster CursorHold events and swap file writing
  vim.opt.swapfile = true
  vim.opt.directory = vim.fn.stdpath("data") .. "/swap//" -- Store swap files in central location

  -- ============ CLIPBOARD ============
  -- Schedule clipboard setup to avoid startup issues
  vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
  end)
end

return M
