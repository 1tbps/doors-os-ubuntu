#!/usr/bin/env bash
# Gera a ISO do Doors OS base Ubuntu. Roda DENTRO do container de build
# (scripts/builder.sh no Mac, ou o GitHub Actions). Só UEFI, com Secure Boot.
#
#   /doors/repo   este repositório
#   /doors/build  pasta de trabalho (apagada a cada build)
#   /doors/isos   onde a ISO fica pronta
set -euo pipefail
R=${DOORS_REPO:-/doors/repo}; . "$R/config/doors.env"
W=${DOORS_WORK:-/doors/build}; CH=$W/chroot; IMG=$W/iso; OUT=${DOORS_OUT:-/doors/isos}
NOME="doors-os-${DOORS_VERSION//\~/-}-amd64"
BASE=${DOORS_VERSION%%~*}; DEV=""
case "$DOORS_VERSION" in *~dev*) DEV=" dev ${DOORS_VERSION##*~dev}" ;; esac
NOME_BONITO="Doors OS $BASE $DOORS_CODENAME$DEV"        # ex.: Doors OS 26.10 Arco dev 1
ROTULO="Doors OS $BASE $DOORS_CODENAME"

etapa() { echo; echo "=== $(date +%H:%M:%S) $* ==="; }
no_chroot() { chroot "$CH" /usr/bin/env DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 "$@"; }
lista() { grep -hv '^\s*\(#\|$\)' "$@"; }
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
echo "doors" > "$CH/etc/hostname"

etapa "2. Repositórios extras (Sublime, Chrome, Firefox) e bloqueio do Snap"
cp -r --preserve=mode,timestamps,links "$R/config/includes/etc/apt/." "$CH/etc/apt/"
mkdir -p "$CH/etc/apt/keyrings" "$CH/usr/share/keyrings"
wget -qO "$CH/etc/apt/keyrings/sublimehq-pub.asc" https://download.sublimetext.com/sublimehq-pub.gpg
wget -qO- https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor > "$CH/usr/share/keyrings/google-chrome.gpg"
wget -qO "$CH/usr/share/keyrings/packages.mozilla.org.asc" https://packages.mozilla.org/apt/repo-signing-key.gpg

etapa "3. Pacotes"
no_chroot apt-get update
no_chroot apt-get install -y ca-certificates
no_chroot apt-get update   # de novo: os repositórios HTTPS (Sublime, Chrome, Firefox) só leem com os certificados instalados
no_chroot apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold $(lista "$R"/config/pacotes/base.list "$R"/config/pacotes/kde.list "$R"/config/pacotes/apps.list "$R"/config/pacotes/corporativo.list)
for p in $(lista "$R/config/pacotes/remover.list"); do
  no_chroot dpkg -s "$p" >/dev/null 2>&1 && no_chroot apt-get purge -y "$p" || true
done
no_chroot apt-get autoremove -y --purge
# o Chrome cria o próprio arquivo de repositório; fica só o nosso
rm -f "$CH/etc/apt/sources.list.d/google-chrome.list"
# Doors Digitação: vem instalado; o instalador remove se a pessoa desmarcar nos Opcionais
deb=$("$R/scripts/empacotar-digitacao.sh" "$CH/tmp/doors-debs")
no_chroot dpkg -i "/tmp/doors-debs/$(basename "$deb")"
# Entrar no domínio e Pasta do scanner: também vêm instalados (desligados até serem usados)
# e os outros pacotes do Doors (packages/<nome>/raiz + DEBIAN)
# Temas de ícones de terceiros feitos para o KDE (Kora) e só os cursores do Yaru
# (o tema de ícones Yaru saiu, mas o Fernando quer o cursor). Se falhar, sai sem eles.
if "$R/scripts/icones-extras.sh"; then
  if no_chroot sh -c 'cd /tmp && apt-get download -q yaru-theme-icon' >/dev/null 2>&1; then
    Y=$(mktemp -d); dpkg-deb -x "$CH"/tmp/yaru-theme-icon_*.deb "$Y"
    C=$R/packages/doors-icones-extras/raiz/usr/share/icons/Yaru-cursores
    mkdir -p "$C"; cp -a "$Y/usr/share/icons/Yaru/cursors" "$C/"
    printf '[Icon Theme]\nName=Yaru\nComment=Cursores do Ubuntu (Yaru)\n' > "$C/index.theme"
    rm -rf "$Y" "$CH"/tmp/yaru-theme-icon_*.deb
  else
    echo "AVISO: não baixou o yaru-theme-icon (cursores Yaru ficam de fora)" >&2
  fi
  PACOTES_EXTRAS=doors-icones-extras
else
  echo "AVISO: scripts/icones-extras.sh falhou (ISO sai sem Kora)" >&2
  PACOTES_EXTRAS=
