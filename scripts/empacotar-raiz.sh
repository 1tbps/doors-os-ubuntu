#!/usr/bin/env bash
# Gera um .deb a partir de packages/<nome>/raiz (arquivos) e packages/<nome>/DEBIAN.
#   scripts/empacotar-raiz.sh <nome> <pasta-de-saída> <versão>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); P=$R/packages/$1; OUT=$2; VER=$3
T=$(mktemp -d); cp -r "$P/raiz" "$T/pkg"; cp -r "$P/DEBIAN" "$T/pkg/DEBIAN"
sed -i "s/@VERSION@/$VER/" "$T/pkg/DEBIAN/control"
echo "Installed-Size: $(du -sk "$T/pkg" --exclude=DEBIAN | cut -f1)" >> "$T/pkg/DEBIAN/control"
mkdir -p "$OUT"; dpkg-deb --root-owner-group -Zxz --build "$T/pkg" "$OUT/${1}_${VER}_all.deb" >/dev/null
rm -rf "$T"; echo "$OUT/${1}_${VER}_all.deb"
