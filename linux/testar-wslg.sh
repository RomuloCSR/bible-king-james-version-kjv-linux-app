#!/bin/bash
# testar-wslg.sh (= test in WSLg) - extracts the package, opens bible-king-james-version-kjv on each screen,
# saves a screenshot of each one in release-1.0/_capturas/ and closes it by itself (each run ends alone after the shot;
# "timeout" stops only this test program if it hangs). It never touches other programs.
# Also tests instalar-menu.sh and desinstalar.sh in a temporary HOME (the real menu is not touched).
# Run (PowerShell, in the repository folder):  wsl -e bash linux/testar-wslg.sh
# Expected: "nothing missing", "CAPTURA_OK" for each screen, "MENU_OK" and "REMOVE_OK".
set -e
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"  # repository root, wherever it is
CAP="$RAIZ/release-1.0/_capturas"
T="$HOME/kc-kjv-linux-test"
rm -rf "$T"; mkdir -p "$T" "$CAP"
tar -xzf "$RAIZ/release-1.0/BibleKingJamesVersionKJV-Linux.tar.gz" -C "$T"
cd "$T/BibleKingJamesVersionKJV"
ls -l
export DISPLAY="${DISPLAY:-:0}" WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/mnt/wslg/runtime-dir}"
echo "== ldd (missing):"; ldd ./bible-king-james-version-kjv | grep "not found" || echo "nothing missing"
tela() { KJV_CAPTURA="$CAP/linux-$1.png" timeout 40 ./bible-king-james-version-kjv "$2" 2>/dev/null || echo "FAILED $1"; }
tela 01-genesis-1        '?tema=claro&cap=1-1'
tela 02-psalm-23         '?tema=claro&cap=19-23'
tela 03-john-3-marked    '?tema=claro&cap=43-3&marcar=16'
tela 04-revelation-22    '?tema=claro&cap=66-22'
tela 05-dark             '?tema=escuro&cap=43-3'
tela 06-blue-dark        '?tema=escuro&cor=azul&cap=19-23'
tela 07-about            '?tema=claro&sobre=1'
tela 08-about-dark       '?tema=escuro&sobre=1'
tela 09-books            '?tema=claro&livros=1&cap=43-3'
tela 10-home             '?tema=claro&inicio=1&cap=40-1'
echo "== no parameter (saves in ~/.local/share/bible-king-james-version-kjv):"
tela 11-open-normal ''
find "$HOME/.local/share/bible-king-james-version-kjv" -type f | head -5

echo "== menu install and remove, in a temporary HOME:"
H="$T/home"; mkdir -p "$H"
HOME="$H" KJV_SEM_PAUSA=1 ./instalar-menu.sh </dev/null >/dev/null
if [ -x "$H/.local/share/bible-king-james-version-kjv-app/bible-king-james-version-kjv" ] && \
   grep -q '^Name=King James Bible (KJV)$' "$H/.local/share/applications/bible-king-james-version-kjv.desktop"; then echo MENU_OK; else echo MENU_FAILED; fi
HOME="$H" KJV_SEM_PAUSA=1 "$H/.local/share/bible-king-james-version-kjv-app/desinstalar.sh" </dev/null >/dev/null
if [ ! -e "$H/.local/share/bible-king-james-version-kjv-app" ] && [ ! -e "$H/.local/share/applications/bible-king-james-version-kjv.desktop" ] && \
   [ -f "$T/BibleKingJamesVersionKJV/bible-king-james-version-kjv" ]; then echo REMOVE_OK; else echo REMOVE_FAILED; fi
