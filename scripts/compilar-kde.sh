#!/usr/bin/env bash
# Compila dentro do chroot da ISO, contra o KWin instalado nele, as partes do Doors que precisam
# ser compiladas a cada versão do Plasma, gera os .deb e instala:
#   doors-kwin-cantos  cantos arredondados + contorno colorido (packages/doors-kwin-cantos/fonte)
#   doors-kwin-botoes  decoração com botões redondos estilo macOS (packages/doors-kwin-botoes/fonte)
# Cada um é independente: se um não compilar, o outro segue e a ISO sai sem aquele (aviso no log).
# As ferramentas de compilação são removidas no fim (só as que este script instalou).
#   scripts/compilar-kde.sh <chroot> <pasta-de-saída dentro do chroot, em /tmp> <versão do Doors>
set -uo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); CH=$1; OUT=$2; VER=$3
no_chroot() { chroot "$CH" /usr/bin/env DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 "$@"; }
DEPS="cmake g++ make gettext extra-cmake-modules qt6-base-private-dev qt6-base-dev-tools qt6-5compat-dev
      libkf6configwidgets-dev libkf6kcmutils-dev libkf6i18n-dev libkf6coreaddons-dev libkf6guiaddons-dev
      libkf6iconthemes-dev libkf6windowsystem-dev kwin-dev libkdecorations3-dev libdrm-dev
      libepoxy-dev libxcb1-dev"
NOSSOS="doors-kwin-cantos doors-kwin-botoes"
antes=$(mktemp); no_chroot dpkg-query -W -f '${Package}\n' | sort > "$antes"
limpar() {
  depois=$(mktemp); no_chroot dpkg-query -W -f '${Package}\n' | sort > "$depois"
  # só as ferramentas de compilação; os nossos pacotes ficam (na dev 7 o de cantos saía junto)
  novos=$(comm -13 "$antes" "$depois" | grep -vxF -e doors-kwin-cantos -e doors-kwin-botoes | tr '\n' ' ')
  echo "tirando as ferramentas de compilação: $novos"
  [ -n "$novos" ] && no_chroot apt-get purge -y $novos >/dev/null
  rm -rf "$CH/tmp/compilar" "$antes" "$depois"
}
trap limpar EXIT
no_chroot apt-get install -y --no-install-recommends $DEPS || { echo "AVISO: ferramentas de compilação não instalaram"; exit 1; }
kwin=$(no_chroot dpkg-query -W -f '${Version}' kwin-wayland)

compilar() {  # nome descrição...
  local nome=$1 desc=$2 longa=$3 home=$4
  local T=/tmp/compilar/$nome P=$CH/tmp/compilar/$nome/pkg
  rm -rf "$CH$T"; mkdir -p "$CH$T"
  cp -r "$R/packages/$nome/fonte" "$CH$T/fonte"
  no_chroot cmake -S "$T/fonte" -B "$T/b" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DBUILD_TESTING=OFF \
    && no_chroot cmake --build "$T/b" -j"$(nproc)" \
    && no_chroot env DESTDIR="$T/pkg" cmake --install "$T/b" || return 1
  mkdir -p "$P/DEBIAN" "$P/usr/share/doc/$nome"
  cp "$R/packages/$nome/fonte/LICENSE" "$P/usr/share/doc/$nome/copyright"
  cat > "$P/DEBIAN/control" <<C
Package: $nome
Version: $VER
Architecture: amd64
Maintainer: Doors OS Project <noreply@doors-os.invalid>
Section: kde
Priority: optional
Depends: kwin-wayland (= $kwin)
Homepage: $home
Installed-Size: $(du -sk "$P" | cut -f1)
Description: $desc
$longa
 Compilado para o KWin $kwin (precisa ser recompilado a cada versão do Plasma).
C
  mkdir -p "$OUT"
  local deb="$OUT/${nome}_${VER}_amd64.deb"
  dpkg-deb --root-owner-group -Zxz --build "$P" "$deb" >/dev/null || return 1
  no_chroot dpkg -i "/tmp/doors-debs/$(basename "$deb")" || return 1
  no_chroot dpkg -s "$nome" >/dev/null && echo "OK: $nome instalado"
}
falhou=0
compilar doors-kwin-cantos "cantos arredondados e contorno colorido nas janelas (Doors OS)" \
" Efeito do KWin \"Rounded Corners\" (KDE-Rounded-Corners, de Matin Lotfaliei e
 colaboradores). Arredonda os cantos das janelas e desenha um contorno na cor de
 destaque na janela ativa." https://github.com/matinlotfali/KDE-Rounded-Corners \
  || { echo "AVISO: doors-kwin-cantos não compilou; a ISO vai sem cantos arredondados"; falhou=1; }
compilar doors-kwin-botoes "botões redondos estilo macOS nas janelas (Doors OS)" \
" Decoração de janelas \"Sierra Breeze Enhanced\" (de kupiqu e colaboradores),
 baseada no Breeze: botões redondos de fechar, minimizar e maximizar, seguindo o
 esquema de cores do Doors." https://github.com/kupiqu/SierraBreezeEnhanced \
  || { echo "AVISO: doors-kwin-botoes não compilou; a ISO vai com a decoração Breeze"; falhou=1; }
exit $falhou
