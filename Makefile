AHI_DIR ?= $(CURDIR)/../ahi
IMAGE ?= docker.io/divinesoftware/gg-cross
TAG := $(shell date +%F)

ifdef ARCH
PLATFORM := --platform linux/$(ARCH)
GG_IMAGE := gg-cross:$(ARCH)-check
AHI_IMAGE := ahi:$(ARCH)-check
else
GG_IMAGE := gg-cross:local
AHI_IMAGE := ahi:check
endif

.PHONY: build-docker test-docker push-docker

build-docker:
	docker build $(PLATFORM) -t $(GG_IMAGE) .

test-docker: build-docker
	docker run --rm $(PLATFORM) $(GG_IMAGE) gg-smoke --without-sdk
	docker build $(PLATFORM) --build-arg GG_IMAGE=$(GG_IMAGE) \
	    -t $(AHI_IMAGE) -f "$(AHI_DIR)/.devcontainer/Dockerfile" "$(AHI_DIR)"
	docker run --rm $(PLATFORM) --mount "type=bind,source=$(AHI_DIR),target=/ahi,readonly" \
	    -w /ahi $(AHI_IMAGE) bash .devcontainer/check-build.sh

push-docker:
	docker buildx build --platform linux/arm64,linux/amd64 \
	    -t $(IMAGE):$(TAG) -t $(IMAGE):latest --push .
	docker buildx imagetools inspect $(IMAGE):$(TAG)
	docker buildx imagetools inspect $(IMAGE):latest
