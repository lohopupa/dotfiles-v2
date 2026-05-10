-- ============ LOAD CONFIG ============
require("config").setup()

-- ============ INSTALL PLUGINS =========
require("plugins.install")

-- ============ LOAD PLUGINS ============
require("plugins.ai")
require("plugins.editor")
require("plugins.formatting")
require("plugins.git")
require("plugins.install")
require("plugins.lsp")
require("plugins.misc")
require("plugins.telescope")
require("plugins.test")
require("plugins.ui")

-- ============ LOAD UTILS ============
require("extra.case_convert")

-- ============ LOAD AUTOCOMMANDS ============
require("core.autocmds").setup()

-- ============ LOAD KEYMAPS ============
require("core.keymaps").setup()
require("core.keymaps").which_key()
