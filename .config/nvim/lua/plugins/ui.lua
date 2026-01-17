return {
  {
    "akinsho/bufferline.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("bufferline").setup({
        options = {
          mode = "buffers",
          diagnostics = "nvim_lsp",
          show_buffer_close_icons = true,
          show_close_icon = false,
          separator_style = "thin", -- or "slant", "thick", "padded_slant"
          offsets = {
            { filetype = "oil", text = "File Explorer", text_align = "center" },
          },
        },
      })
    end,
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      local wk = require("which-key")
      wk.setup({ delay = 300 })
      wk.add({
        { "<leader>g", group = "Git" },
        { "<leader>s", group = "Search" },
        { "<leader>l", group = "LSP" },
        { "<leader>p", group = "Problems" },
        { "<leader>m", group = "Marks" },
        { "<leader>b", group = "Buffers" },
      })
    end,
  },
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        view_options = {
          show_hidden = true,
        },
      })
    end,
  },
  {
    "folke/todo-comments.nvim",
    event = "VimEnter",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = { signs = false },
  },
  {
    "Ferouk/bearded-nvim",
    name = "bearded",
    priority = 1000,
    build = function()
      local doc = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "bearded", "doc")
      pcall(vim.cmd, "helptags " .. doc)
    end,
    config = function()
      require("bearded").setup({
        flavor = "monokai-reversed",
        transparent = false,
        bold = true,
        italic = true,
        dim_inactive = false,
        terminal_colors = true,
        on_highlights = function(set, palette, opts)
          set("Normal", { fg = palette.ui.default })
        end,
      })
      vim.cmd.colorscheme("bearded")
    end,
  },
}
