#!/usr/bin/env bash
# Baixa os temas de ícones de terceiros (versão fixa) para packages/doors-icones-extras/raiz.
# Só copia arquivos (ícones); não roda nada de quem fez o tema.
#   scripts/icones-extras.sh
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); D=$R/packages/doors-icones-extras/raiz/usr/share/icons
KORA_COMMIT=ff8ee3ce96b7a7a27fb9db8a2c872840bb05a96e   # bikass/kora (GPL-3.0)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
rm -rf "$D"; mkdir -p "$D"
git -C "$T" init -q kora
git -C "$T/kora" fetch -q --depth 1 https://github.com/bikass/kora "$KORA_COMMIT"
git -C "$T/kora" checkout -q FETCH_HEAD
cp -a "$T/kora/kora" "$T/kora/kora-pgrey" "$D/"
mkdir -p "$R/packages/doors-icones-extras/raiz/usr/share/doc/doors-icones-extras"
cp "$T/kora/LICENSE" "$R/packages/doors-icones-extras/raiz/usr/share/doc/doors-icones-extras/LICENSE.kora"
echo "OK: ícones extras em $D ($(du -sh "$D" | cut -f1))"
