#!/usr/bin/env bash
set -euo pipefail

if command -v yay &>/dev/null; then
  echo "yay already installed, skipping."
  exit 0
fi

echo "==> Installing yay"
sudo pacman -S --needed --noconfirm git base-devel
tmpdir=$(mktemp -d)
git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
(cd "$tmpdir/yay" && makepkg -si --noconfirm)
rm -rf "$tmpdir"
echo "==> yay installed"
