#!/usr/bin/env bash
# Monta a ISO no seu computador (Mac com Docker Desktop, ou Linux com Docker).
#
#   scripts/builder.sh            monta a ISO (leva uns 40 minutos na primeira vez)
#   scripts/builder.sh shell      abre um terminal dentro do ambiente de build
#
# A ISO pronta aparece em ~/Projetos/alpendre-os-ubuntu-isos (mude com ALPENDRE_ISOS=/outra/pasta).
# O sistema em construção fica num volume do Docker, não numa pasta do Mac: as pastas
# compartilhadas do Mac não aceitam os arquivos especiais de um sistema Linux.
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
ISOS=${ALPENDRE_ISOS:-$HOME/Projetos/alpendre-os-ubuntu-isos}
IMG=alpendre-ubuntu-builder
mkdir -p "$ISOS"
docker build --platform linux/amd64 -t "$IMG" "$REPO/builder"
tty=""; [ -t 0 ] && tty="-it"
if [ "${1:-}" = shell ]; then cmd=(bash); else cmd=(bash /alpendre/repo/scripts/build.sh); fi
exec docker run --rm $tty --privileged --platform linux/amd64 \
  -v "$REPO":/alpendre/repo:ro -v "$ISOS":/alpendre/isos -v alpendre-ubuntu-build:/alpendre/build \
  "$IMG" "${cmd[@]}"
