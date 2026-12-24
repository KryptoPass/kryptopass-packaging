#!/usr/bin/env bash
# Inside a clean container: installs, checks, uninstalls and compares.
set -euo pipefail
trap 'chown -R "$(stat -c %u:%g /out)" /cache' EXIT
fail() { echo "FALLO: $*" >&2; exit 1; }
files() { find / -xdev \( -path /proc -o -path /sys -o -path /dev -o -path /tmp -o -path /run -o -path /cache -o -path /var/cache -o -path /var/lib/pacman -o -path /var/log -o -path /home/tester \) -prune -o -print | sort; }

# The dependencies stay: only what KryptoPass leaves behind matters.
pacman -Syu --noconfirm --needed desktop-file-utils appstream >/dev/null
mapfile -t needed < <(for package in /out/*.pkg.tar.zst; do
  pacman -Qip "$package" | sed -n 's/^Depends On *: //p' | tr -s ' ' '\n'
done | grep -v '^kryptopass' | sort -u)
pacman -S --noconfirm --needed "${needed[@]}" >/dev/null
# Before the snapshot: adding a user changes /etc.
useradd --create-home tester
files >/tmp/before
pacman -U --noconfirm /out/*.pkg.tar.zst >/dev/null
files >/tmp/installed
echo "== instala $(comm -13 /tmp/before /tmp/installed | wc -l) rutas nuevas"

pacman -Qk kryptopass kryptopass-krunner kryptopass-browser
desktop-file-validate /usr/share/applications/org.kryptopass.desktop.desktop
appstreamcli validate --no-net /usr/share/metainfo/org.kryptopass.desktop.metainfo.xml >/dev/null
for binary in kryptopass-desktop kryptopass-pinentry kryptopass-krunner kryptopass-extension-host; do
  [[ -x "/usr/bin/$binary" ]] || fail "no está $binary"
  ! ldd "/usr/bin/$binary" | grep "not found" || fail "$binary no encuentra una biblioteca"
done
[[ -s /usr/share/kryptopass/browser/kryptopass.crx ]] || fail "no está la extensión"

# The window must load with the declared dependencies alone.
runtime="$(sudo -u tester mktemp -d)"
status=0
sudo -u tester env -i HOME=/home/tester PATH=/usr/bin LANG=C.UTF-8 QT_QPA_PLATFORM=offscreen \
  XDG_RUNTIME_DIR="$runtime" dbus-run-session timeout 15 kryptopass-desktop >/tmp/run.log 2>&1 || status=$?
if [[ "$status" != 124 ]] || grep -E "is not installed|Cannot load library|failed to load component" /tmp/run.log; then
  tail -20 /tmp/run.log
  fail "KryptoPass no se mantuvo abierto (salida $status)"
fi
echo "== KryptoPass abre con las dependencias declaradas"

pacman -Rn --noconfirm kryptopass-browser kryptopass-krunner kryptopass >/dev/null
files >/tmp/after
left="$(comm -13 /tmp/before /tmp/after)"
[[ -z "$left" ]] || fail "quedan archivos al desinstalar:"$'\n'"$left"
echo "== no queda nada al desinstalar"
