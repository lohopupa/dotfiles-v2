local config = require("config")

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "gofumpt", "goimports" },
    python = { "ruff_fix", "ruff_format" },
    json = { "prettier" },
    jsonc = { "prettier" },
    yaml = { "prettier" },
    markdown = { "prettier" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    html = { "prettier" },
    css = { "prettier" },
    cs = { "csharpier" },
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
    ruff_fix = {
      prepend_args = {
        "--unsafe-fixes",
      },
    },
    ruff_format = {
      prepend_args = {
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
