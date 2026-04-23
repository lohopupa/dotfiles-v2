vim.pack.add({
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/nvim-lua/plenary.nvim" },
    { src = "https://github.com/tpope/vim-fugitive" },
    { src = "https://github.com/kdheepak/lazygit.nvim" },
    { src = "https://github.com/sindrets/diffview.nvim" },
    { src = "https://github.com/tronikelis/conflict-marker.nvim" },
    { src = "https://github.com/refractalize/oil-git-status.nvim" },
})

vim.api.nvim_set_keymap("n", "<leader>gg", "<cmd>LazyGit<cr>", { noremap = true, silent = true })

require("gitsigns").setup()
require("conflict-marker").setup({
    highlights = true,
})

vim.api.nvim_set_hl(0, "ConflictOursMarker", { bg = "#678155", fg = "#CFD2DD" })
vim.api.nvim_set_hl(0, "ConflictOurs", { bg = "#3B463C", fg = "#CFD2DD" })
vim.api.nvim_set_hl(0, "ConflictTheirs", { bg = "#324650", fg = "#CFD2DD" })
vim.api.nvim_set_hl(0, "ConflictTheirsMarker", { bg = "#4C7D88", fg = "#CFD2DD" })
vim.api.nvim_set_hl(0, "ConflictMid", { bg = "#BC9867", fg = "#BCC0CD" })
vim.api.nvim_set_hl(0, "ConflictBase", { bg = "#ff0000", fg = "#f8f8f2" })
vim.api.nvim_set_hl(0, "ConflictBaseMarker", { bg = "#ff0000", fg = "#f8f8f2" })
