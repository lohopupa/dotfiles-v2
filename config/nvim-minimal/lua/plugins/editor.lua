require("guess-indent").setup({})
require("multicursor-nvim").setup()

require("nvim-treesitter").setup({
  ensure_installed = { "go", "scala", "lua" },
  highlight = { enable = true },
})

require("mini.trailspace").setup()
require("mini.align").setup({
  mappings = {
    start = "<leader>a",
    start_with_preview = "<leader>A",
  },
})
require("mini.ai").setup({
  n_lines = 500,
  mappings = {
    around_next = "aa",
    inside_next = "ii",
  },
})
require("mini.surround").setup()

local statusline = require("mini.statusline")
statusline.setup({ use_icons = vim.g.have_nerd_font })

statusline.active = function()
  local macro = (function()
    local reg = vim.fn.reg_recording()
    return reg ~= "" and ("  @" .. reg) or ""
  end)()

  local diagnostics = (function()
    local e = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
    local w = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN })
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
    "%<",
    { hl = "MiniStatuslineFilename", strings = { filename } },
    "%=",
    {
      hl = "MiniStatuslineDevinfo",
      strings = { diagnostics },
    },
    { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
    { hl = mode_hl, strings = { "%2l:%-2v" } },
  })
end

require("trouble").setup({
  position = "right",
  width = 50,
})

require("nvim-autopairs").setup()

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
