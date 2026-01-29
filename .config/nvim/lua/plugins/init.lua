-- ============================================
-- Plugin Manager Configuration
-- ============================================
-- This file aggregates all plugin specifications
-- Each plugin category is organized in its own file

local function flatten(tbl)
  local result = {}
  for _, item in ipairs(tbl) do
    if item[1] then -- it's a list of plugins
      for _, plugin in ipairs(item) do
        table.insert(result, plugin)
      end
    else -- single plugin
      table.insert(result, item)
    end
  end
  return result
end

return flatten({
  require("plugins.telescope"), -- Fuzzy finder
  require("plugins.lsp"), -- LSP and completion (includes blink.cmp)
  require("plugins.editor"), -- Editor enhancements (treesitter, harpoon, etc)
  require("plugins.ui"), -- UI plugins (bufferline, which-key, oil, theme)
  require("plugins.git"), -- Git integration (gitsigns, lazygit, diffview)
  require("plugins.completion"), -- Additional completion (autopairs, gp.nvim)
  require("plugins.tmux"), -- Tmux navigation
  require("plugins.db"), -- Database tools
  require("plugins.misc"), -- Misc
  require("plugins.test"), -- Test file for all kind of plugins to be tested and moved to proper files after
})
