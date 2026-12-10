#!/bin/bash
# =============================================================================
# desinstalar.sh (= uninstall) - removes the King James Bible (KJV) from the menu and the computer
# How to use: right-click and choose "Run as a Program".
# Or, in the Terminal:  ~/.local/share/bible-king-james-version-kjv-app/desinstalar.sh
# No password (no sudo). It does not touch the folder you downloaded.
# Deletes ~/.local/share/bible-king-james-version-kjv-app, the shortcut
# ~/.local/share/applications/bible-king-james-version-kjv.desktop, the saved preferences
# ~/.local/share/bible-king-james-version-kjv (and the cache ~/.cache/bible-king-james-version-kjv).
# (Copied from desinstalar.sh of the Reina-Valera 1909 Linux app.)
# =============================================================================
set -e

TITULO="King James Bible (KJV)"
LOG="${HOME:-/tmp}/bible-king-james-version-kjv-install.log"
avisar() {
    if [ "$1" = erro ]; then echo "$2" >&2; else echo "$2"; fi
    if [ -t 0 ] || [ -t 1 ]; then return 0; fi
    if [ -n "$DISPLAY$WAYLAND_DISPLAY" ] && command -v zenity >/dev/null 2>&1; then
        if [ "$1" = erro ]; then
            zenity --error --title="$TITULO" --no-wrap --text="$2" >/dev/null 2>&1 && return 0
        else
            zenity --info --title="$TITULO" --no-wrap --text="$2" >/dev/null 2>&1 && return 0
        fi
    fi
    if [ -n "$DISPLAY$WAYLAND_DISPLAY" ] && command -v notify-send >/dev/null 2>&1; then
        notify-send --app-name="$TITULO" "$TITULO" "$2" >/dev/null 2>&1 && return 0
    fi
    { echo "== $(date '+%Y-%m-%d %H:%M:%S') desinstalar.sh ($1)"; echo "$2"; echo; } >> "$LOG" 2>/dev/null || true
}
trap 'avisar erro "Error: it did not finish removing. In the Terminal, run ~/.local/share/bible-king-james-version-kjv-app/desinstalar.sh to see why."' ERR

if [ -z "$HOME" ] || [ ! -d "$HOME" ]; then
    trap - ERR; avisar erro "Error: the home folder (HOME) was not found."; exit 1
fi
DESTINO="$HOME/.local/share/bible-king-james-version-kjv-app"
DADOS="$HOME/.local/share/bible-king-james-version-kjv"
CACHE="$HOME/.cache/bible-king-james-version-kjv"
ATALHO="$HOME/.local/share/applications/bible-king-james-version-kjv.desktop"

rm -f "$ATALHO"
for p in "$DESTINO" "$DADOS" "$CACHE"; do
    case "$p" in
        */.local/share/bible-king-james-version-kjv-app|*/.local/share/bible-king-james-version-kjv|*/.cache/bible-king-james-version-kjv) rm -rf "$p" ;;
        *) trap - ERR; avisar erro "Error: unexpected folder, nothing was deleted."; exit 1 ;;
    esac
done

trap - ERR
avisar info "Done! The King James Bible (KJV) was removed from the menu and the computer.
The folder you downloaded (BibleKingJamesVersionKJV) was not deleted."
if [ -t 0 ] && [ -z "$KJV_SEM_PAUSA" ]; then
    read -r -p "Press ENTER to close..." _ || true
fi
