-- ============ VIM SETTINGS & OPTIONS ============

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Indentation
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- UI
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.inccommand = "split"

-- Behavior
vim.o.confirm = true
vim.o.undofile = true

-- Nerd font detection
vim.g.have_nerd_font = true

-- Schedule clipboard setup for later
vim.schedule(function()
  vim.o.clipboard = "unnamedplus"
end)

-- Leader key (MUST be set before lazy.setup)
vim.g.mapleader = " "
