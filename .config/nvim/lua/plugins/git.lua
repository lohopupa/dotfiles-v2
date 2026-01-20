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

      -- Monokai reversed theme colors for conflict markers
      -- "Ours" section (current branch) - green theme
      vim.api.nvim_set_hl(0, "ConflictOurs", { 
        bg = "#49483e", 
        fg = "#f8f8f2" 
      })
      vim.api.nvim_set_hl(0, "ConflictOursMarker", {
        bg = "#a6e22e",
        fg = "#272822",
        bold = true,
      })

      -- "Theirs" section (incoming branch) - blue theme  
      vim.api.nvim_set_hl(0, "ConflictTheirs", { 
        bg = "#49483e", 
        fg = "#f8f8f2" 
      })
      vim.api.nvim_set_hl(0, "ConflictTheirsMarker", {
        bg = "#66d9ef",
        fg = "#272822",
        bold = true,
      })

      -- Middle separator - orange theme
      vim.api.nvim_set_hl(0, "ConflictMid", {
        bg = "#fd971f",
        fg = "#272822",
        bold = true,
      })

      -- Base section (common ancestor) - purple theme
      vim.api.nvim_set_hl(0, "ConflictBase", { 
        bg = "#49483e", 
        fg = "#f8f8f2" 
      })
      vim.api.nvim_set_hl(0, "ConflictBaseMarker", {
        bg = "#ae81ff",
        fg = "#272822",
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
