#!/usr/bin/env bash
# Inside the container: builds the packages as an ordinary user.
set -euo pipefail
owner="$(stat -c %u:%g /out)"
trap 'chown -R "$owner" /out /cache' EXIT
pacman -Syu --noconfirm --needed git >/dev/null
useradd --create-home builder
echo "builder ALL=(ALL) NOPASSWD: ALL" >/etc/sudoers.d/builder
install -d -o builder /work
cp /packaging/arch/PKGBUILD /packaging/sources/* /work/
rm -f /out/*.pkg.tar.*
chown -R builder /work /out /cache/cargo /cache/target
cd /work
sudo -u builder env CARGO_HOME=/cache/cargo KP_CARGO_TARGET=/cache/target PKGDEST=/out LC_ALL=C.UTF-8 \
  makepkg --syncdeps --noconfirm --noprogressbar
ls -lh /out
