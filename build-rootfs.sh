#!/bin/sh -ex
ALPINE_BRANCH=v3.25
MIRROR=https://dl-cdn.alpinelinux.org/alpine
ROOTFS=/build/rootfs
OUT=/build/alpine-rootfs.tar.gz

rm -rf "$ROOTFS" "$OUT"
mkdir -p "$ROOTFS"



install -Dm644 -t "$ROOTFS"/etc/apk/keys /etc/apk/keys/*
install -Dm644 -t "$ROOTFS"/etc/apk/keys /build/keys/*.pub 
mkdir -p "$ROOTFS"/usr/
cp -r /home/abuild/.local/share/abuild/alpine-pkgs "$ROOTFS"/usr/apks

cat > $ROOTFS"/etc/apk/repositories" <<EOF
$MIRROR/$ALPINE_BRANCH/main
$MIRROR/$ALPINE_BRANCH/community
/usr/apks/
EOF


apk add --root "$ROOTFS" \
    --repository /home/abuild/.local/share/abuild/alpine-pkgs \
    --update-cache --initdb \
    linux-chip chip-pocket-base \
    wpa_supplicant \
    openssh-server \
    sudo nano \
    mtd-utils


KVER=$(basename "$(echo "$ROOTFS"/lib/modules/*)")
[ -n "$KVER" ] && [ -d "$ROOTFS/lib/modules/$KVER" ] || { echo "couldn't determine installed kernel version" >&2; exit 1; }

# --- users / hostname ----------------------------------------------------
echo chip > "$ROOTFS"/etc/hostname


# --- serial console --------------------------------------------------------
# OpenRC doesn't auto-spawn a getty from the kernel `console=` cmdline the way
# systemd does, so ttyS0 needs wiring up explicitly even though the kernel
# also has a composite-out fbcon (tty1 already has a getty by default).
sed -i '/^#ttyS0::respawn/c\ttyS0::respawn:/sbin/getty -L 115200 ttyS0 vt100' "$ROOTFS"/etc/inittab

# setup keymap
echo "keymap=pocketchip" > "$ROOTFS"/etc/conf.d/loadkeys

# --- services --------------------------------------------------------------
for svc in devfs dmesg mdev hwdrivers; do chroot "$ROOTFS" rc-update add "$svc" sysinit; done
for svc in modules sysctl hostname bootmisc syslog swclock seedrng loadkeys; do chroot "$ROOTFS" rc-update add "$svc" boot; done
for svc in sshd ntpd local; do chroot "$ROOTFS" rc-update add "$svc" default; done
for svc in mount-ro killprocs savecache; do chroot "$ROOTFS" rc-update add "$svc" shutdown; done

# generate uboot boot script
sed "s/@@KERNEL_VERSION@@/$KVER/g" bootscr.tpl > "$ROOTFS"/boot/boot.scr.src
mkimage -A arm -T script -C none -n "CHIP boot script" -d "$ROOTFS"/boot/boot.scr.src "$ROOTFS"/boot/boot.scr

# clean up apk cache
rm -rf "$ROOTFS"/var/cache/apk/*

tar -C "$ROOTFS" -czf "$OUT" .

ls -la "$OUT"
