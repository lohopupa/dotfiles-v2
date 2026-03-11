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
        -- Main groups
        { "<leader>g", group = "Git" },
        { "<leader>s", group = "Search" },
        { "<leader>l", group = "LSP" },
        { "<leader>p", group = "Problems" },
        { "<leader>m", group = "Marks/Bookmarks" },
        { "<leader>b", group = "Buffers" },
        { "<leader>t", group = "Toggle/Transform" },
        { "<leader>u", group = "Undo Tree" },

        -- Top-level keymaps
        { "<leader>.", desc = "File explorer" },
        { "<leader>/", desc = "Search in file" },
        { "<leader>e", desc = "Execute line" },
        { "<leader>v", desc = "Start selection" },
        { "<leader>V", desc = "Shrink selection" },
        { "<leader>x", desc = "Make file executable (Oil)" },

        -- LSP group keymaps
        { "<leader>lh", desc = "Hover" },
        { "<leader>ld", desc = "Line diagnostics" },
        { "<leader>lf", desc = "Format" },

        -- Search group keymaps
        { "<leader>sf", desc = "Search files" },
        { "<leader>sg", desc = "Search grep" },
        { "<leader>ss", desc = "Search in file" },
        { "<leader>sy", desc = "Search symbols" },
        { "<leader>sY", desc = "Search workspace symbols" },
        { "<leader>sb", desc = "Search buffers" },

        -- Git group keymaps
        { "<leader>gg", desc = "LazyGit" },
        { "<leader>gn", desc = "Next hunk" },
        { "<leader>gp", desc = "Prev hunk" },
        { "<leader>gs", desc = "Stage hunk" },
        { "<leader>gu", desc = "Undo stage hunk" },
        { "<leader>gP", desc = "Preview hunk" },
        { "<leader>gB", desc = "Blame line" },
        { "<leader>gD", desc = "Diff view" },
        { "<leader>gq", desc = "Close diff view" },
        { "<leader>gb", desc = "Go back" },
        { "<leader>gf", desc = "Go forward" },

        -- Git conflict resolution
        { "<leader>gc", group = "Conflicts" },
        { "<leader>gco", desc = "Accept ours (current)" },
        { "<leader>gct", desc = "Accept theirs (incoming)" },
        { "<leader>gcb", desc = "Accept both" },
        { "<leader>gcn", desc = "Accept none" },
        { "<leader>gcj", desc = "Next conflict" },
        { "<leader>gck", desc = "Prev conflict" },
        { "]x", desc = "Next conflict" },
        { "[x", desc = "Prev conflict" },

        -- Problems group keymaps
        { "<leader>pn", desc = "Next problem" },
        { "<leader>pp", desc = "Prev problem" },
        { "<leader>pl", desc = "Problems list" },

        -- Marks/Bookmarks group keymaps
        { "<leader>ma", desc = "Add bookmark" },
        { "<leader>ml", desc = "List bookmarks" },

        -- Buffer group keymaps
        { "<leader>bn", desc = "Next buffer" },
        { "<leader>bp", desc = "Prev buffer" },
        { "<leader>bx", desc = "Close buffer" },
        { "<leader>bX", desc = "Close buffer (force)" },
        { "<leader>be", desc = "New empty buffer" },

        -- Toggle/Transform group keymaps
        { "<leader>th", desc = "Toggle Inlay Hints" },
        { "<leader>tu", desc = "To UPPER" },
        { "<leader>tl", desc = "To lower" },
        { "<leader>ts", desc = "To snake_case" },
        { "<leader>tp", desc = "To PascalCase" },
        { "<leader>tc", desc = "To camelCase" },

        -- Multi-cursor keymaps (visual mode compatible)
        { "mm", desc = "VM: Find next occurrence" },
        { "mj", desc = "VM: Add cursor down" },
        { "mk", desc = "VM: Add cursor up" },
        { "ma", desc = "VM: Select all occurrences" },

        -- LSP goto keymaps
        { "grd", desc = "LSP: Goto Definition" },
        { "grr", desc = "LSP: Goto References" },
        { "gri", desc = "LSP: Goto Implementation" },
        { "grt", desc = "LSP: Goto Type Definition" },
        { "grD", desc = "LSP: Goto Declaration" },
        { "grn", desc = "LSP: Rename" },
        { "gra", desc = "LSP: Code Action" },
        { "gO", desc = "LSP: Document Symbols" },
        { "gW", desc = "LSP: Workspace Symbols" },

        -- Buffer navigation
        { "<Tab>", desc = "Next buffer" },
        { "<S-Tab>", desc = "Prev buffer" },

        -- Search centering (these are automatic, but good to document)
        { "n", desc = "Next search (centered)" },
        { "N", desc = "Prev search (centered)" },
        { "*", desc = "Search word (centered)" },
        { "#", desc = "Search word back (centered)" },


        { "<leader>x", group = "Trouble" },
        { "<leader>n", group = "Neogen" },
      })
    end,
  },
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        default_file_explorer = true,
        columns = { "icon" },
        skip_confirm_for_simple_edits = true,
        watch_for_changes = true,
        is_hidden_file = function(name, bufnr)
          local dir = require("oil").get_current_dir(bufnr)
          if not dir then
            return false
          end
          local git_cmd = string.format(
            "cd %s && git check-ignore -q '%s' 2>/dev/null",
            vim.fn.shellescape(dir),
            name
          )
          vim.fn.system(git_cmd)
          return vim.v.shell_error == 0
        end,
        view_options = {
          show_hidden = true,
        },
        git = {
          add = function(path)
            return false
          end,
          mv = function(src_path, dest_path)
            return true
          end,
          rm = function(path)
            return true
          end,
        },
        win_options = {
          signcolumn = "yes:2",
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
    "nvim-treesitter/nvim-treesitter-context",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("treesitter-context").setup({
        enable = true,
        max_lines = 3,
        -- trim_scope = "outer",
        patterns = {
          default = {
            "class",
            "function",
            "method",
            -- "for",
            -- "while",
            -- "if",
            "switch",
            -- "case",
          },
        },
      })
    end,
  },
  {
    "Ferouk/bearded-nvim",
    name = "bearded",
    priority = 1000,
    build = function()
      local doc =
        vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "bearded", "doc")
      pcall(vim.cmd, "helptags " .. doc)
    end,
    config = function()
      local config = require("config")
      require("bearded").setup({
        flavor = "monokai-reversed",
        transparent = false,
        bold = true,
        italic = true,
        dim_inactive = false,
        terminal_colors = true,
        on_highlights = function(set, palette, opts)
          set("Normal", { fg = palette.ui.default })
          set("ColorColumn", { bg = "#25272D" }) -- Change this hex color to your preference

          -- Search highlighting - using monokai-reversed theme compatible colors
          set("Search", { bg = "#3E4451", fg = "#ABB2BF", bold = true }) -- Subtle gray background
          set("IncSearch", { bg = "#E06C75", fg = "#282C34", bold = true }) -- Red accent for current match
          set("CurSearch", { bg = "#E06C75", fg = "#282C34", bold = true }) -- Current search match

          -- Cursor - using monokai-style accent colors but more subtle
          set("Cursor", { bg = "#98C379", fg = "#282C34" }) -- Green cursor (monokai green)
          set("nCursor", { bg = "#98C379", fg = "#282C34" }) -- Normal mode cursor
          set("vCursor", { bg = "#D19A66", fg = "#282C34" }) -- Visual mode cursor (orange)
          set("iCursor", { bg = "#61AFEF", fg = "#282C34" }) -- Insert mode cursor (blue)

          -- Visual selection - darker than search
          set("Visual", { bg = "#3E4451", fg = nil }) -- Consistent with search but darker
        end,
      })
      vim.cmd.colorscheme("bearded")
    end,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = {
      indent = {
        char = "▏", -- or "│", "▎", etc.
      },
      scope = {
        enabled = true,
      },
    },
  },
}
