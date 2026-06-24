vim.pack.add({
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/nvim-lua/plenary.nvim" },
    { src = "https://github.com/tpope/vim-fugitive" },
    { src = "https://github.com/kdheepak/lazygit.nvim" },
    { src = "https://github.com/sindrets/diffview.nvim" },
    { src = "https://github.com/tronikelis/conflict-marker.nvim" },
    { src = "https://github.com/refractalize/oil-git-status.nvim" },
    { src = "https://github.com/neogitorg/neogit" },
})

require("gitsigns").setup()
require("conflict-marker").setup({
    highlights = true,
})

local function set_conflict_highlights()
  local highlights = {
    ConflictOursMarker = { bg = "#678155", fg = "#CFD2DD" },
    ConflictOurs = { bg = "#3B463C", fg = "#CFD2DD" },
    ConflictTheirs = { bg = "#324650", fg = "#CFD2DD" },
    ConflictTheirsMarker = { bg = "#4C7D88", fg = "#CFD2DD" },
    ConflictMid = { bg = "#BC9867", fg = "#BCC0CD" },
    ConflictBase = { bg = "#ff0000", fg = "#f8f8f2" },
    ConflictBaseMarker = { bg = "#ff0000", fg = "#f8f8f2" },
  }

  for group, colors in pairs(highlights) do
    vim.api.nvim_set_hl(0, group, colors)
  end
end

set_conflict_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = set_conflict_highlights,
})
