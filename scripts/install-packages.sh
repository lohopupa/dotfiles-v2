#!/usr/bin/env bash
set -euo pipefail

PACKAGES_DIR="$DOTFILES/packages"

# Usage: install-packages.sh [base|desktop|dev|server|all]
PROFILE="${1:-all}"

install_from_file() {
  local file="$1"
  if [[ -f "$file" ]]; then
    echo "==> Installing from $(basename "$file")"
    xargs -a "$file" -r yay -S --needed --noconfirm
  else
    echo "Warning: $file not found, skipping."
  fi
}

case "$PROFILE" in
  base)    install_from_file "$PACKAGES_DIR/base.txt" ;;
  desktop) install_from_file "$PACKAGES_DIR/desktop.txt" ;;
  dev)     install_from_file "$PACKAGES_DIR/dev.txt" ;;
  server)  install_from_file "$PACKAGES_DIR/server.txt" ;;
  all)
    for f in "$PACKAGES_DIR"/*.txt; do
      install_from_file "$f"
    done
    ;;
  *)
    echo "Unknown profile: $PROFILE"
    echo "Usage: $0 [base|desktop|dev|server|all]"
    exit 1
    ;;
esac
