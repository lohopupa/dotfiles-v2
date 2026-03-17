return {
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    config = function()
      require("multicursor-nvim").setup()
    end,
  },
  { "yochem/jq-playground.nvim" },
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    opts = {
      ensure_installed = { "python" },
      highlight = { enable = true },
    },
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup()
    end,
  },
  {
    "echasnovski/mini.nvim",
    config = function()
      require("mini.trailspace").setup()
      require("mini.align").setup({
        mappings = {
          start = "<leader>a",
          start_with_preview = "<leader>A",
        },
      })
      require("mini.ai").setup({ n_lines = 500 })
      require("mini.surround").setup()
      local statusline = require("mini.statusline")
      statusline.setup({ use_icons = vim.g.have_nerd_font })

      statusline.active = function()
        local macro = (function()
          local reg = vim.fn.reg_recording()
          return reg ~= "" and ("  @" .. reg) or ""
        end)()

        local venv = (function()
          local v = vim.env.VIRTUAL_ENV
          return v and (" " .. vim.fn.fnamemodify(v, ":h:t")) or ""
        end)()

        local diagnostics = (function()
          local e =
            #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
          local w =
            #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN })
          local out = ""
          if e > 0 then
            out = out .. " " .. e .. " "
          end
          if w > 0 then
            out = out .. " " .. w .. " "
          end
          return out
        end)()

        local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
        local git = MiniStatusline.section_git({ trunc_width = 75 })
        local filename = MiniStatusline.section_filename({ trunc_width = 140 })
        local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })

        return MiniStatusline.combine_groups({
          { hl = mode_hl, strings = { mode, macro } },
          { hl = "MiniStatuslineDevinfo", strings = { git } },
          "%<", -- truncate point
          { hl = "MiniStatuslineFilename", strings = { filename } },
          "%=", -- right align everything after
          {
            hl = "MiniStatuslineDevinfo",
            strings = { diagnostics, wordcount, venv },
          },
          { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
          { hl = mode_hl, strings = { "%2l:%-2v" } },
        })
      end
    end,
  },
  {
    "jiaoshijie/undotree",
    opts = {},
  },
  -- {
  --   "folke/flash.nvim",
  --   event = "VeryLazy",
  --   opts = {},
  -- },

  -- Trouble - diagnostics list
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      position = "right",
      width = 50,
    },
  },

  -- Neogen - docstring generator
  {
    "danymat/neogen",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
      snippet_engine = "luasnip",
    },
  },
}
