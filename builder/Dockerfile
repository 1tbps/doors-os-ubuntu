# Alpendre OS base Ubuntu: ambiente de build (o mesmo no Mac e no GitHub Actions).
FROM ubuntu:26.10
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends \
      debootstrap ubuntu-keyring squashfs-tools xorriso mtools dosfstools \
      ca-certificates wget gnupg zstd xz-utils qt6-l10n-tools gnu-coreutils \
      git \
    && rm -rf /var/lib/apt/lists/*
# git: usado pelos scripts de build (os ícones Kora e Colloid agora vêm do alpendre-componentes;
# antes o icones-extras.sh baixava aqui e sem git a dev 9 saiu sem eles)
# O chroot do rust-coreutils (padrão do Ubuntu 26.10) quebra num sistema ainda sem /proc
# ("Unable to read /proc/self/exe"), justo o caso do debootstrap. Usamos o chroot do GNU,
# que vem como gnuchroot, colocado antes no PATH.
RUN ln -s /usr/sbin/gnuchroot /usr/local/sbin/chroot && command -v chroot | grep -q /usr/local/sbin/chroot
WORKDIR /alpendre
