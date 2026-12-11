# Doors OS base Ubuntu: ambiente de build (o mesmo no Mac e no GitHub Actions).
FROM ubuntu:26.10
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends \
      debootstrap ubuntu-keyring squashfs-tools xorriso mtools dosfstools \
      ca-certificates wget gnupg zstd xz-utils gnu-coreutils \
      git \
    && rm -rf /var/lib/apt/lists/*
# git: o scripts/icones-extras.sh baixa o Kora e o Colloid em versão fixa (sem ele a dev 9 e a
# primeira montagem da dev 10 saíram sem esses ícones)
# O chroot do rust-coreutils (padrão do Ubuntu 26.10) quebra num sistema ainda sem /proc
# ("Unable to read /proc/self/exe"), justo o caso do debootstrap. Usamos o chroot do GNU,
# que vem como gnuchroot, colocado antes no PATH.
RUN ln -s /usr/sbin/gnuchroot /usr/local/sbin/chroot && command -v chroot | grep -q /usr/local/sbin/chroot
WORKDIR /doors
