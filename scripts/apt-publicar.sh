#!/usr/bin/env bash
# Publica pacotes .deb no repositório APT do Doors OS (1tbps/doors-os-ubuntu-apt, GitHub Pages).
# Só usa dpkg-scanpackages, gzip, sha256sum e gpg (sem reprepro/apt-ftparchive).
#   scripts/apt-publicar.sh <pasta-com-debs> [--sem-enviar]
# Variáveis: DOORS_APT_CLONE (clone do repositório público, padrão ~/Projects/doors-os-ubuntu-apt)
#            DOORS_APT_GIT   (endereço para clonar, se o clone ainda não existe)
#            DOORS_CHAVES    (chave de assinatura, padrão ~/.local/share/doors-chaves; NUNCA no git):
#                            gnupg/, impressao-digital e doors-archive-keyring.asc
# O mais comum é publicar pelo GitHub: Actions > Publicar pacotes (.github/workflows/publicar-pacotes.yml).
# Atenção: um pacote só chega às máquinas instaladas se a versão for MAIOR que a publicada antes.
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); . "$R/config/doors.env"
DEBS=${1:?uso: apt-publicar.sh <pasta-com-debs> [--sem-enviar]}; ENVIAR=${2:-}
A=${DOORS_APT_CLONE:-$HOME/Projects/doors-os-ubuntu-apt}
K=${DOORS_CHAVES:-$HOME/.local/share/doors-chaves}
export GNUPGHOME=$K/gnupg; FPR=$(cat "$K/impressao-digital")
SUITE=$UBUNTU_SUITE; COMP=main; ARCH=amd64

[ -d "$A/.git" ] || git clone "${DOORS_APT_GIT:-https://github.com/1tbps/doors-os-ubuntu-apt}" "$A"
git -C "$A" pull -q --ff-only 2>/dev/null || true   # repositório vazio na primeira vez

# 1. pool: pool/main/<inicial>/<pacote>/<arquivo>.deb (versões antigas ficam: dá para voltar)
for d in "$DEBS"/*.deb; do
  p=$(dpkg-deb -f "$d" Package); dir=$A/pool/$COMP/${p:0:1}/$p
  mkdir -p "$dir"; cp "$d" "$dir/"; echo "  + $(basename "$d")"
done

# 2. índice dos pacotes
D=$A/dists/$SUITE; B=$D/$COMP/binary-$ARCH; mkdir -p "$B"
( cd "$A" && dpkg-scanpackages --multiversion --arch "$ARCH" pool/ /dev/null 2>/dev/null ) > "$B/Packages"
gzip -9nkf "$B/Packages"
cat > "$B/Release" <<E
Archive: $SUITE
Component: $COMP
Origin: Doors OS
Label: Doors OS
Architecture: $ARCH
E

# 3. Release assinado (InRelease e Release.gpg)
{
  echo "Origin: Doors OS"
  echo "Label: Doors OS"
  echo "Suite: $SUITE"
  echo "Codename: $SUITE"
  echo "Version: $UBUNTU_VERSION"
  echo "Date: $(LC_ALL=C date -Ru)"
  echo "Architectures: $ARCH all"
  echo "Components: $COMP"
  echo "Description: Doors OS $UBUNTU_VERSION: pacotes próprios"
  for h in MD5Sum:md5sum SHA256:sha256sum; do
    echo "${h%%:*}:"
    ( cd "$D" && for f in $COMP/binary-$ARCH/Packages $COMP/binary-$ARCH/Packages.gz $COMP/binary-$ARCH/Release; do
        printf ' %s %16d %s\n' "$(${h##*:} "$f" | cut -d' ' -f1)" "$(stat -c %s "$f")" "$f"
      done )
  done
} > "$D/Release"
rm -f "$D/InRelease" "$D/Release.gpg"
gpg --batch --yes --local-user "$FPR" --digest-algo SHA512 --clearsign -o "$D/InRelease" "$D/Release"
gpg --batch --yes --local-user "$FPR" --digest-algo SHA512 -abs -o "$D/Release.gpg" "$D/Release"

# 4. chave pública, página e README
cp "$K/doors-archive-keyring.asc" "$A/doors-archive-keyring.asc"
touch "$A/.nojekyll"
cat > "$A/README.md" <<E
# Doors OS base Ubuntu: repositório APT

Árvore pública do repositório de atualizações do Doors OS base Ubuntu, servida em
$DOORS_APT_URL

Gerada pelo \`scripts/apt-publicar.sh\` do repositório
[doors-os-ubuntu](https://github.com/1tbps/doors-os-ubuntu): não editar à mão.
Impressão digital da chave: \`$FPR\`
E
{
  echo "<!DOCTYPE html><meta charset=utf-8><title>Doors OS: repositório APT</title>"
  echo "<h1>Doors OS $UBUNTU_VERSION: repositório APT</h1>"
  echo "<p>Chave: <a href=doors-archive-keyring.asc>doors-archive-keyring.asc</a> (<code>$FPR</code>)</p><ul>"
  awk '/^Package:/{p=$2} /^Version:/{print "<li>" p " " $2 "</li>"}' "$B/Packages" | sort -u
  echo "</ul>"
} > "$A/index.html"

# 5. enviar
git -C "$A" add -A
if git -C "$A" diff --cached --quiet; then echo "Nada mudou."; exit 0; fi
git -C "$A" commit -q -m "Pacotes publicados em $(date -u +%Y-%m-%d\ %H:%M) UTC"
if [ "$ENVIAR" != --sem-enviar ]; then
  git -C "$A" push -q -u origin HEAD:main
  echo "Publicado: $DOORS_APT_URL (o Pages leva cerca de 1 minuto para atualizar)"
fi
