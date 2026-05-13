-- ============================================================================
-- Global Configuration
-- ============================================================================

local M = {}

M.line_length = 80

function M.setup()
  vim.g.mapleader = " "

  -- ============ GENERAL ============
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
  vim.opt.updatetime = 250
  vim.opt.swapfile = true
  vim.opt.directory = vim.fn.stdpath("data") .. "/swap//"
  vim.opt.pumheight = 5
  vim.opt.pumborder = "rounded"
  vim.lsp.enable({
    "gopls",
    "lua_ls",
    "omnisharp",
    "yamlls",
    "basedpyright",
    "ruff",
    "ts_ls", -- JS/TS (бывший tsserver)
    "clangd", -- C/C++
    "bashls", -- Bash
    "marksman", -- Markdown
    "sqls", -- SQL
    "basics_ls",
  })
  vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
  -- Clipboard (deferred to avoid startup issues)
  vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
  end)
end

return M
