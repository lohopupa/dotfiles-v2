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
  {
    "tronikelis/conflict-marker.nvim",
    config = function()
      require("conflict-marker").setup()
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
