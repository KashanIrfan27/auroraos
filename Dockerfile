FROM debian:trixie

ENV DEBIAN_FRONTEND=noninteractive

# Install Debian live-build stack, UEFI/BIOS bootloaders, Secure Boot shim,
# font/asset generators, and ISO verification tools.
RUN apt-get update && apt-get install -y --no-install-recommends \
    live-build \
    debootstrap \
    squashfs-tools \
    xorriso \
    dosfstools \
    mtools \
    syslinux \
    isolinux \
    syslinux-common \
    grub-common \
    grub2-common \
    grub-efi-amd64-bin \
    grub-efi-amd64-signed \
    shim-signed \
    cpio \
    ca-certificates \
    curl \
    git \
    python3 \
    python3-pil \
    fonts-dejavu-core \
    fonts-inter \
    jq \
    coreutils \
    util-linux \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
