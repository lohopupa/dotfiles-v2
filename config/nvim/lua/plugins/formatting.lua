local config = require("config")

require("conform").setup({
  formatters_by_ft = {
    lua        = { "stylua" },
    go         = { "gofumpt", "goimports" },
    python     = { "black" },
    json       = { "prettier" },
    jsonc      = { "prettier" },
    yaml       = { "prettier" },
    markdown   = { "prettier" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    html       = { "prettier" },
    css        = { "prettier" },
    cs         = { "csharpier" },
  },
  formatters = {
    stylua = {
      prepend_args = {
        "--indent-type", "Spaces",
        "--indent-width", "2",
        "--column-width", tostring(config.line_length),
      },
    },
    black = {
      command = "black",
      args = {
        "--line-length=" .. tostring(config.line_length),
        "--quiet",
        "-",
      },
      stdin = true,
    },
    ruff = {
      command = "ruff",
      args = {
        "check", "--fix", "--unsafe-fixes",
        "--stdin-filename", "$FILENAME", "-",
      },
      stdin = true,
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
