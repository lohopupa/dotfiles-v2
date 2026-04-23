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

- Plugin manager: lazy.nvim
- Plugin categories live in `.config/nvim/lua/plugins/` (telescope, lsp, editor, ui, git, completion, tmux, db, misc, test)
- Main entry: `require("config").setup()` → `require("lazy").setup("plugins")`
- Keymaps loaded on `VeryLazy` via `require("keymaps").setup()`
- Opencode plugin: `sudo-tee/opencode.nvim` with `<leader>o` prefix
- Leader key: space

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
