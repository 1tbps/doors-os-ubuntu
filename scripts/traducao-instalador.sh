#!/usr/bin/env bash
# Tradução pt_BR do instalador (Calamares) com frases do Alpendre no lugar das da tradução oficial.
# O Calamares lê /usr/share/calamares/lang/calamares_pt_BR.qm antes da tradução embutida nele,
# então aqui sai a tradução completa da MESMA versão do Calamares da ISO, só com estas trocas.
#   scripts/traducao-instalador.sh <URL-do-calamares_pt_BR.ts> <saída.qm>
# Se algo falhar (sem rede, frase mudou na tradução oficial...), avisa e não grava nada:
# a ISO sai com a tradução oficial.
set -uo pipefail
URL=$1; SAIDA=$2
LRELEASE=${LRELEASE:-/usr/lib/qt6/bin/lrelease}
aviso() { echo "AVISO (tradução do instalador): $1 — fica a tradução oficial do Calamares" >&2; exit 0; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
wget -qO "$t/pt_BR.ts" "$URL" || aviso "não consegui baixar $URL"
# troca: o texto original (em inglês) | o novo texto em português (no formato do .ts)
trocas=(
  'Welcome to the %1 installer&lt;/h1&gt;|&lt;h1&gt;Bem-vindo ao instalador do %1&lt;/h1&gt;'
  'This program will ask you some questions and set up %2 on your computer.|Este programa vai fazer algumas perguntas e instalar o %2 no computador.'
  # a mesma frase nas duas bases: o Calamares do Ubuntu (3.3) traz "Formatar o disco / isso vai
  # excluir" e o do Debian (3.4) "Apagar disco / Isto excluirá"
  'Erase disk&lt;/strong&gt;&lt;br/&gt;This will &lt;font color="red"&gt;delete&lt;/font&gt; all data currently present|&lt;strong&gt;Apagar disco&lt;/strong&gt;&lt;br/&gt;Isto &lt;font color="red"&gt;excluirá&lt;/font&gt; todos os dados presentes atualmente no dispositivo de armazenamento selecionado.'
  # a tradução oficial perdeu o %: o resumo mostrava "Configure timezone para 1"
  '<source>Set timezone to %1.</source>|Definir o fuso horário para %1.'
)
for tr in "${trocas[@]}"; do
  orig=${tr%%|*}; novo=${tr#*|}
  # a linha <translation> logo depois da linha <source> com o texto original
  awk -v o="$orig" -v n="$novo" '
    BEGIN { gsub(/\&/, "\\\\&", n) }   # o & do sub() quer dizer "o texto achado"
    index($0, "<source>") && index($0, o) { achou = 1; print; next }
    achou && /<translation/ { sub(/<translation[^>]*>.*<\/translation>/, "<translation>" n "</translation>"); achou = 0; trocou++ }
    { print }
    END { if (!trocou) exit 1 }' "$t/pt_BR.ts" > "$t/novo.ts" || aviso "não achei a frase \"$orig\""
  mv "$t/novo.ts" "$t/pt_BR.ts"
done
"$LRELEASE" -silent "$t/pt_BR.ts" -qm "$t/calamares_pt_BR.qm" || aviso "lrelease falhou"
install -D -m 644 "$t/calamares_pt_BR.qm" "$SAIDA"
echo "Tradução do instalador: $SAIDA"
