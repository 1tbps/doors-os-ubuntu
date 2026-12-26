#!/usr/bin/env bash
# Gera a ISO do Alpendre OS base Ubuntu. Roda DENTRO do container de build
# (scripts/builder.sh no Mac, ou o GitHub Actions). Só UEFI, com Secure Boot.
#
#   scripts/build.sh [edição]   edição = uma pasta de config/edicoes (padrão: kde)
#
# O que é comum a todas as edições fica em config/pacotes, config/includes e config/hooks;
# o de cada área de trabalho, em config/edicoes/<edição> (pacotes.list, alpendre.list,
# alpendre-se-houver.list, includes/ e hooks/, todos opcionais, e edicao.env).
#
#   /alpendre/repo   este repositório
#   /alpendre/build  pasta de trabalho (apagada a cada build)
#   /alpendre/isos   onde a ISO fica pronta
set -euo pipefail
R=${ALPENDRE_REPO:-/alpendre/repo}; . "$R/config/alpendre.env"
EDICAO=${1:-${ALPENDRE_EDICAO:-kde}}; E=$R/config/edicoes/$EDICAO
[ -f "$E/edicao.env" ] || { echo "edição desconhecida: $EDICAO (veja config/edicoes)" >&2; exit 1; }
. "$E/edicao.env"
W=${ALPENDRE_WORK:-/alpendre/build}; CH=$W/chroot; IMG=$W/iso; OUT=${ALPENDRE_OUT:-/alpendre/isos}
NOME="alpendre-os-${ALPENDRE_VERSION//\~/-}-$EDICAO-amd64"
BASE=${ALPENDRE_VERSION%%~*}; DEV=""
case "$ALPENDRE_VERSION" in *~dev*) DEV=" dev ${ALPENDRE_VERSION##*~dev}" ;; esac
NOME_BONITO="Alpendre OS $BASE $ALPENDRE_CODENAME$DEV"        # ex.: Alpendre OS 26.10 Arco dev 1
ROTULO="Alpendre OS $BASE $ALPENDRE_CODENAME"

etapa() { echo; echo "=== $(date +%H:%M:%S) $* ==="; }
no_chroot() { chroot "$CH" /usr/bin/env DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 "$@"; }
lista() { for f in "$@"; do [ -f "$f" ] && { grep -hv '^\s*\(#\|$\)' "$f" || true; }; done; true; }   # arquivos que não existem são pulados
desmontar() { for m in dev/pts dev proc sys run; do umount -l "$CH/$m" 2>/dev/null || true; done; }

etapa "1. Sistema base (Ubuntu $UBUNTU_VERSION, $UBUNTU_SUITE)"
desmontar
mkdir -p "$W"; find "$W" -mindepth 1 -maxdepth 1 -exec rm -rf {} +   # $W pode ser um volume montado
mkdir -p "$CH" "$IMG" "$OUT"
# Dentro do Docker o debootstrap troca o /proc do sistema novo por um atalho para o /proc de
# fora, que vira um laço dentro do chroot e derruba o rust-coreutils do Ubuntu 26.10.
# O container roda privilegiado e consegue montar /proc de verdade, então desligamos a detecção.
rm -f /.dockerenv
script=/usr/share/debootstrap/scripts/$UBUNTU_SUITE
[ -e "$script" ] || script=/usr/share/debootstrap/scripts/gutsy   # codinome novo que o debootstrap ainda não conhece
debootstrap --arch=amd64 --variant=minbase --components=main,restricted,universe,multiverse \
  "$UBUNTU_SUITE" "$CH" "$UBUNTU_MIRROR" "$script" \
  || { echo "--- debootstrap.log ---"; tail -60 "$CH/debootstrap/debootstrap.log"; exit 1; }
cat > "$CH/etc/apt/sources.list.d/ubuntu.sources" <<S
Types: deb
URIs: $UBUNTU_MIRROR
Suites: $UBUNTU_SUITE $UBUNTU_SUITE-updates $UBUNTU_SUITE-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu
Suites: $UBUNTU_SUITE-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
S
rm -f "$CH/etc/apt/sources.list"
mount --bind /dev "$CH/dev"; mount --bind /dev/pts "$CH/dev/pts"
mount -t proc proc "$CH/proc"; mount -t sysfs sys "$CH/sys"; mount -t tmpfs tmpfs "$CH/run"
trap desmontar EXIT
cp /etc/resolv.conf "$CH/etc/resolv.conf" 2>/dev/null || echo "nameserver 1.1.1.1" > "$CH/etc/resolv.conf"
# nenhum serviço sobe dentro do chroot durante o build
printf '#!/bin/sh\nexit 101\n' > "$CH/usr/sbin/policy-rc.d"; chmod +x "$CH/usr/sbin/policy-rc.d"
echo "alpendre" > "$CH/etc/hostname"

