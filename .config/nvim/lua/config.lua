-- ============================================================================
-- Neovim Configuration Settings
-- ============================================================================

local M = {}

-- ============ GLOBAL CONSTANTS ============
M.line_length = 80

function M.setup()
  -- Leader key (MUST be before lazy.setup)
  vim.g.mapleader = " "

  -- ============ GENERAL SETTINGS ============
  vim.opt.number = true
  vim.opt.relativenumber = true
  vim.opt.expandtab = true
  vim.opt.shiftwidth = 2
  vim.opt.tabstop = 2
  vim.opt.ignorecase = true
  vim.opt.smartcase = true
  vim.opt.cursorline = true
  vim.opt.scrolloff = 10
  vim.opt.confirm = true
  vim.opt.colorcolumn = tostring(M.line_length)

  -- ============ LIST CHARACTERS ============
  vim.opt.list = true
  vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

  -- ============ INCREMENTAL COMMAND PREVIEW ============
  vim.opt.inccommand = "split"

  -- ============ CLIPBOARD ============
  -- Schedule clipboard setup to avoid startup issues
  vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
  end)
end

return M
