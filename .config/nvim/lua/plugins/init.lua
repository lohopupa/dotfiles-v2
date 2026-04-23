-- ============ LOAD CONFIGURATION ============
require("config").setup()

-- ============ LOAD PLUGINS ============
require("plugins.git")
require("plugins.lsp")
require("plugins.editor")
require("plugins.ui")
require("plugins.telescope")
require("plugins.opencode")
require("plugins.misc")

-- ============ LOAD UTILS ============
require("utils")
require("autosuggest")
require("autocmds").setup()

-- ============ LOAD KEYMAPS ============
vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    callback = function()
        require("keymaps").setup()
    end,
})
