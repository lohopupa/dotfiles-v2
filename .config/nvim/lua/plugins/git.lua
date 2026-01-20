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

      vim.api.nvim_set_hl(
        0,
        "ConflictOursMarker",
        { bg = "#678155", fg = "#CFD2DD" }
      )
      vim.api.nvim_set_hl(0, "ConflictOurs", { bg = "#3B463C", fg = "#CFD2DD" })
      vim.api.nvim_set_hl(
        0,
        "ConflictTheirs",
        { bg = "#324650", fg = "#CFD2DD" }
      )
      vim.api.nvim_set_hl(
        0,
        "ConflictTheirsMarker",
        { bg = "#4C7D88", fg = "#CFD2DD" }
      )
      vim.api.nvim_set_hl(0, "ConflictMid", { bg = "#BC9867", fg = "#BCC0CD" })

      vim.api.nvim_set_hl(0, "ConflictBase", { bg = "#ff0000", fg = "#f8f8f2" })
      vim.api.nvim_set_hl(
        0,
        "ConflictBaseMarker",
        { bg = "#ff0000", fg = "#f8f8f2" }
      )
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
