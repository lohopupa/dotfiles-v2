local config = require("config")

-- ── Mason ────────────────────────────────────────────────────
require("mason").setup()

require("mason-tool-installer").setup({
  ensure_installed = {
    -- LSP servers (mason package names)
    "gopls",
    "lua-language-server",
    "omnisharp",
    "yaml-language-server",
    -- Formatters
    "stylua",
    "gofumpt",
    "goimports",
    "black",
    "prettier",
    "csharpier",
  },
})

-- ── lazydev (Neovim API type hints in lua_ls) ────────────────
require("lazydev").setup()

-- ── Fidget (LSP progress UI) ─────────────────────────────────
require("fidget").setup()

-- ── inc-rename ───────────────────────────────────────────────
require("inc_rename").setup()

-- ── Diagnostics ──────────────────────────────────────────────
vim.diagnostic.config({
  severity_sort = true,
  float = { border = "rounded", source = "if_many" },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN]  = "󰀪 ",
      [vim.diagnostic.severity.INFO]  = "󰋽 ",
      [vim.diagnostic.severity.HINT]  = "󰌶 ",
    },
  } or {},
  virtual_text = {
    source  = "if_many",
    spacing = 2,
    format  = function(d) return d.message end,
  },
})

-- ── LSP server configs ───────────────────────────────────────
-- nvim-lspconfig (kept in rtp) provides default cmd/filetypes/root_markers
-- vim.lsp.config() only needs to set your custom overrides on top.

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      analyses    = { unusedparams = true },
      staticcheck = true,
      gofumpt     = true,
    },
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      completion  = { callSnippet = "Replace" },
      diagnostics = { globals = { "vim" } },
      format = {
        enable = true,
        defaultConfig = {
          max_line_length = tostring(config.line_length),
        },
      },
    },
  },
})

vim.lsp.config("omnisharp", {
  cmd = {
    "dotnet",
    vim.fn.stdpath("data") .. "/mason/packages/omnisharp/libexec/OmniSharp.dll",
  },
  enable_roslyn_analyzers    = true,
  enable_import_completion   = true,
  organize_imports_on_format = true,
})

vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemas = {
        ["https://raw.githubusercontent.com/docker/cli/master/docs/reference/compose_file/compose.json"] = "docker-compose*.{yml,yaml}",
      },
      validate = true,
    },
  },
})

