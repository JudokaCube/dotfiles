#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
pull=true
for arg in "$@"; do
  case "$arg" in --dry-run|--no-pull|--help|-h) pull=false ;; esac
done
command -v python3 >/dev/null || { echo 'Install python3 first.' >&2; exit 1; }
if $pull; then
  [[ -z $(git -C "$root" status --porcelain) ]] || {
    echo 'Your dotfiles checkout has local changes. Commit/stash them, or use --no-pull.' >&2
    exit 1
  }
  git -C "$root" pull --ff-only
fi
exec python3 "$root/scripts/update.py" "$@"
