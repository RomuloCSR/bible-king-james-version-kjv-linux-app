#!/bin/bash
# empacotar.sh (= package) - builds release-1.0/BibleKingJamesVersionKJV-Linux.tar.gz (outside git): folder
# BibleKingJamesVersionKJV with the program bible-king-james-version-kjv, ui/, icon, instalar-menu.sh,
# desinstalar.sh and README.txt. The ui/ folder is copied from the repository root each time (do not duplicate it by hand).
# Run (WSL, in the repository folder):  bash linux/empacotar.sh [name.tar.gz]
# Expected: the size and the SHA-256 of the .tar.gz.
set -e
cd "$(dirname "$0")"
NOME="${1:-BibleKingJamesVersionKJV-Linux.tar.gz}"
SAIDA="$(cd .. && pwd)/release-1.0"  # repository root
mkdir -p "$SAIDA"

# Build in a Linux folder (file permissions do not work on the Windows disk)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -r src compilar.sh "$TMP/"
sed -i 's/\r$//' "$TMP/compilar.sh"
bash "$TMP/compilar.sh"

P="$TMP/pacote/BibleKingJamesVersionKJV"
mkdir -p "$P"
cp "$TMP/build/bible-king-james-version-kjv" "$P/"
cp -r ../ui "$P/"
cp bible-king-james-version-kjv.png instalar-menu.sh desinstalar.sh "$P/"
sed -i 's/\r$//' "$P/instalar-menu.sh" "$P/desinstalar.sh"

cat > "$P/README.txt" <<'EOF'
Holy Bible · King James Version (KJV) - Version 12/2026 · Public Domain
App for Linux computers - App version 1.0 · text v.12/26

TO OPEN
Double-click "bible-king-james-version-kjv" (if it asks, choose "Run").
Or, in the Terminal, inside this folder:  ./bible-king-james-version-kjv
It does not need internet.

TO PUT IT IN THE APPLICATIONS MENU (no password)
Right-click "instalar-menu.sh" and choose "Run as a Program".
Or, in the Terminal, inside this folder:  ./instalar-menu.sh
Then look for "King James Bible (KJV)" in the menu.

TO REMOVE IT FROM THE MENU AND THE COMPUTER
In the Terminal:  ~/.local/share/bible-king-james-version-kjv-app/desinstalar.sh

IF IT DOES NOT OPEN
Install the missing piece (only once):
  sudo apt install -y libwebkit2gtk-4.1-0
If it says the file is not executable, in the Terminal, inside this folder:
  chmod +x bible-king-james-version-kjv instalar-menu.sh desinstalar.sh

NEEDS
Ubuntu 24.04 or newer, or another similar Linux.

Text: King James Version (standardized 1769 text), unchanged, public domain, from eBible.org:
https://ebible.org/find/details.php?id=eng-kjv2006
Open project: https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app
Found an error? Please report it only on GitHub, in the Issues tab:
https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app/issues
Read online: https://www.biblialivre.app.br/bible-king-james-version-kjv/
Free, with no ads and no sign-up.
Voluntary donations to the ministry via PayPal: rocosari@gmail.com
EOF

find "$P" -type d -exec chmod 0755 {} +
find "$P" -type f -exec chmod 0644 {} +
chmod 0755 "$P/bible-king-james-version-kjv" "$P/instalar-menu.sh" "$P/desinstalar.sh"

rm -f "$SAIDA/$NOME"
tar --sort=name --owner=0 --group=0 --numeric-owner -czf "$SAIDA/$NOME" -C "$TMP/pacote" BibleKingJamesVersionKJV
ls -l "$SAIDA/$NOME"
sha256sum "$SAIDA/$NOME"
