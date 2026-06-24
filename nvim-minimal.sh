#!/usr/bin/env bash
set -euo pipefail

DATA_ROOT="${NVMIN_DATA:-$HOME/.nvim-data}"
SOURCE_CONFIG="${NVMIN_SRC:-$HOME/.config/nvim-minimal}"
TARGET_CONFIG="$DATA_ROOT/nvim-minimal"

mkdir -p "$DATA_ROOT"
rsync -a "$SOURCE_CONFIG/" "$TARGET_CONFIG/"

export XDG_CONFIG_HOME="$DATA_ROOT"
export XDG_DATA_HOME="$DATA_ROOT"
export XDG_STATE_HOME="$DATA_ROOT"
export XDG_CACHE_HOME="$DATA_ROOT"
export NVIM_APPNAME=nvim-minimal

exec nvim "$@"
