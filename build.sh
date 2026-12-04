#!/bin/bash
# Compila BL31 (TF-A) + U-Boot com USB gadget / UMS para Orange Pi Zero 2 (H616).
# Requisitos: gcc-aarch64-linux-gnu, device-tree-compiler, bison, flex, swig,
# libssl-dev, python3-dev, python3-setuptools, u-boot-tools, git, make.
set -e

CROSS=aarch64-linux-gnu-
DEFCONFIG=orangepi_zero2_defconfig   # confira se combina com a sua revisao da placa
WORK="$(cd "$(dirname "$0")" && pwd)"
cd "$WORK"

# O Makefile do TF-A e o kbuild do U-Boot quebram com espacos no caminho.
case "$WORK" in
  *" "*) echo "ERRO: o caminho '$WORK' tem espaco. Mova a pasta para um caminho sem espacos (ex: ~/h616-sd) e rode de novo."; exit 1;;
esac
# Nao compile como root (deixa arquivos de root e atrapalha depois).
if [ "$(id -u)" -eq 0 ]; then
  echo "ERRO: rode sem sudo: ./build.sh (so o start.sh precisa de sudo, se nao tiver a regra udev)."; exit 1
fi

# 1) TF-A (BL31)
[ -d tf-a ] || git clone --recurse-submodules https://github.com/ARM-software/arm-trusted-firmware.git tf-a
git -C tf-a submodule update --init --recursive
make -C tf-a CROSS_COMPILE=$CROSS PLAT=sun50i_h616 DEBUG=0 bl31
export BL31="$WORK/tf-a/build/sun50i_h616/release/bl31.bin"

# 2) U-Boot
[ -d u-boot ] || git clone https://source.denx.de/u-boot/u-boot.git
cd u-boot
make CROSS_COMPILE=$CROSS $DEFCONFIG

# Opcoes de gadget / mass storage. MUSB so pode estar em um modo: host OU gadget.
./scripts/config --file .config \
  -d USB_MUSB_HOST \
  -e USB_MUSB_GADGET \
  -e USB_GADGET \
  -e USB_GADGET_DOWNLOAD \
  -e USB_FUNCTION_MASS_STORAGE \
  -e CMD_USB_MASS_STORAGE \
  -e USE_BOOTCOMMAND \
  --set-str BOOTCOMMAND "mmc dev 0; ums 0 mmc 0" \
  --set-val BOOTDELAY 0 \
  --set-str USB_GADGET_MANUFACTURER "sunxi" \
  --set-val USB_GADGET_VENDOR_NUM 0x1f3a \
  --set-val USB_GADGET_PRODUCT_NUM 0x1010
make CROSS_COMPILE=$CROSS olddefconfig

# Mostra o que realmente ficou ativo (se algo faltar, ajuste no menuconfig)
echo "---- opcoes finais ----"
grep -E "CONFIG_(BOOTCOMMAND|BOOTDELAY|USB_MUSB_HOST|USB_MUSB_GADGET|USB_GADGET|USB_GADGET_DOWNLOAD|USB_FUNCTION_MASS_STORAGE|CMD_USB_MASS_STORAGE)[= ]" .config || true
echo "-----------------------"

make CROSS_COMPILE=$CROSS -j"$(nproc)"

cp u-boot-sunxi-with-spl.bin "$WORK/"
cd "$WORK"

# 3) boot script
mkimage -C none -A arm64 -T script -d boot.cmd boot.scr

echo "Pronto: u-boot-sunxi-with-spl.bin e boot.scr"
