# Maintaining GG Cross

The [Dockerfile](Dockerfile) builds the [toolchain](README.md#included-tools-and-libraries) from this checkout, not the
old RPMs. Keep the NDK 3.2 and MorphOS SDK 20130129 URLs and checksums in sync with AHI's devcontainer.

## Keep the release SDK-free

- Install the ixemul C headers **before** generating SDK stubs. Some stubs need `stdio.h` or `stdint.h`.
- Run the [link checks](docker/smoke) in `tested`, with both SDKs installed.
- Start `release` from `toolchain`, **not** `tested`. Deleting SDK files later leaves them in earlier layers.
  Exclude the generated `libamigastubs.a`, but keep libnix's own `libstubs.a`.

## Build and verify

Run from this checkout with a Docker builder that can access local images.
For testing, check out AHI in `../ahi` or pass `AHI_DIR=/path/to/ahi`.

```sh
make build-docker              # Build gg-cross:local for Docker's default platform
make test-docker ARCH=arm64
make test-docker ARCH=amd64
```

[make test-docker](Makefile) builds and checks the SDK-free image, then builds AHI's devcontainer. AHI
[installs both SDKs](docker/install-sdk), reruns the link checks and builds binaries and manuals for all three targets.
Specifying `ARCH` keeps test images separate from `gg-cross:local`.

## Publish

After both architectures pass, publish the SDK-free image to `docker.io/divinesoftware/gg-cross`:

```sh
make push-docker
```

The target pushes today's date (`YYYY-MM-DD`, override with `TAG=...`) and `latest`, then inspects both tags.
Check that their index digests match and both list `linux/arm64` and `linux/amd64`.
