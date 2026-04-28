#!/usr/bin/env bash

set -euo pipefail

DOTFILES="$HOME/dotfiles"
CONFIG_SRC="$DOTFILES/config"
CONFIG_DST="$HOME/.config"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

link() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ]; then
    local current
    current="$(readlink "$dst")"
    if [ "$current" = "$src" ]; then
      echo -e "${GREEN}ok${NC}     $dst"
    else
      echo -e "${YELLOW}relink${NC} $dst  (was -> $current)"
      ln -sf "$src" "$dst"
    fi
  elif [ -e "$dst" ]; then
    echo -e "${RED}skip${NC}   $dst  (real file exists, remove manually)"
  else
    ln -s "$src" "$dst"
    echo -e "${GREEN}linked${NC} $dst -> $src"
  fi
}

echo "==> Linking .config entries"
for src in "$CONFIG_SRC"/*/; do
  name="$(basename "$src")"
  link "$src" "$CONFIG_DST/$name"
done

echo ""
echo "==> Linking home files"

ZSHRC="$DOTFILES/zsh/zshrc.$(hostname).zsh"

if [[ -f "$ZSHRC" ]]; then
  link "$ZSHRC" "$HOME/.zshrc"
else
  echo -e "${RED}skip${NC}   ~/.zshrc  (no zshrc.$(hostname) found)"
fi
link "$DOTFILES/clang-format/.clang-format" "$HOME/.clang-format"

echo ""
echo "Done."
