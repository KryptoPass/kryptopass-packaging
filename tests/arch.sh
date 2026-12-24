#!/usr/bin/env bash
# Builds the Arch packages in one container and tries them in another that only
# gets what the recipe declares.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
image="${KP_ARCH_IMAGE:-archlinux:base-devel}"
mkdir -p "$root/out/arch" "$root/cache/arch"/{cargo,target,pacman}
run() {
  docker run --rm --cpus "${KP_CPUS:-8}" \
    -v "$root:/packaging:ro" -v "$root/out/arch:/out" -v "$root/cache/arch:/cache" \
    -v "$root/cache/arch/pacman:/var/cache/pacman/pkg" "$image" bash "/packaging/tests/arch/$1.sh"
}
[[ "${1:-all}" == try ]] || run build
[[ "${1:-all}" == build ]] || run try
