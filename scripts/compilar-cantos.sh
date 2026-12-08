#!/usr/bin/env bash
# Compila o doors-kwin-cantos (packages/doors-kwin-cantos/fonte) dentro do chroot da ISO,
# contra o KWin instalado nele, gera o .deb e instala. As ferramentas de compilação são
# removidas no fim (só as que este script instalou).
#   scripts/compilar-cantos.sh <chroot> <pasta-de-saída dentro do chroot> <versão do Doors>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); CH=$1; OUT=$2; VER=$3
no_chroot() { chroot "$CH" /usr/bin/env DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 "$@"; }
DEPS="cmake g++ make gettext extra-cmake-modules qt6-base-private-dev qt6-base-dev-tools
      libkf6configwidgets-dev libkf6kcmutils-dev libkf6i18n-dev kwin-dev libdrm-dev
      libepoxy-dev libxcb1-dev"
antes=$(mktemp); no_chroot dpkg-query -W -f '${Package}\n' | sort > "$antes"
limpar() {
  depois=$(mktemp); no_chroot dpkg-query -W -f '${Package}\n' | sort > "$depois"
  # só as ferramentas de compilação; o próprio doors-kwin-cantos fica (na dev 7 ele saía junto)
  novos=$(comm -13 "$antes" "$depois" | grep -vx doors-kwin-cantos | tr '\n' ' ')
  echo "tirando as ferramentas de compilação: $novos"
  [ -n "$novos" ] && no_chroot apt-get purge -y $novos >/dev/null || true
  no_chroot dpkg -s doors-kwin-cantos >/dev/null || { echo "ERRO: doors-kwin-cantos sumiu"; exit 1; }
  rm -rf "$CH/tmp/cantos" "$antes" "$depois"
}
trap limpar EXIT
no_chroot apt-get install -y --no-install-recommends $DEPS
rm -rf "$CH/tmp/cantos"; mkdir -p "$CH/tmp/cantos"
cp -r "$R/packages/doors-kwin-cantos/fonte" "$CH/tmp/cantos/fonte"
no_chroot cmake -S /tmp/cantos/fonte -B /tmp/cantos/b -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DBUILD_TESTING=OFF
no_chroot cmake --build /tmp/cantos/b -j"$(nproc)"
no_chroot env DESTDIR=/tmp/cantos/pkg cmake --install /tmp/cantos/b
# o pacote só serve para esta versão exata do KWin
kwin=$(no_chroot dpkg-query -W -f '${Version}' kwin-wayland)
P=$CH/tmp/cantos/pkg; mkdir -p "$P/DEBIAN" "$P/usr/share/doc/doors-kwin-cantos"
cp "$R/packages/doors-kwin-cantos/fonte/LICENSE" "$P/usr/share/doc/doors-kwin-cantos/copyright"
cat > "$P/DEBIAN/control" <<C
Package: doors-kwin-cantos
Version: $VER
Architecture: amd64
Maintainer: Doors OS Project <noreply@doors-os.invalid>
Section: kde
Priority: optional
Depends: kwin-wayland (= $kwin)
Homepage: https://github.com/matinlotfali/KDE-Rounded-Corners
Installed-Size: $(du -sk "$P" | cut -f1)
Description: cantos arredondados e contorno colorido nas janelas (Doors OS)
 Efeito do KWin "Rounded Corners" (KDE-Rounded-Corners, de Matin Lotfaliei e
 colaboradores), compilado para o KWin $kwin. Arredonda os cantos das janelas
 e desenha um contorno na cor de destaque na janela ativa.
C
mkdir -p "$OUT"
deb="$OUT/doors-kwin-cantos_${VER}_amd64.deb"
dpkg-deb --root-owner-group -Zxz --build "$P" "$deb" >/dev/null
no_chroot dpkg -i "/tmp/doors-debs/$(basename "$deb")"
