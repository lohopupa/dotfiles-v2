-- ============================================================================
-- Neovim init - loads lua/ dir and runs config
-- ============================================================================

-- Neovim auto-adds ~/.config/nvim/ to rtp, so lua/ is auto-autoloaded
require("config").setup()
require("plugins")
