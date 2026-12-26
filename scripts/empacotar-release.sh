#!/usr/bin/env bash
# Gera o .deb do alpendre-release: os textos @...@ dos arquivos vêm do config/alpendre.env.
#   scripts/empacotar-release.sh <pasta-de-saída>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); . "$R/config/alpendre.env"
OUT=${1:?pasta de saída}
BASE=${ALPENDRE_VERSION%%~*}; DEV=""
case "$ALPENDRE_VERSION" in *~dev*) DEV=" dev ${ALPENDRE_VERSION##*~dev}" ;; esac
NOME_BONITO="Alpendre OS $BASE $ALPENDRE_CODENAME$DEV"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp -a "$R/packages/alpendre-release/raiz/." "$T/"
# só arquivos de texto (a chave em /usr/share/keyrings é binária)
find "$T" -type f -not -path '*/keyrings/*' -exec sed -i \
  -e "s|@NOME_BONITO@|$NOME_BONITO|g" -e "s|@ALPENDRE_VERSION@|$ALPENDRE_VERSION|g" \
  -e "s|@ALPENDRE_CODENAME@|$ALPENDRE_CODENAME|g" -e "s|@UBUNTU_VERSION@|$UBUNTU_VERSION|g" \
  -e "s|@UBUNTU_SUITE@|$UBUNTU_SUITE|g" -e "s|@ALPENDRE_APT_URL@|$ALPENDRE_APT_URL|g" {} +
"$R/scripts/empacotar-raiz.sh" alpendre-release "$OUT" "$ALPENDRE_VERSION" "$T"
