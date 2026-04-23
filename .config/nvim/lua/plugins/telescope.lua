vim.pack.add({
    { src = "https://github.com/nvim-telescope/telescope.nvim.git" },
    { src = "https://github.com/nvim-tree/nvim-web-devicons.git" },
})

require("telescope").setup({
    defaults = {
        file_ignore_patterns = {
            "node_modules",
            "^.git/",
            "^[.]venv/",
            "^venv/",
            "__pycache__",
            "%.pyc$",
            "^target/",
            "^build/",
            "^dist/",
            "%.o$",
            "%.class$",
            "^.next/",
            "^.nuxt/",
            "%.min%.js$",
        },
    },
    pickers = {
        find_files = {
            hidden = true,
        },
        buffers = {
            hidden = true,
        },
    },
})
require("telescope").load_extension("conflict_files")