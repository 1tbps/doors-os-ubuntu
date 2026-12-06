# Doors OS base Ubuntu: ambiente de build (o mesmo no Mac e no GitHub Actions).
FROM ubuntu:26.10
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends \
      debootstrap ubuntu-keyring squashfs-tools xorriso mtools dosfstools \
      ca-certificates wget gnupg zstd xz-utils \
    && apt-get install -y --allow-remove-essential coreutils-from-gnu \
    && rm -rf /var/lib/apt/lists/*
# O chroot do rust-coreutils (padrão do Ubuntu 26.10) quebra dentro de um sistema ainda sem
# /proc ("Unable to read /proc/self/exe"), justo o caso do debootstrap. Por isso, GNU coreutils aqui.
WORKDIR /doors
