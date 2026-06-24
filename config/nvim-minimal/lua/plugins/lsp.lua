require("mason").setup()

require("blink.cmp").setup({
  keymap = { preset = "default" },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    documentation = { auto_show = false, auto_show_delay_ms = 500 },
  },
  sources = {
    default = { "lsp", "path", "snippets" },
  },
  snippets = { preset = "luasnip" },
  fuzzy = { implementation = "lua" },
  signature = { enabled = true },
})

require("fidget").setup()
require("inc_rename").setup()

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
}

local ensure_installed = vim.tbl_keys(servers)
vim.list_extend(ensure_installed, {
  "stylua",
  "gofumpt",
  "goimports",
  "scalafmt",
  "shfmt",
  "bash-language-server",
  "sqls",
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

-- Metals (Scala) — separate bootstrap, not mason-managed
local metals_config = require("metals").bare_config()
metals_config.capabilities = capabilities
metals_config.settings = {
  showImplicitArguments = true,
  showInferredType = true,
  showImplicitConversionsAndClasses = true,
}

local metals_augroup = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = metals_augroup,
  pattern = { "scala", "sbt" },
  callback = function()
    require("metals").initialize_or_attach(metals_config)
  end,
})

-- conform (formatting)
local conform_config = require("conform")
conform_config.setup({
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "gofumpt", "goimports" },
    scala = { "scalafmt" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    zsh = { "shfmt" },
  },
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
  },
})
