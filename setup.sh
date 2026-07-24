#!/usr/bin/env bash
# Clayborn Idle Main - Linux/macOS / CI setup
# 1) Init/update git submodules
# 2) Sparse-checkout publishable folders only (cone mode)
# 3) Verify Main mounts (res://core, res://ui, res://assetlib)
#
# Usage:
#   ./setup.sh              # init + sparse + verify
#   ./setup.sh --pull-latest  # also submodule update --remote
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

PULL_LATEST=0
if [[ "${1:-}" == "--pull-latest" ]]; then
  PULL_LATEST=1
fi

ensure_sparse() {
  local rel="$1"
  shift
  local abs="$ROOT/$rel"
  local git_file="$abs/.git"
  local mod_dir="$ROOT/.git/modules/$rel"

  if [[ ! -e "$git_file" && ! -d "$mod_dir" ]]; then
    echo "Warning: submodule missing: $rel - clone Main with --recurse-submodules." >&2
    return 0
  fi

  (
    cd "$abs"
    git sparse-checkout init --cone >/dev/null 2>&1 || true
    git sparse-checkout set "$@"
    echo "Sparse $rel => $*"
  )
}

assert_dir() {
  local rel="$1"
  if [[ ! -d "$ROOT/$rel" ]]; then
    echo "Missing mount after sparse-checkout: $rel" >&2
    exit 1
  fi
  echo "  OK $rel"
}

if ! command -v git >/dev/null 2>&1; then
  echo "git not found on PATH" >&2
  exit 1
fi

if [[ ! -f "$ROOT/.gitmodules" ]]; then
  echo "Not the Main repo root (missing .gitmodules): $ROOT" >&2
  exit 1
fi

echo "=== Main submodule update ==="
git submodule sync --recursive
if [[ "$PULL_LATEST" -eq 1 ]]; then
  git submodule update --init --remote --recursive
else
  git submodule update --init --recursive
fi

echo "=== Sparse checkout ==="
ensure_sparse core features
ensure_sparse ui features singleton assets
ensure_sparse assetlib art gameplay

echo "=== Verify Main mounts ==="
assert_dir core/features
assert_dir ui/features
assert_dir ui/singleton
assert_dir ui/assets
assert_dir assetlib/art
assert_dir assetlib/gameplay

echo ""
echo "Main setup OK."
echo "  Open: $ROOT/project.godot  (ClaybornIdleMain)"
echo "  res://core/features  +  res://assetlib/...  share this project (AssetLib can see Core types)."
echo ""
echo "Standalone authoring: clone Core/UI/AssetLib fully and run their setup scripts"
echo "  (recreates dev/ junctions; AssetLib also links sibling Core)."
