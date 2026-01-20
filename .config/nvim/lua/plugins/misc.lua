return {
  { "brenoprata10/nvim-highlight-colors" },
  {
    "OXY2DEV/markview.nvim",
    lazy = false,
  },
  {
    "mistweaverco/kulala.nvim",
    ft = { "http", "rest" },
    opts = {
      global_keymaps = false,
      global_keymaps_prefix = "<leader>r",
      kulala_keymaps_prefix = "",
    },
  },
}
