-- ── Mason ────────────────────────────────────────────────────
require("mason").setup()

-- ── blink.cmp ────────────────────────────────────────────────
require("blink.cmp").setup({
  keymap = { preset = "default" },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    documentation = { auto_show = false, auto_show_delay_ms = 500 },
  },
  sources = {
    default = { "lsp", "path", "snippets", "lazydev" },
    providers = {
      lazydev = {
        module = "lazydev.integrations.blink",
        score_offset = 100,
      },
    },
  },
  snippets = { preset = "luasnip" },
  fuzzy = { implementation = "lua" },
  signature = { enabled = true },
})

-- ── lazydev (Neovim API type hints in lua_ls) ────────────────
require("lazydev").setup()

-- ── Fidget (LSP progress UI) ─────────────────────────────────
require("fidget").setup()

-- ── inc-rename ───────────────────────────────────────────────
require("inc_rename").setup()

-- ── Diagnostics ──────────────────────────────────────────────
vim.diagnostic.config({
  update_in_insert = false,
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
    format = function(diagnostic)
      return diagnostic.message
    end,
  },
})

-- ── LSP server configs ───────────────────────────────────────
local config = require("config")
local capabilities = require("blink.cmp").get_lsp_capabilities()

local servers = {
  gopls = {
    settings = {
      gopls = {
        analyses = { unusedparams = true },
        staticcheck = true,
        gofumpt = true,
      },
    },
  },
  lua_ls = {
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
  },
  -- omnisharp = {
  --   cmd = {
  --     "dotnet",
  --     vim.fn.stdpath("data")
  --       .. "/mason/packages/omnisharp/libexec/OmniSharp.dll",
  --   },
  --   enable_roslyn_analyzers = true,
  --   enable_import_completion = true,
  --   organize_imports_on_format = true,
  -- },
  yamlls = {
    settings = {
      yaml = {
        schemas = {
          ["https://raw.githubusercontent.com/docker/cli/master/docs/reference/compose_file/compose.json"] = "docker-compose*.{yml,yaml}",
        },
        validate = true,
      },
    },
  },
  basedpyright = {
    settings = {
      basedpyright = {
        disableOrganizeImports = true,
        analysis = {
          typeCheckingMode = "standard",
        },
      },
    },
  },
}

local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  "stylua",
  "gofumpt",
  "goimports",
  "prettier",
  "csharpier",
  "typescript-language-server",
  "bash-language-server",
  "clangd",
  "marksman",
  "sqls",
  "basics-language-server",
  "dockerfile-language-server",
  "ruff",
})

require("mason-tool-installer").setup({
  ensure_installed = ensure_installed,
})

require("mason-lspconfig").setup({
  handlers = {
    function(server_name)
      local server = servers[server_name] or {}
      server.capabilities = vim.tbl_deep_extend(
        "force",
        {},
        capabilities,
        server.capabilities or {}
      )
      require("lspconfig")[server_name].setup(server)
    end,
  },
})

-- ── conform (formatting) ─────────────────────────────────────
local conform_config = require("conform")
conform_config.setup({
  formatters = {
    stylua = {
      prepend_args = {
        "--indent-type",
        "Spaces",
        "--indent-width",
        "2",
        "--column-width",
        tostring(config.line_length),
      },
    },
    prettier = {
      prepend_args = {
        "--use-tabs=false",
        "--tab-width=2",
        "--trailing-comma=none",
        "--print-width=" .. tostring(config.line_length),
      },
    },
    csharpier = {
      command = "dotnet-csharpier",
    },
  },
})
