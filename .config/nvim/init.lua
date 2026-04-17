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

-- ============= keylogger ==============
local log_path = vim.fn.stdpath("data") .. "/keylog.txt"
local buf = ""
local ns = vim.api.nvim_create_namespace("keylog")

local function is_tracked_mode()
  local mode = vim.api.nvim_get_mode().mode
  -- n=normal, v=visual char, V=visual line, ^V=visual block
  return mode == "n" or mode == "v" or mode == "V" or mode == "\22"
end

local function flush()
  if buf == "" then return end
  local f = io.open(log_path, "a")
  if f then
    f:write(buf .. "\n")
    f:close()
  end
  buf = ""
end

local timer = nil
vim.on_key(function(key)
  if not is_tracked_mode() then return end
  local translated = vim.fn.keytrans(key)
  -- ignore internal terminal codes
  if translated:match("^<t_") then return end
  buf = buf .. translated
  buf = buf .. vim.fn.keytrans(key)
  if timer then timer:stop() end
  timer = vim.defer_fn(function()
    timer = nil
    flush()
  end, 300)
end, ns)

vim.api.nvim_create_autocmd({ "CursorMoved", "TextChanged" }, {
  callback = flush,
})

-- Flush when leaving normal OR any visual mode
vim.api.nvim_create_autocmd("ModeChanged", {
  pattern = { "n:*", "v:*", "V:*" },
  callback = flush,
})
