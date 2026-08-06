#!/usr/bin/env bash
# Clayborn Idle Main — local child repo mounts (no git submodules).
# Clones or links Core / UI / AssetLib, always fetches latest, verifies res:// mounts.
#
# Usage:
#   ./setup.sh           # clone/link + pull latest + verify
#   ./setup.sh --no-pull # skip git pull (offline / pinned checkout)
#
# Optional env overrides (full path to an existing clone):
#   CLAYBORN_CORE_PATH  CLAYBORN_UI_PATH  CLAYBORN_ASSETLIB_PATH
#
# Sibling repos (../clayborn_idle-core etc.) are preferred when present.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

NO_PULL=0
if [[ "${1:-}" == "--no-pull" ]]; then
	NO_PULL=1
fi

# mount|git_url|default_sibling_dir|env_var_name
REPOS=(
	"core|https://github.com/CriticalBrewGames/clayborn_idle-core.git|clayborn_idle-core|CLAYBORN_CORE_PATH"
	"ui|https://github.com/CriticalBrewGames/clayborn_idle-ui.git|clayborn_idle-ui|CLAYBORN_UI_PATH"
	"assetlib|https://github.com/CriticalBrewGames/clayborn_idle-assetlib.git|clayborn_idle-assetlib|CLAYBORN_ASSETLIB_PATH"
)

assert_dir() {
	local rel="$1"
	if [[ ! -d "$ROOT/$rel" ]]; then
		echo "Missing mount: $rel" >&2
		exit 1
	fi
	echo "  OK $rel"
}

is_git_repo() {
	local path="$1"
	[[ -d "$path/.git" || -f "$path/.git" ]]
}

pull_latest() {
	local repo_path="$1"
	echo "  Updating $(basename "$repo_path") ..."
	(
		cd "$repo_path"
		git fetch origin
		local branch
		branch="$(git symbolic-ref -q --short HEAD 2>/dev/null || true)"
		if [[ -z "$branch" ]]; then
			if git show-ref --verify --quiet refs/remotes/origin/main; then
				git checkout -B main origin/main
			fi
			branch="main"
		fi
		git pull --ff-only origin "$branch" || git pull --ff-only
	)
}

resolve_repo_path() {
	local mount="$1"
	local sibling_name="$2"
	local env_name="$3"
	local mount_path="$ROOT/$mount"
	local sibling_path="$ROOT/../$sibling_name"
	local external_path="${!env_name:-}"

	if [[ -n "$external_path" ]] && is_git_repo "$external_path"; then
		echo "$external_path"
		return
	fi
	if is_git_repo "$sibling_path"; then
		echo "$sibling_path"
		return
	fi
	if is_git_repo "$mount_path"; then
		echo "$mount_path"
		return
	fi
	echo ""
}

ensure_symlink_mount() {
	local mount_path="$1"
	local repo_path="$2"

	if [[ "$repo_path" == "$mount_path" ]]; then
		return
	fi

	local target_abs repo_abs
	target_abs="$(cd "$repo_path" && pwd)"
	repo_abs="$(cd "$(dirname "$mount_path")" && pwd)/$(basename "$mount_path")"

	if [[ -L "$mount_path" ]]; then
		local current
		current="$(readlink -f "$mount_path" 2>/dev/null || readlink "$mount_path")"
		if [[ "$current" == "$target_abs" ]]; then
			return
		fi
		rm -f "$mount_path"
	elif [[ -e "$mount_path" ]]; then
		if [[ -d "$mount_path" ]] && [[ -z "$(ls -A "$mount_path" 2>/dev/null)" ]]; then
			rmdir "$mount_path"
		else
			echo "Warning: $mount_path exists and is not a symlink; using in-place." >&2
			return
		fi
	fi

	ln -sfn "$target_abs" "$mount_path"
	echo "  Linked $mount -> $target_abs"
}

ensure_repo() {
	local mount="$1"
	local url="$2"
	local sibling_name="$3"
	local env_name="$4"
	local mount_path="$ROOT/$mount"

	local repo_path
	repo_path="$(resolve_repo_path "$mount" "$sibling_name" "$env_name")"

	if [[ -z "$repo_path" ]]; then
		echo "=== Cloning $mount ==="
		git clone "$url" "$mount_path"
		repo_path="$mount_path"
	elif [[ "$NO_PULL" -eq 0 ]]; then
		echo "=== Pull latest: $mount ==="
		pull_latest "$repo_path"
	else
		echo "=== Using existing: $mount (--no-pull) ==="
	fi

	ensure_symlink_mount "$mount_path" "$repo_path"
}

if ! command -v git >/dev/null 2>&1; then
	echo "git not found on PATH" >&2
	exit 1
fi

for entry in "${REPOS[@]}"; do
	IFS='|' read -r mount url sibling env_name <<< "$entry"
	ensure_repo "$mount" "$url" "$sibling" "$env_name"
done

echo "=== Verify Main mounts ==="
assert_dir "core/features"
assert_dir "ui/features"
assert_dir "ui/singleton"
assert_dir "ui/assets"
assert_dir "assetlib/art"
assert_dir "assetlib/gameplay"

echo ""
echo "Main setup OK."
echo "  Open: $ROOT/project.godot  (ClaybornIdleMain)"
echo "  Child repos: local clones or sibling links; re-run ./setup.sh to sync latest."
echo ""
echo "Standalone authoring: clone Core/UI/AssetLib and run their setup.bat (dev/ junctions)."
