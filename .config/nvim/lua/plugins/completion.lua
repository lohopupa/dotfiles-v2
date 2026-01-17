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

  -- GPT integration
  {
    "robitx/gp.nvim",
    config = function()
      require("gp").setup({
        openai_api_key = os.getenv("OPENAI_API_KEY"),
      })
    end,
  },
}
