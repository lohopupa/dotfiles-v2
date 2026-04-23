# Dotfiles Repo

Personal dotfiles managed with GNU [stow](https://www.gnu.org/software/stow/). Symlinked to `~/.`.

## Structure

- `scripts/*.sh` — shell functions sourced into `.zshrc` at startup (docker, cmd_runner, tmux, go, ssh, etc.)
- `.config/` — stowable directories (nvim, hypr, waybar, git, wezterm, kitty, etc.)
- `crap/scr` — throwaway scripts (not symlinked)
- `pkglist.txt` — Arch packages to install via `yay`
- `layout.sh` / `startup.sh` — desktop startup scripts (not symlinked)
- `.stow-local-ignore` — files stow skips (scripts/, crap/, setup.sh, etc.)

## Stow

```bash
stow .
```

Files in `.stow-local-ignore` are **never** symlinked. To override: `stow --override .`

## Commands (from scripts/)

- `cmd <action>` — named command runner (sqlite-backed, per-directory)
- `docker pss` — formatted `docker ps`
- `docker compose` — respects `docker-compose-file` in current dir
- `code-install-exts` / `code-update-list-exts` — VSCode extension mgmt
- `tmux_session=$(tmux ls | fzf | cut -d: -f1) && tmux a -t "$tmux_session"` — tmuks

## Neovim (`~/.config/nvim/`)

- Plugin manager: `vim.pack.add()` (migrated from lazy.nvim)
- Plugins loaded via modular category files in `lua/plugins/` (git, lsp, editor, ui, telescope, ai, misc)
- Entry point: `lua/config.lua` (global settings) → `lua/plugins/init.lua` (loads all plugin modules) → `lua/core/autocmds.lua` (autocommands) → `lua/core/keymaps.lua` (keymaps)
- Leader key: space
- Opencode plugin: `sudo-tee/opencode.nvim` with `<leader>o` prefix
- Keymap file: `lua/core/keymaps.lua` — all keymaps are defined there with `[Group] [Key]: [Description]` convention
- Keymap lookup: grep `desc =` in `lua/core/keymaps.lua` for full reference
- Autocomplete: `blink.cmp` + `LuaSnip` + lazydev (config in `lua/plugins/lsp.lua`)
- Formatter: `conform.nvim` (config in `lua/plugins/lsp.lua`)
- Ollama autosuggest: `:Autosuggest enable|disable|toggle` — model `gemma4:e4b4` at `http://lab.lab:11434` (config in `lua/core/autocmds.lua`)
- Python venv: auto-activated on `VimEnter`/`DirChanged` if `.venv` exists (config in `lua/core/autocmds.lua`)

## Git

- Remote `origin`: `homelab/Lohopupa/dotfiles` → resolves to `git@git.lab:/Lohopupa/dotfiles`
- Remote `gitea`: `ssh://git@git.lab2.lan:2222/Lohopupa/dotfiles.git`
- Aliases: `git bug`, `git ft`, `git test`, `git deploy`, `git ci` — auto-numbered via counter config
- `git config --local counters.<type>` tracks commit counts per type
- URL shortcuts: `aic:`, `infra:`, `homelab:` remap to corresponding git hosts
- `git open [remote]` — opens remote URL in browser

## Environment

- Arch Linux + yay + oh-my-zsh + pure prompt
- Hyprland Wayland compositor
- Ollama hosted at `lab.lab`
- LM Studio CLI at `~/.lmstudio/bin`
- Secrets in `~/.secrets.sh` (not in repo)
- Python venv discovery: `find-venv` / `activate-venv` (walks up tree for `.venv`)
- Network: `awg-toggle`, `toggle-vpn` (openvpn-client@ufo.service)

## Opencode Config

`~/.config/opencode/opencode.json` — model: `lab/qwen3.6-35b-a3b`, LM Studio on `lab.lab:1234`
- Agent variants: `thinking` (default, enables thinking) and `instant` (no thinking)
- Subagent configs: code-reviewer, security-auditor, docs-writer, test-engineer