fi
for p in doors-corporativo doors-oh-my-bash doors-kde-tema doors-papeis-de-parede doors-plymouth $PACOTES_EXTRAS; do
  deb=$("$R/scripts/empacotar-raiz.sh" "$p" "$CH/tmp/doors-debs" "$DOORS_VERSION")
  no_chroot dpkg -i "/tmp/doors-debs/$(basename "$deb")"
done
# Cantos arredondados e botões redondos (KWin): compilados aqui contra o KWin desta versão do
# Ubuntu. Se algum não compilar, a ISO sai sem ele (aviso no log) em vez de parar.
"$R/scripts/compilar-kde.sh" "$CH" "$CH/tmp/doors-debs" "$DOORS_VERSION" \
  || echo "AVISO: algo do scripts/compilar-kde.sh não compilou (ver acima)" >&2
# Cópia do Doors Digitação e do Corporativo: quem desmarcar na instalação consegue
# instalar depois pelo "Programas opcionais", mesmo sem internet.
# (sumiu sem querer na dev 8, quando o bloco dos cantos foi reescrito)
mkdir -p "$CH/var/lib/doors/pacotes"
cp "$CH"/tmp/doors-debs/doors-digitacao_*.deb "$CH"/tmp/doors-debs/doors-corporativo_*.deb "$CH/var/lib/doors/pacotes/"
rm -rf "$CH/tmp/doors-debs"

etapa "4. Arquivos do Doors (depois dos pacotes, para valerem os nossos)"
cp -r --preserve=mode,timestamps,links "$R/config/includes/." "$CH/"   # sem copiar o dono: tudo fica do root
sed -i "s/@VERSION@/$BASE $DOORS_CODENAME$DEV/g" "$CH/etc/calamares/branding/doors/branding.desc"

# garantia: nada do sistema pode ficar com outro dono (o sudo se recusa a funcionar)
chown root:root "$CH" "$CH/etc" "$CH/usr" "$CH/usr/bin" "$CH/usr/lib" "$CH/usr/share" "$CH/etc/xdg" "$CH/etc/calamares"

etapa "5. Hooks"
for h in "$R"/config/hooks/*.chroot; do
  echo "-- $(basename "$h")"; cp "$h" "$CH/tmp/hook"; no_chroot sh -e /tmp/hook; rm -f "$CH/tmp/hook"
done

etapa "6. Identificação do sistema"
# ID continua ubuntu para o Discover e o ubuntu-drivers reconhecerem o sistema.
# TODO: pacote doors-release (o base-files do Ubuntu devolve o os-release original quando atualiza).
rm -f "$CH/etc/os-release"
cat > "$CH/etc/os-release" <<O
PRETTY_NAME="$NOME_BONITO"
NAME="Doors OS"
VERSION_ID="$UBUNTU_VERSION"
VERSION="${DOORS_VERSION} (${DOORS_CODENAME})"
VERSION_CODENAME=$UBUNTU_SUITE
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://github.com/1tbps/doors-os-ubuntu"
SUPPORT_URL="https://github.com/1tbps/doors-os-ubuntu/issues"
BUG_REPORT_URL="https://github.com/1tbps/doors-os-ubuntu/issues"
UBUNTU_CODENAME=$UBUNTU_SUITE
LOGO=doors-logo
O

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
echo "$ROTULO \"${DOORS_CODENAME}\" - amd64 ($(date +%Y%m%d))" > "$IMG/.disk/info"
cp -r "$CH/usr/share/grub/unicode.pf2" "$IMG/boot/grub/" 2>/dev/null || true
cat > "$IMG/boot/grub/grub.cfg" <<G
set timeout=5
set default=0
loadfont unicode
set menu_color_normal=white/black
set menu_color_highlight=black/light-gray

menuentry "Experimentar ou instalar o $NOME_BONITO" {
  set gfxpayload=keep
  linux  /casper/vmlinuz boot=casper quiet splash locale=pt_BR.UTF-8 keyboard-configuration/layoutcode=br ---
  initrd /casper/initrd
}
menuentry "Doors OS (modo de segurança gráfico)" {
  linux  /casper/vmlinuz boot=casper nomodeset locale=pt_BR.UTF-8 keyboard-configuration/layoutcode=br ---
  initrd /casper/initrd
}
menuentry "Configurações do firmware (UEFI)" {
  fwsetup
}
G
# imagem FAT da partição EFI do pendrive
truncate -s 10M "$W/efiboot.img"
mkfs.vfat -n DOORS_EFI "$W/efiboot.img" >/dev/null
mmd -i "$W/efiboot.img" ::/EFI ::/EFI/boot
mcopy -i "$W/efiboot.img" "$IMG/EFI/boot/bootx64.efi" "$IMG/EFI/boot/mmx64.efi" "$IMG/EFI/boot/grubx64.efi" ::/EFI/boot/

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
