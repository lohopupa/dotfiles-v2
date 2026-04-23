vim.pack.add({
    { src = "https://github.com/akinsho/bufferline.nvim.git" },
    { src = "https://github.com/folke/which-key.nvim.git" },
    { src = "https://github.com/stevearc/oil.nvim.git" },
    { src = "https://github.com/folke/todo-comments.nvim.git" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context.git" },
    { src = "https://github.com/Ferouk/bearded-nvim.git" },
    { src = "https://github.com/lukas-reineke/indent-blankline.nvim.git" },
})

require("bufferline").setup({
    options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        show_buffer_close_icons = true,
        show_close_icon = false,
        separator_style = "thin",
        offsets = {
            { filetype = "oil", text = "File Explorer", text_align = "center" },
        },
    },
})

require("which-key").setup({ delay = 300 })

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

require("todo-comments").setup({ signs = false })

require("treesitter-context").setup({
    enable = true,
    max_lines = 3,
    patterns = {
        default = {
            "class",
            "function",
            "method",
            "switch",
        },
    },
})

local doc =
    vim.fs.joinpath(vim.fn.stdpath("data"), "pack", "bearded", "doc")
pcall(vim.cmd, "helptags " .. doc)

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
        set("ColorColumn", { bg = "#25272D" })

        set("Search", { bg = "#3E4451", fg = "#ABB2BF", bold = true })
        set("IncSearch", { bg = "#E06C75", fg = "#282C34", bold = true })
        set("CurSearch", { bg = "#E06C75", fg = "#282C34", bold = true })

        set("Cursor", { bg = "#98C379", fg = "#282C34" })
        set("nCursor", { bg = "#98C379", fg = "#282C34" })
        set("vCursor", { bg = "#D19A66", fg = "#282C34" })
        set("iCursor", { bg = "#61AFEF", fg = "#282C34" })

        set("Visual", { bg = "#3E4451", fg = nil })
    end,
})
vim.cmd.colorscheme("bearded")

require("ibl").setup({
    indent = {
        char = "▏",
    },
    scope = {
        enabled = true,
    },
})