etapa "2. Repositórios extras (Sublime, Chrome, Firefox) e bloqueio do Snap"
cp -r --preserve=mode,timestamps,links "$R/config/includes/etc/apt/." "$CH/etc/apt/"
mkdir -p "$CH/etc/apt/keyrings" "$CH/usr/share/keyrings"
# Cada chave só entra se for a esperada (impressões digitais conferidas em 2026-12-13); se o
# fornecedor trocar a chave, a montagem para aqui e a impressão nova é conferida à mão.
chave() {  # chave URL DESTINO IMPRESSAO-DIGITAL...
  local t; t=$(mktemp); wget -qO "$t" "$1"
  local tem; tem=$(gpg --show-keys --with-colons "$t" | awk -F: '/^pub/ { p = 1 } /^fpr/ && p { print $10; p = 0 }' | sort | tr '\n' ' ')
  local quer; quer=$(printf '%s\n' "${@:3}" | sort | tr '\n' ' ')
  [ "$tem" = "$quer" ] || { echo "ERRO: chave de $1 não confere: veio [$tem], esperado [$quer]" >&2; exit 1; }
  case "$2" in *.gpg) gpg --dearmor < "$t" > "$t.gpg"; mv "$t.gpg" "$t" ;; esac
  install -m 644 "$t" "$2"; rm -f "$t"
}
chave https://download.sublimetext.com/sublimehq-pub.gpg "$CH/etc/apt/keyrings/sublimehq-pub.asc" \
  1EDDE2CDFC025D17F6DA9EC0ADAE6AD28A8F901A 1B64279675A4299DCFC70858CA464A9A222D23D0 EBC733B78AAB352DC773BF857FE2FA12CF6E38F2
chave https://dl.google.com/linux/linux_signing_key.pub "$CH/usr/share/keyrings/google-chrome.gpg" \
  EB4C1BFD4F042F6DDDCCEC917721F63BD38B4796
chave https://packages.mozilla.org/apt/repo-signing-key.gpg "$CH/usr/share/keyrings/packages.mozilla.org.asc" \
  35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3

etapa "3. Pacotes"
no_chroot apt-get update
no_chroot apt-get install -y ca-certificates
no_chroot apt-get update   # de novo: os repositórios HTTPS (Sublime, Chrome, Firefox) só leem com os certificados instalados
no_chroot apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold $(lista "$R"/config/pacotes/base.list "$E"/pacotes.list "$R"/config/pacotes/apps.list "$R"/config/pacotes/corporativo.list)
for p in $(lista "$R/config/pacotes/remover.list"); do
  no_chroot dpkg -s "$p" >/dev/null 2>&1 && no_chroot apt-get purge -y "$p" || true
done
no_chroot apt-get autoremove -y --purge
# com Xorg e sem o driver de entrada, a tela de login aparece mas o teclado e o mouse não respondem
if no_chroot dpkg -s xserver-xorg-core >/dev/null 2>&1 && ! no_chroot dpkg -s xserver-xorg-input-libinput >/dev/null 2>&1; then
  echo "ERRO: o Xorg entrou sem o xserver-xorg-input-libinput (teclado e mouse não funcionariam no login)" >&2; exit 1
fi
# o Chrome cria o próprio arquivo de repositório; fica só o nosso
rm -f "$CH/etc/apt/sources.list.d/google-chrome.list"
# Identificação do Alpendre OS (os-release, issue) e repositório de atualizações (chave + alpendre.sources).
# Com ele instalado, os componentes do Alpendre vêm do APT do Alpendre, como nas máquinas instaladas.
deb=$("$R/scripts/empacotar-release.sh" "$CH/tmp/alpendre-debs")
no_chroot dpkg -i "/tmp/alpendre-debs/$(basename "$deb")"
no_chroot apt-get update
# Componentes do Alpendre (repositório alpendre-componentes: Digitação, etiqueta, tema, papéis de parede...).
# Digitação e Corporativo vêm instalados; o instalador remove se a pessoa desmarcar nos Opcionais.
no_chroot apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold $(lista "$R/config/pacotes/alpendre.list" "$E/alpendre.list")
# Componentes da edição que podem ainda não estar publicados para esta versão (na KDE, os
# alpendre-kwin-*, que dependem da versão exata do KWin): sem eles a ISO sai, com aviso no log.
# Para tê-los: Actions > Publicar componentes no alpendre-componentes, e monte de novo.
for p in $(lista "$E/alpendre-se-houver.list"); do
  no_chroot apt-get install -y --no-install-recommends "$p" \
    || echo "AVISO: $p não está publicado para esta versão (ISO sai sem ele)" >&2
