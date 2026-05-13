local config = require("config")

-- ── Mason ────────────────────────────────────────────────────
require("mason").setup()

require("mason-tool-installer").setup({
  ensure_installed = {
    "gopls",
    "lua-language-server",
    "omnisharp",
    "yaml-language-server",
    "basics-language-server",
    "basedpyright",
    "typescript-language-server",
    "bash-language-server",
    "clangd",
    "dockerfile-language-server",
    "ruff",


    "stylua",
    "gofumpt",
    "goimports",
    "black",
    "prettier",
    "csharpier",
    "shfmt",
    "marksman",
    "sqls",
    "yaml-language-server",
    "prettier",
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
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  } or {},
  virtual_text = {
    source = "if_many",
    spacing = 2,
    format = function(d)
      return d.message
    end,
  },
})

-- ── LSP server configs ───────────────────────────────────────
-- nvim-lspconfig (kept in rtp) provides default cmd/filetypes/root_markers
-- vim.lsp.config() only needs to set your custom overrides on top.

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      analyses = { unusedparams = true },
      staticcheck = true,
      gofumpt = true,
    },
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      completion = { callSnippet = "Replace" },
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
  enable_roslyn_analyzers = true,
  enable_import_completion = true,
  organize_imports_on_format = true,
})

vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemaStore = {
        -- Отключаем встроенную поддержку, чтобы использовать плагин
        enable = false,
        avoidTypeError = true,
      },
      -- Подключаем схемы из плагина
      schemas = require("schemastore").yaml.schemas(),
      validate = true,
    },
  },
})

-- Markdown
vim.lsp.config("marksman", {})

-- SQL (требует установленного sqls в системе через Mason)
vim.lsp.config("sqls", {
  on_attach = function(client, bufnr)
    -- Опционально: можно добавить бинд для выбора БД
    require("sqls").on_attach(client, bufnr)
  end,
})
-- Python (Pyright)
vim.lsp.config("basedpyright", {
    settings = {
        basedpyright = {
            disableOrganizeImports = true,
            analysis = {
                typeCheckingMode = "standard",
                -- ignore = { "*" }
            },
        },
    },
})
vim.lsp.config("ruff", {
    on_attach = function(client)
        client.server_capabilities.hoverProvider = false
        client.server_capabilities.documentFormattingProvider = false
    end,
})
-- JS/TS/JSX/TSX (vtsls или tsserver)
vim.lsp.config("ts_ls", {})

-- C/C++
vim.lsp.config("clangd", {})

-- Bash
vim.lsp.config("bashls", {})

vim.lsp.config("basics_ls", {
    init_options = {
        pathCompletionEnabled = true,
        bufferWordsEnabled = true,  -- optional
    },
})
