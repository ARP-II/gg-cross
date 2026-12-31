# GG Cross

**This is an early-2000s toolchain.** Use it to rebuild legacy software, not as a starting point for modern Amiga development.

This Docker image rebuilds the Geek Gadgets cross-tools distributed on
[Lysator](https://www.lysator.liu.se/~lcs/files/gg-cross/) and [ARP2 on
SourceForge](https://sourceforge.net/projects/arp2/files/) from source for Linux amd64 and arm64. It targets AmigaOS
(68k), MorphOS (PowerPC) and Amithlon (big-endian x86).

## Quick start

Download both the [AmigaOS NDK 3.2](https://aminet.net/dev/misc/NDK3.2.lha) and [MorphOS SDK
20130129](https://www.morphos-team.net/files/sdk-20130129.lha). Neither ships in the image. From the GG Cross checkout
with both archives in the current directory:

```sh
docker build -t gg-cross:local .
docker run -it -v "$PWD:/work" -w /work gg-cross:local bash
```

Inside the container, install the SDKs once, check all three targets and build a test program:

```sh
gg-install-sdk NDK3.2.lha sdk-20130129.lha
gg-smoke --release
echo 'int main(void) { return 0; }' > hello.c
m68k-amigaos-gcc -noixemul hello.c -o hello
```

Tools in `/opt/gg/bin` are on `PATH`. The other compilers are `ppc-morphos-gcc` and `i686be-amithlon-gcc`. Use
`-noixemul` for libnix.

## Third-party SDKs

Under `/opt/gg`, put headers in `os-include/3rd/` (preserve subdirectories such as `clib/`), and SFD files in
`os-lib/sfd/3rd/` or FD files in `os-lib/fd/3rd/`. For one target only, replace `3rd` throughout with `3rd-amigaos`,
`3rd-morphos` or `3rd-amithlon`.

```sh
gg-fix-includes --sfd      # Create missing SFDs from FDs and clib prototypes
gg-fix-includes --include  # Regenerate each target's sys-include tree
gg-fix-includes --lib      # Rebuild libamigastubs.a
```

## Included tools and libraries

| Purpose            | Versions                                                 |
|--------------------|----------------------------------------------------------|
| Cross-compilation  | GCC 2.95.3, Binutils 2.9.1                               |
| Target libraries   | libnix 2.0, libdebug 1.0, ixemul 49.17                   |
| Library interfaces | fd2inline 1.38, fd2sfd 1.0, SFDC 1.4                     |
| Build              | GNU Make 4.3, Autoconf 2.59, Automake 1.5, Libtool 1.4.2 |
| Localization       | Gettext 0.10.39, FlexCat 2.6.6                           |
| Documentation      | Texinfo 4.6, RoboDoc 3.0j-lcs                            |

## Limitations

- GCC 2.95.3 predates modern C and C++. Amithlon supports C only and requires libnix.
- ixemul client libraries and startup objects are for 68k and MorphOS only. No `ixemul.library` is supplied.
- Some MorphOS libraries lack generated stubs, including those using `r12base`.
- [Build and link checks](README.MAINTAINERS.md) do not test execution on Amiga hardware.