done
# Para testar componentes ainda não publicados: ALPENDRE_DEBS_EXTRA=<pasta com .deb gerados pelo
# scripts/empacotar.sh do alpendre-componentes>. Entram por cima dos do APT.
if [ -n "${ALPENDRE_DEBS_EXTRA:-}" ]; then
  mkdir -p "$CH/tmp/alpendre-extra"; cp "$ALPENDRE_DEBS_EXTRA"/*.deb "$CH/tmp/alpendre-extra/"
  no_chroot sh -c 'apt-get install -y --allow-downgrades /tmp/alpendre-extra/*.deb'
fi
# Cópia do Alpendre Digitação e do Corporativo: quem desmarcar na instalação consegue
# instalar depois pelo "Programas opcionais", mesmo sem internet.
mkdir -p "$CH/var/lib/alpendre/pacotes"
no_chroot sh -c 'cd /var/lib/alpendre/pacotes && apt-get download alpendre-digitacao alpendre-corporativo'
for p in alpendre-digitacao alpendre-corporativo; do   # a versão de teste, se houver, no lugar da do APT
  if ls "$CH"/tmp/alpendre-extra/"$p"_*.deb >/dev/null 2>&1; then
    rm -f "$CH"/var/lib/alpendre/pacotes/"$p"_*.deb; cp "$CH"/tmp/alpendre-extra/"$p"_*.deb "$CH/var/lib/alpendre/pacotes/"
  fi
done
rm -rf "$CH/tmp/alpendre-debs" "$CH/tmp/alpendre-extra"

etapa "4. Arquivos do Alpendre (depois dos pacotes, para valerem os nossos)"
cp -r --preserve=mode,timestamps,links "$R/config/includes/." "$CH/"   # sem copiar o dono: tudo fica do root
[ -d "$E/includes" ] && cp -r --preserve=mode,timestamps,links "$E/includes/." "$CH/"   # os da edição por cima
sed -i "s/@VERSION@/$BASE $ALPENDRE_CODENAME$DEV/g" "$CH/etc/calamares/branding/alpendre/branding.desc"
# Tradução pt_BR do instalador com as frases do Alpendre ("Bem-vindo ao instalador do...", "Este
# programa vai fazer algumas perguntas..."), a partir da tradução da mesma versão do Calamares
# (do Calamares no GitHub: a versão do Ubuntu só muda o empacotamento). Se falhar, a ISO sai
# com a tradução oficial.
cal=$(chroot "$CH" dpkg-query -W -f='${Version}' calamares)
"$R/scripts/traducao-instalador.sh" "https://raw.githubusercontent.com/calamares/calamares/v${cal%%-*}/lang/calamares_pt_BR.ts" "$CH/usr/share/calamares/lang/calamares_pt_BR.qm"

# garantia: nada do sistema pode ficar com outro dono (o sudo se recusa a funcionar)
chown root:root "$CH" "$CH/etc" "$CH/usr" "$CH/usr/bin" "$CH/usr/lib" "$CH/usr/share" "$CH/etc/xdg" "$CH/etc/calamares"

etapa "5. Hooks"
for h in "$R"/config/hooks/*.chroot "$E"/hooks/*.chroot; do   # comuns, depois os da edição
  [ -f "$h" ] || continue
  echo "-- $(basename "$h")"; cp "$h" "$CH/tmp/hook"; no_chroot sh -e /tmp/hook; rm -f "$CH/tmp/hook"
done

etapa "6. Identificação do sistema"
# Fica no pacote alpendre-release (etapa 3): ele desvia o os-release e o issue do base-files,
# então as atualizações do Ubuntu não devolvem o nome "Ubuntu".
grep PRETTY_NAME "$CH/usr/lib/os-release"

etapa "7. Limpeza, initramfs e squashfs"
no_chroot update-initramfs -c -k all 2>/dev/null || no_chroot update-initramfs -u -k all
no_chroot apt-get clean
rm -f "$CH/usr/sbin/policy-rc.d"
rm -rf "$CH"/tmp/* "$CH"/var/lib/apt/lists/* "$CH"/var/cache/apt/*.bin "$CH"/var/log/*.log
: > "$CH/etc/machine-id"; rm -f "$CH/var/lib/dbus/machine-id"
rm -f "$CH"/etc/ssh/ssh_host_*   # cada computador gera as suas chaves do SSH
ln -sf ../run/systemd/resolve/stub-resolv.conf "$CH/etc/resolv.conf"
desmontar; trap - EXIT
mkdir -p "$IMG/casper" "$IMG/boot/grub" "$IMG/EFI/boot" "$IMG/.disk"
cp "$(ls -1 "$CH"/boot/vmlinuz-* | sort -V | tail -1)" "$IMG/casper/vmlinuz"
cp "$(ls -1 "$CH"/boot/initrd.img-* | sort -V | tail -1)" "$IMG/casper/initrd"
chroot "$CH" dpkg-query -W --showformat='${Package} ${Version}\n' > "$IMG/casper/filesystem.manifest"
du -sx --block-size=1 "$CH" | cut -f1 > "$IMG/casper/filesystem.size"
mksquashfs "$CH" "$IMG/casper/filesystem.squashfs" -comp zstd -Xcompression-level 19 -noappend -wildcards -e 'proc/*' 'sys/*' 'dev/*' 'run/*' 'tmp/*'

etapa "8. Boot UEFI com Secure Boot (shim e GRUB assinados pela Microsoft/Canonical)"
shim=$CH/usr/lib/shim/shimx64.efi.dualsigned; [ -e "$shim" ] || shim=$CH/usr/lib/shim/shimx64.efi.signed.latest
cp "$shim" "$IMG/EFI/boot/bootx64.efi"
cp "$CH/usr/lib/shim/mmx64.efi" "$IMG/EFI/boot/mmx64.efi"
# gcdx64 = GRUB assinado do Ubuntu para CD/pendrive: acha o disco pelo /.disk/info e lê /boot/grub/grub.cfg
cp "$CH/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed" "$IMG/EFI/boot/grubx64.efi"
echo "$ROTULO \"${ALPENDRE_CODENAME}\" - amd64 ($(date +%Y%m%d))" > "$IMG/.disk/info"
cp -r "$CH/usr/share/grub/unicode.pf2" "$IMG/boot/grub/" 2>/dev/null || true
# menu do pendrive com o tema do Alpendre (alpendre-grub-tema), o mesmo do menu do sistema instalado; o
# GRUB assinado já traz o gfxterm, o gfxmenu e os leitores de PNG e JPEG embutidos
mkdir -p "$IMG/boot/grub/themes"
cp -r "$CH/usr/share/grub/themes/alpendre" "$IMG/boot/grub/themes/"
cat > "$IMG/boot/grub/grub.cfg" <<G
set timeout=5
set default=0
# vem de dentro do GRUB assinado, por isso vale também com o Secure Boot (sem ela, os acentos viram quadradinhos)
loadfont unicode
set menu_color_normal=white/black
set menu_color_highlight=black/light-gray
if [ -e /boot/grub/themes/alpendre/theme.txt ]; then
  # com o Secure Boot o GRUB recusa as fontes ("prohibited by secure boot policy") e usa a "unicode"
  if [ "\$lockdown" != y ]; then for f in /boot/grub/themes/alpendre/*.pf2; do loadfont \$f; done; fi
  insmod gfxterm
  insmod jpeg
  insmod png
  set gfxmode=1920x1080,auto
  terminal_output gfxterm
  set theme=/boot/grub/themes/alpendre/theme.txt
fi

# sem keyboard-configuration/...: o casper trocaria os dois teclados do 0400-teclados por um só
menuentry "Experimentar ou instalar o $NOME_BONITO" --class alpendre {
  set gfxpayload=keep
  linux  /casper/vmlinuz boot=casper quiet splash locale=pt_BR.UTF-8 ---
  initrd /casper/initrd
}
menuentry "Alpendre OS (modo de segurança gráfico)" --class alpendre {
  linux  /casper/vmlinuz boot=casper nomodeset locale=pt_BR.UTF-8 ---
  initrd /casper/initrd
}
menuentry "Configurações do firmware (UEFI)" --class efi {
  fwsetup
}
G
# imagem FAT da partição EFI do pendrive
truncate -s 10M "$W/efiboot.img"
mkfs.vfat -n ALPENDRE_EFI "$W/efiboot.img" >/dev/null
mmd -i "$W/efiboot.img" ::/EFI ::/EFI/boot
mcopy -i "$W/efiboot.img" "$IMG/EFI/boot/bootx64.efi" "$IMG/EFI/boot/mmx64.efi" "$IMG/EFI/boot/grubx64.efi" ::/EFI/boot/

# lista para a verificação do pendrive: a cada boot ao vivo o casper-md5check confere os arquivos e a
# tela de inicialização mostra a barra de progresso (Ctrl+C pula; fsck.mode=skip no boot também)
(cd "$IMG" && find . -type f ! -name md5sum.txt -print0 | sort -z | xargs -0 md5sum > md5sum.txt)

etapa "9. ISO"
xorriso -as mkisofs -r -V "${ROTULO:0:32}" -J -joliet-long -l -iso-level 3 \
  -partition_offset 16 \
  -append_partition 2 0xef "$W/efiboot.img" -appended_part_as_gpt \
  -c /boot.catalog \
  -e --interval:appended_partition_2:all:: -no-emul-boot \
  -o "$OUT/$NOME.iso" "$IMG"
(cd "$OUT" && sha256sum "$NOME.iso" > "$NOME.iso.sha256")
ls -lh "$OUT/$NOME.iso"
echo "ISO=$OUT/$NOME.iso"
