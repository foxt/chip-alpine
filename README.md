# chip-alpine

Port of Alpine Linux to the Next Thing Co. C.H.I.P.

Largly based on work by [Ben Young/computermouth](https://github.com/computermouth), who's [x-chip-os](https://github.com/nextthingco/x-chip-os) provided headless Alpine images, and graphical/pocket Debian images. My work was basically just merging the PocketCHIP files from the Debian packages over to Alpine.


## Installing

This was designed to work with the [x-chip-tools](https://github.com/nextthingco/x-chip-tools) installer to get it on your CHIP. Follow the proceedure there, and then run

```sh
sudo UBOOT=.images/uboot/u-boot-sunxi-with-spl.bin SPL=.images/uboot/sunxi-spl.bin UBOOT_BIN=.images/uboot/u-boot-dtb.bin ./flash-ubi.sh ../path/to/alpine-rootfs.tar.gz
```


## Building

Generate your own abuild keys with `abuild-keygen` & place in `keys/`

```sh
make all # builds all packages except the kernel.

# build a specific package with make (package)
make linux-chip # builds the Linux kernel. Can take a while, so not included in 'make all'.

make rootfs # build the final rootfs
```