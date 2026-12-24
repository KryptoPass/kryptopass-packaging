#!/usr/bin/env bash
# The source archives of a release, from the sibling repositories.
# KP_EXTENSION names another checkout of the extension; KP_WORKTREE=1 takes the
# files as they are now, only to try changes before committing them.
set -euo pipefail
version="$1"
root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/sources"
mkdir -p "$out"
for name in desktop core krunner extension; do
  repo="$root/../kryptopass-$name"
  [[ "$name" != extension || -z "${KP_EXTENSION:-}" ]] || repo="$KP_EXTENSION"
  archive="$out/kryptopass-$name-$version.tar.gz"
  prefix="kryptopass-$name-$version/"
  if [[ -n "${KP_WORKTREE:-}" ]]; then
    git -C "$repo" ls-files -z --cached --others --exclude-standard --deduplicate |
      tar -C "$repo" --null --files-from=- --transform="s,^,$prefix,S" -czf "$archive"
  else
    [[ -z "$(git -C "$repo" status --porcelain)" ]] ||
      echo "Aviso: $repo tiene cambios sin confirmar, que no entran" >&2
    git -C "$repo" archive --format=tar.gz --prefix="$prefix" -o "$archive" HEAD
  fi
  [[ "$name" != extension ]] || cp "$repo/dist/kryptopass-extension-$version.crx" "$out/"
done
ls -lh "$out"
