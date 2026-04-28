#!/usr/bin/env bash
set -euo pipefail

# Oh My Zsh
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  echo "==> Installing Oh My Zsh"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  echo "==> Oh My Zsh already installed"
fi

# Plugins
PLUGINS_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
mkdir -p "$PLUGINS_DIR"

PLUGINS=(
  "zsh-users/zsh-syntax-highlighting"
  "zsh-users/zsh-autosuggestions"
  "zsh-users/zsh-completions"
)

for plugin in "${PLUGINS[@]}"; do
  name="$(basename "$plugin")"
  if [[ ! -d "$PLUGINS_DIR/$name" ]]; then
    echo "==> Installing plugin: $name"
    git clone "https://github.com/$plugin.git" "$PLUGINS_DIR/$name"
  else
    echo "==> Plugin already installed: $name"
  fi
done
