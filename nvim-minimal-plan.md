# Minimal Neovim Config for Go & Scala — Plan

## Goal

Create a **separate, minimal** Neovim config focused on Go and Scala development,
preserving the same UI feel (colorscheme, bufferline, statusline, which-key popup)
while stripping every plugin and LSP server not needed for those two languages.

The new config goes in `~/.config/nvim-minimal/` (or `$NVIM_APPNAME=nvim-minimal`),
leaving the current config untouched.

---

## Architecture

```
~/.config/nvim-minimal/
  init.lua                    entry point
  lua/
    config.lua                global settings (mostly same)
    core/
      keymaps.lua             keymaps (trimmed)
      autocmds.lua            autocmds (trimmed)
    plugins/
      install.lua             vim.pack.add() list (trimmed)
      lsp.lua                 LSP + diagnostics + formatting
      telescope.lua           telescope setup
      ui.lua                  colorscheme, bufferline, statusline, oil, etc.
      editor.lua              treesitter, mini.*, autopairs, etc.
```

---

## What STAYS (essential)

### Plugin manager
- **vim.pack.add()** — built-in, zero dependencies. Same as current.

### Core settings (`config.lua`)
- All general settings (numbers, tabs, scrolloff, etc.) — **keep as-is**.

### LSP & Diagnostics
| Plugin                  | Why                                                            |
|-------------------------|----------------------------------------------------------------|
| mason.nvim              | Install LSP servers, formatters                                |
| mason-lspconfig.nvim    | Bridge mason ↔ lspconfig                                       |
| nvim-lspconfig          | LSP client configuration                                       |
| blink.cmp               | Completion engine (replaces nvim-cmp, fast, lua-native)       |
| LuaSnip                 | Snippet engine (required by blink)                             |
| conform.nvim            | Formatting (gofumpt, scalafmt etc.)                            |
| fidget.nvim             | LSP progress notifications (lightweight)                       |
| inc-rename.nvim         | Incremental LSP rename preview                                 |
| mason-tool-installer    | Auto-install formatters/tools                                  |

### LSP servers to keep
| Server     | Language | Why                           |
|------------|----------|-------------------------------|
| gopls      | Go       | Already configured            |
| lua_ls     | Lua      | For editing the config itself |

### LSP servers to ADD
| Server     | Language | Why                           |
|------------|----------|-------------------------------|
| metals     | Scala    | Scala LSP (via coursier)      |

### LSP servers to REMOVE
- basedpyright, yamlls, bash-language-server, clangd, marksman, sqls,
  typescript-language-server, omnisharp (commented out)

### Formatters to keep
- gofumpt, goimports (Go), scalafmt (Scala), stylua (Lua)

### Formatters to REMOVE
- prettier, ruff, csharpier

### UI
| Plugin                  | Why                                                            |
|-------------------------|----------------------------------------------------------------|
| beardeds-nvim           | Colorscheme (monokai-reversed) — same as current               |
| bufferline.nvim         | Tab line with buffer names                                     |
| which-key.nvim          | Keymap popup on leader                                         |
| oil.nvim                | File explorer (minimal, replaces netrw)                        |
| mini.statusline         | Statusline (already used, no extra dep)                        |
| mini.surround           | Surround text objects                                          |
| mini.ai                 | Better text objects (a/inside)                                 |
| mini.trailspace         | Trim trailing whitespace                                       |
| mini.align              | Text alignment (tiny)                                          |
| indent-blankline.nvim   | Indentation guides                                             |
| treesitter-context.nvim | Show current function/class context at top                     |
| todo-comments.nvim      | Highlight TODO/FIXME/HACK comments                             |
| nvim-web-devicons       | Icons (required by bufferline, telescope, oil)                 |

### Editing
| Plugin                  | Why                                                            |
|-------------------------|----------------------------------------------------------------|
| nvim-treesitter         | Syntax highlighting, text objects                              |
| nvim-autopairs          | Auto-close brackets/quotes                                     |
| guess-indent.nvim       | Auto-detect indentation                                        |

### Navigation
| Plugin              | Why                                                            |
|---------------------|----------------------------------------------------------------|
| telescope.nvim      | Fuzzy finder (files, grep, diagnostics, symbols)               |
| plenary.nvim        | Dependency of telescope                                       |
| flash.nvim          | Fast jump navigation (s/S keys)                                |
| trouble.nvim        | Diagnostics/LSP list panel                                     |

### Plugins KEPT by override
| Plugin                  | Why                                                       |
|-------------------------|-----------------------------------------------------------|
| multicursor-nvim        | Multi-cursor editing                                      |
| vim-tmux-navigator      | Tmux split navigation                                     |
| conflict-marker.nvim    | Merge conflict resolution                                 |
| oil-git-status.nvim     | Git status indicators in oil file explorer                |
| gitsigns.nvim           | Git signs in gutter (hunks, blame, staging)               |

---

## What GOES (removed)

