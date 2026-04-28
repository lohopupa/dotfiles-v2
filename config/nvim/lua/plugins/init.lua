-- ============================================================================
-- Plugin Loading
-- ============================================================================

-- ============ LOAD CONFIG ============
require("config").setup()

-- ============ LOAD PLUGINS ============
require("plugins.git")
require("plugins.lsp")
require("plugins.editor")
require("plugins.ui")
require("plugins.telescope")
require("plugins.ai")
require("plugins.misc")
require("plugins.test")

-- ============ LOAD UTILS ============
require("utils.case_convert")

-- ============ LOAD AUTOCOMMANDS ============
require("core.autocmds").setup()

-- ============ LOAD KEYMAPS ============
require("core.keymaps").setup()
require("core.keymaps").which_key()
