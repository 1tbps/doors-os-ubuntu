#!/usr/bin/env bash
# Gera os .deb dos pacotes próprios do Doors OS que não precisam ser compilados
# (os doors-kwin-* são compilados dentro do sistema pelo scripts/build.sh).
#   scripts/empacotar-pacotes.sh <pasta-de-saída>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); . "$R/config/doors.env"
OUT=${1:?pasta de saída}; mkdir -p "$OUT"
"$R/scripts/empacotar-release.sh" "$OUT"
for p in doors-corporativo doors-oh-my-bash doors-kde-tema doors-papeis-de-parede doors-plymouth; do
  "$R/scripts/empacotar-raiz.sh" "$p" "$OUT" "$DOORS_VERSION"
done
"$R/scripts/empacotar-digitacao.sh" "$OUT"
# Kora e Colloid (baixados em versão fixa); se falhar, segue sem eles
RAIZ=$(mktemp -d); chmod 755 "$RAIZ"
if "$R/scripts/icones-extras.sh" "$RAIZ"; then
  "$R/scripts/empacotar-raiz.sh" doors-icones-extras "$OUT" "$DOORS_VERSION" "$RAIZ"
else
  echo "AVISO: scripts/icones-extras.sh falhou (sem doors-icones-extras)" >&2
fi
rm -rf "$RAIZ"
