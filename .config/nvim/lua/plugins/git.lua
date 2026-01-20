return {
  -- Git signs in gutter
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },

  -- Lazygit integration
  {
    "kdheepak/lazygit.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- Diff viewer
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- Git commands (:Git blame, :Git commit, etc)
  {
    "tpope/vim-fugitive",
  },
  -- Conflict resolution with visual markers
  {
    "tronikelis/conflict-marker.nvim",
    lazy = false,
    config = function()
      require("conflict-marker").setup({
        highlights = true,
      })

      vim.api.nvim_set_hl(0, "ConflictOurs", { bg = "#3a4235" })
      vim.api.nvim_set_hl(0, "ConflictOursMarker", {
        bg = "#4a5545",
        fg = "#a6e22e",
        bold = true,
      })

      vim.api.nvim_set_hl(0, "ConflictTheirs", { bg = "#2f3842" })
      vim.api.nvim_set_hl(0, "ConflictTheirsMarker", {
        bg = "#3f4852",
        fg = "#66d9ef",
        bold = true,
      })

      vim.api.nvim_set_hl(0, "ConflictMid", {
        bg = "#3a3b35",
        fg = "#75715e",
        bold = true,
      })

      vim.api.nvim_set_hl(0, "ConflictBase", { bg = "#423842" })
      vim.api.nvim_set_hl(0, "ConflictBaseMarker", {
        bg = "#523852",
        fg = "#ae81ff",
        bold = true,
      })
    end,
  },
  {
    "refractalize/oil-git-status.nvim",
    dependencies = { "stevearc/oil.nvim" },
    config = function()
      require("oil-git-status").setup()
    end,
  },
}
