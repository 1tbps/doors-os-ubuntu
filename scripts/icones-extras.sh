#!/usr/bin/env bash
# Baixa os temas de ícones de terceiros (versão fixa) para packages/doors-icones-extras/raiz.
# Kora: só copia os arquivos. Colloid: roda o install.sh do autor (versão fixa, revisado; o
# Fernando aprovou em 09/12), com destino na pasta do pacote; se falhar, segue sem o Colloid.
#   scripts/icones-extras.sh
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); D=$R/packages/doors-icones-extras/raiz/usr/share/icons
KORA_COMMIT=ff8ee3ce96b7a7a27fb9db8a2c872840bb05a96e   # bikass/kora (GPL-3.0)
COLLOID_COMMIT=ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a # vinceliuice/Colloid-icon-theme (GPL-3.0)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
rm -rf "$D"; mkdir -p "$D"
git -C "$T" init -q kora
git -C "$T/kora" fetch -q --depth 1 https://github.com/bikass/kora "$KORA_COMMIT"
git -C "$T/kora" checkout -q FETCH_HEAD
cp -a "$T/kora/kora" "$T/kora/kora-pgrey" "$D/"
mkdir -p "$R/packages/doors-icones-extras/raiz/usr/share/doc/doors-icones-extras"
cp "$T/kora/LICENSE" "$R/packages/doors-icones-extras/raiz/usr/share/doc/doors-icones-extras/LICENSE.kora"
# Colloid (claro, escuro e o padrão), com o logo do KDE no lugar da maçã (-p)
if git -C "$T" init -q colloid \
   && git -C "$T/colloid" fetch -q --depth 1 https://github.com/vinceliuice/Colloid-icon-theme "$COLLOID_COMMIT" \
   && git -C "$T/colloid" checkout -q FETCH_HEAD; then
  mkdir -p "$T/bin"; printf '#!/bin/sh\nexit 0\n' > "$T/bin/gtk-update-icon-cache"; chmod +x "$T/bin/gtk-update-icon-cache"
  if ( cd "$T/colloid" && PATH="$T/bin:$PATH" bash ./install.sh -d "$D" -p ) >/dev/null; then
    cp "$T/colloid/LICENSE" "$R/packages/doors-icones-extras/raiz/usr/share/doc/doors-icones-extras/LICENSE.colloid" 2>/dev/null || true
  else
    echo "AVISO: o instalador do Colloid falhou; segue sem ele" >&2
    rm -rf "$D"/Colloid*
  fi
else
  echo "AVISO: não baixou o Colloid; segue sem ele" >&2
fi
find "$D" -name icon-theme.cache -delete
echo "OK: ícones extras em $D ($(du -sh "$D" | cut -f1))"
