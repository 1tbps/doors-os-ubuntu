# Doors OS base Ubuntu: ambiente de build (o mesmo no Mac e no GitHub Actions).
FROM ubuntu:26.10
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends \
      debootstrap ubuntu-keyring squashfs-tools xorriso mtools dosfstools \
      ca-certificates wget gnupg zstd xz-utils \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /doors
