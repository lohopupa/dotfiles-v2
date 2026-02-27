-- ============================================
-- Neovim Main Configuration
-- ============================================

-- ============ BOOTSTRAP LAZY.NVIM ============
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ============ LOAD CONFIGURATION ============
require("config").setup()

-- ============ SETUP PLUGINS ============
require("lazy").setup("plugins")

-- ============ LOAD ADDITIONAL MODULES ============
require("utils") -- Utility functions (case conversion, etc)
require("autosuggest") -- Utility functions (case conversion, etc)
require("autocmds").setup() -- Autocommands

-- ============ LOAD KEYMAPS ============
-- Keymaps are loaded on VeryLazy to ensure all plugins are loaded first
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  callback = function()
    require("keymaps").setup()
  end,
})
