#!/bin/bash
# compilar.sh (= build) - builds the program "bible-king-james-version-kjv" (King James Bible for Linux) in linux/build/
# Needs (once):  sudo apt install -y build-essential pkg-config libwebkit2gtk-4.1-dev
# Run (WSL or Linux):  bash linux/compilar.sh     Expected: "Ready: .../build/bible-king-james-version-kjv"
# Usually you do not run it alone: empacotar.sh calls it and builds the .tar.gz.
set -e
cd "$(dirname "$0")"
mkdir -p build
gcc -O2 -Wall -Wextra -c src/app_linux.c -o build/app.o $(pkg-config --cflags gtk+-3.0 webkit2gtk-4.1)
gcc -o build/bible-king-james-version-kjv build/app.o $(pkg-config --libs gtk+-3.0 webkit2gtk-4.1)
echo "Ready: $(pwd)/build/bible-king-james-version-kjv"
