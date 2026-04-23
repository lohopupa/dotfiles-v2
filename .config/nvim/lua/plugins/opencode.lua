vim.pack.add({
    { src = "https://github.com/sudo-tee/opencode.nvim.git" },
    { src = "https://github.com/folke/snacks.nvim.git" },
    { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim.git" },
})

require("opencode").setup({
    default_global_keymaps = false,
    keymap_prefix = "<leader>o",
    ui = {
        position = "right",
        window_width = 0.40,
        icons = {
            preset = "nerdfonts",
        },
    },
})

require("render-markdown").setup({
    anti_conceal = { enabled = false },
    file_types = { "markdown", "opencode_output" },
})