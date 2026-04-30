# Skill: Neovim Configuration

This skill provides a reference guide for Neovim's Lua-based configuration system. It maps documentation files to the tasks they cover.

## Documentation Source

All docs are from the Neovim runtime:
```
/home/lohopupa/thirdparty/neovim/runtime/doc/
```

## Getting Started

| File | When to read it |
|---|---|
| `nvim.txt` | Overview of Neovim, quickstart, recommended distributions |
| `lua.txt` | Lua engine intro, `vim` namespace, Lua standard library overview |
| `lua-guide.txt` | **Primary reference for config** — how to write `init.lua`, use `vim.api`, `vim.cmd()`, options, keymaps, autocommands, buffers, windows |
| `lua-plugin.txt` | Plugin development — structure, `setup()` functions, keymaps in plugins |

## Core Concepts (from `lua-guide.txt`)

- **Three API layers**: Vimscript API (`vim.cmd`, `vim.fn`), Neovim C API (`vim.api`), Lua stdlib (`vim.*`)
- **Config file**: `init.lua` in `$XDG_CONFIG_HOME/nvim/`
- **Plugin dirs**: `plugin/` (auto-loaded), `lua/` (lazy-loaded via `require`)
- **Options**: `vim.opt`, `vim.api.nvim_set_option()`
- **Keymaps**: `vim.keymap.set()`
- **Autocommands**: `vim.api.nvim_create_autocmd()`
- **Buffers/Windows**: `vim.api.nvim_buf_*`, `vim.api.nvim_win_*`

## Options & Settings

| File | When to read it |
|---|---|
| `options.txt` | All Neovim options (global and buffer-local), how to set them |

## Keymaps & Mappings

| File | When to read it |
|---|---|
| `map.txt` | Mapping concepts, keycodes, special keys |

## Autocommands

| File | When to read it |
|---|---|
| `autocmd.txt` | Autocommand events, groups, patterns, Lua API for creating them |

## Buffers & Windows

| File | When to read it |
|---|---|
| `editing.txt` | Buffer operations, window management, splits |
| `quickfix.txt` | Quickfix list, location lists, `vim.fn.setqflist()` |

## Lua-Specific References

| File | When to read it |
|---|---|
| `luaref.txt` | Lua 5.1 language reference (syntax, types, control structures) |
| `lua-stdlib` (section in `lua.txt`) | Lua standard library functions Nvim provides |
| `luvref.txt` | libuv bindings for async I/O in Lua |
| `vimfn.txt` | Vimscript functions callable from Lua via `vim.fn` |

## API Reference

| File | When to read it |
|---|---|
| `api.txt` | Full Neovim RPC API reference — all `nvim_*` functions |
| `api-ui-events.txt` | UI event types for GUI plugins |

## Plugins & Runtime

| File | When to read it |
|---|---|
| `plugins.txt` | Plugin management, `rtp` (runtime path), pack directories |
| `pack.txt` | Package system, `pack{}`, `vim.pack` |
| `provider.txt` | Python/Ruby providers for plugins |
| `remote.txt` | External job control, `vim.loop` |
| `job_control.txt` | Job control API (`vim.loop.spawn`, `vim.job`) |

## Syntax & Filetypes

| File | When to read it |
|---|---|
| `syntax.txt` | Syntax highlighting, highlight groups, `vim.highlight` |
| `filetype.txt` | Filetype detection, `ftplugin`, `syntax` loading |
| `ft_*.txt` | Filetype-specific documentation (e.g., `ft_rust.txt`) |

## Treesitter

| File | When to read it |
|---|---|
| `treesitter.txt` | Treesitter integration, parsing, queries, language packs |

## LSP

| File | When to read it |
|---|---|
| `lsp.txt` | Language Server Protocol integration, `vim.lsp` namespace |

## Terminal & TUI

| File | When to read it |
|---|---|
| `terminal.txt` | Terminal mode, `:terminal` command, terminal buffers |
| `tui.txt` | Terminal UI, job API for TUI |

## Health & Diagnostics

| File | When to read it |
|---|---|
| `health.txt` | `:checkhealth` command, health checks for plugins |
| `diagnostic.txt` | Diagnostic API, `vim.diagnostic` namespace |

## News & Versions

| File | When to read it |
|---|---|
| `news.txt` | Latest Neovim release notes |
| `news-0.X.txt` | Historical release notes for specific versions |

## Vim Differences

| File | When to read it |
|---|---|
| `vim_diff.txt` | Neovim vs Vim compatibility differences |
| `vimfn.txt` | Vimscript functions available in Neovim |

## Developer Docs

| File | When to read it |
|---|---|
| `dev.txt` | Neovim development overview |
| `dev_arch.txt` | Architecture documentation |
| `dev_test.txt` | Testing Neovim |

## When to Start

1. **New to Neovim**: Start with `nvim.txt` -> `lua-guide.txt`
2. **Migrating from Vim**: Read `vim_diff.txt` first, then `lua-guide.txt`
3. **Writing config**: Focus on `lua-guide.txt` (keymaps, options, autocommands, buffers)
4. **Building a plugin**: `lua-plugin.txt` -> `api.txt` -> `plugins.txt`
5. **Adding LSP**: `lsp.txt` -> `diagnostic.txt`
6. **Treesitter features**: `treesitter.txt`

## Quick Reference Commands

```vim
:echo stdpath('config')    " Find config directory
:echo stdpath('data')      " Find data directory
:echo &rtp                 " Show runtime path
:lua print(vim.inspect(vim.api.nvim_list_uis()) " Inspect UI
:lua =vim.opt              " Print current options
```
