.PHONY: all image all-all rootfs

# intentionally exclude linux-chip from the default build targets because it takes like 20 minutes to build
# aint nobody got time for that
PKGS := chip-dt-overlays chip-base chip-pocket-keymap chip-pocket-keymap-x11 chip-pocket-base
SLOW := linux-chip

IMAGE := chip-os-alpine-armv7

all: $(PKGS)
all-all: $(SLOW) $(PKGS)

$(PKGS) $(SLOW): image
	docker run \
		--platform linux/arm/v7 \
		--privileged \
		--dns 1.1.1.1 \
		-v /dev:/dev \
		-v /proc:/proc \
		-v /sys:/sys \
		-v $$PWD:/build \
		-v chip-abuild:/home/abuild/.local/share/abuild \
		-w /build \
		--rm $(IMAGE) ./abuild.sh $@


rootfs: image
	docker run \
		--platform linux/arm/v7 \
		--privileged \
		-v /dev:/dev \
		-v /proc:/proc \
		-v /sys:/sys \
		-v $$PWD:/build \
		-v chip-abuild:/home/abuild/.local/share/abuild \
		-w /build \
		--rm $(IMAGE) ./build-rootfs.sh

image:
	docker build --platform linux/arm/v7 -t $(IMAGE) .
	docker volume create chip-abuild >/dev/null
