-- ============================================================================
-- AI Tools: Opencode + Ollama Autosuggest
-- ============================================================================

vim.pack.add({
  { src = "https://github.com/sudo-tee/opencode.nvim.git" },
  { src = "https://github.com/folke/snacks.nvim.git" },
  { src = "https://github.com/MeasuringProgrammer/render-markdown.nvim.git" },
})

-- Opencode setup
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

-- render-markdown for opencode output
require("render-markdown").setup({
  anti_conceal = { enabled = false },
  file_types = { "markdown", "opencode_output" },
})

-- Autosuggest is configured in core/autocmds.lua
-- Keymap for tab accept (see core/keymaps.lua)
-- User command :Autosuggest (see core/autocmds.lua)
