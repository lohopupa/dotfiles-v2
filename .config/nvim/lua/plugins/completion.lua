-- ============================================
-- Completion and AI Plugins
-- ============================================
-- Note: Main completion (blink.cmp) is in lsp.lua

return {
  -- Auto-close brackets, quotes, etc.
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  },
}