| Plugin                      | Reason for removal                                    |
|-----------------------------|-------------------------------------------------------|
| opencode.nvim               | AI assistant — not needed for minimal dev config      |
| extra/autosuggest.lua       | Custom HTTP-based infill — personal/experimental      |
| cord.nvim                   | Discord rich presence — cosmetic, zero dev value      |
| nvim-highlight-colors       | Hex color preview — cosmetic                          |
| textcase.nvim               | Case conversion — nice-to-have                        |
| neogen                      | Docstring generator — not needed                      |
| jq-playground.nvim          | JQ playground — not needed                            |
| vim-dadbod + vim-dadbod-ui  | Database tools — not needed                           |
| snacks.nvim                 | Miscellaneous utilities — not essential               |
| **All Git plugins:**        |                                                       |
| — neogit                    | Git UI — nice but not core                            |
| — diffview.nvim             | Diff view — not core                                  |
| — vim-fugitive              | Git commands — not core                               |
| — lazygit.nvim              | Lazygit integration — not core                        |
| SchemaStore.nvim            | YAML schemas — not needed                             |
| lazydev.nvim                | Lua neovim API completions — keep only if lua_ls kept |

### Keymaps to REMOVE
- All `<leader>o*` (opencode)
- All `<C-g>g` (neogit), `<C-g>d`/`<C-g>q` (diffview)
- `ga*`, `ge*` (textcase)
- `<leader>ng` (neogen)
- `<C-Tab>`, `<C-]>` (autosuggest)

### Keymaps KEPT (from plugins that stayed)
- `m*` (multicursor) — multicursor stays
- `<C-g>r`/`n`/`p`/`s`/`u`/`h`/`b` (gitsigns) — gitsigns stays
- `<leader>c*` (conflict-marker) — conflict-marker stays

### Autocommands to REMOVE
- Hyprland keyboard layout switching (personal/hardware-specific)
- Python venv auto-activation
- Autosuggest/infill autocmds
- `:Infill` user command
- `:ExecuteLine` user command

---

## Scala LSP (metals) Setup

metals requires a different bootstrap approach — it's not in mason. Options:

**Option A (recommended):** Use `nvim-metals` plugin (handles bootstrap, DAP, decorations)
- Adds dependency: `scalameta/nvim-metals`
- Requires `coursier` on PATH

**Option B:** Configure bare `metals` via lspconfig with custom command:
```lua
metals = {
  cmd = { vim.fn.expand("~/.local/share/coursier/bin/metals") },
}
```
User needs `coursier` installed (`cs install metals`).

Prefer **Option A** — it's the standard approach, handles all Scala-specific LSP features
(worksheets, debug, tree view), and is maintained by the Scala tooling org.

---

## Plugin list (final, trimmed)

```
guess-indent.nvim
blink.cmp
nvim-lspconfig
mason.nvim
mason-lspconfig.nvim
mason-tool-installer.nvim
fidget.nvim
conform.nvim
inc-rename.nvim
nvim-treesitter
trouble.nvim
flash.nvim
telescope.nvim
plenary.nvim
nvim-web-devicons
bufferline.nvim
which-key.nvim
oil.nvim
todo-comments.nvim
nvim-treesitter-context
bearded-nvim
indent-blankline.nvim
LuaSnip
nvim-autopairs
mini.nvim
multicursor-nvim
vim-tmux-navigator
conflict-marker.nvim
oil-git-status.nvim
gitsigns.nvim
nvim-metals          <-- NEW (Scala)
```

**Total: 31 plugins** (down from ~44)

---

## What stays IDENTICAL to current config

- General Neovim settings (numbers, tabs, scrolloff, clipboard, etc.)
- Colorscheme (`bearded`, `monokai-reversed` flavor, same highlight overrides)
- bufferline appearance
- which-key delay and style
- oil.nvim configuration
- mini.statusline appearance (same custom statusline)
- indent-blankline style
- Telescope ignore patterns
- treesitter-context settings
- blink.cmp appearance and keymap preset

---

## What changes

- Formatters: only `lua`, `go`, `scala` filetypes
- LSP servers: only `gopls`, `metals`, `lua_ls`
- mason-tool-installer: only `stylua`, `gofumpt`, `goimports`, `scalafmt`
- treesitter `ensure_installed`: only `go`, `scala`, `lua`
- Removed ~18 plugins and all their keymaps/autocmds/config

---

## Migration path

```bash
# Create new config directory
mkdir -p ~/.config/nvim-minimal/lua/{core,plugins}

# Copy only the files we need and trim them:
#   init.lua        → trimmed
#   lua/config.lua  → mostly same
#   lua/core/keymaps.lua  → heavily trimmed
#   lua/core/autocmds.lua → heavily trimmed
#   lua/plugins/install.lua → heavily trimmed
#   lua/plugins/lsp.lua    → trimmed + add metals
#   lua/plugins/telescope.lua → same
#   lua/plugins/ui.lua     → mostly same
#   lua/plugins/editor.lua → trimmed

# Launch with:
NVIM_APPNAME=nvim-minimal nvim
```
