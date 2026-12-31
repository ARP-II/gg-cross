# syntax=docker/dockerfile:1
FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential bison flex file gawk libarchive-tools zlib1g-dev perl \
    && rm -rf /var/lib/apt/lists/*

FROM build AS compiler
ARG JOBS=4
COPY binutils /src/binutils
COPY gcc /src/gcc
COPY docker/build-target /build-target
FROM compiler AS m68k
RUN bash /build-target m68k-amigaos
FROM compiler AS ppc
RUN bash /build-target ppc-morphos
FROM compiler AS ix86
RUN bash /build-target i686be-amithlon

FROM build AS helpers
ARG JOBS=4
RUN apt-get update && apt-get install -y --no-install-recommends \
    m4 perl-doc texinfo libncurses-dev gettext && rm -rf /var/lib/apt/lists/*
COPY autoconf /src/autoconf
COPY automake /src/automake
COPY libtool /src/libtool
COPY gettext /src/gettext
COPY texinfo /src/texinfo
COPY fd2inline /src/fd2inline
COPY fd2sfd /src/fd2sfd
COPY sfdc /src/sfdc
COPY robodoc/Source /src/robodoc
COPY flexcat /src/flexcat
COPY docker/build-tools /build-tools
RUN bash /build-tools texinfo autoconf automake libtool
RUN bash /build-tools gettext
RUN bash /build-tools sfdc fd2inline fd2sfd flexcat robodoc

# The common RPMs ship host BFD libraries, development headers and Info.
FROM m68k AS common
COPY --from=helpers /opt/gg/bin/makeinfo /usr/local/bin/
RUN set -e; \
    make -C /build-bin install-bfd install-opcodes install-libiberty; \
    install -m644 /src/binutils/include/libiberty.h /opt/gg/include/; \
    for component in bfd gas binutils ld; do \
        make -C "/build-bin/$component" MAKEINFO=makeinfo info install-info; \
    done; \
    make -C /build-gcc/gcc MAKEINFO=makeinfo install-info install-man; \
    mkdir -p /opt/gg/man/man1; \
    for target in m68k-amigaos ppc-morphos i686be-amithlon; do \
        install -m644 /src/gcc/gcc/gcc.1 "/opt/gg/man/man1/$target-gcc.1"; \
    done

FROM scratch AS os-sdk
ADD --checksum=sha256:96cabd4ad683dced632e147bf86dee0f50dcb1254386216c25c362916a6409bb \
    https://aminet.net/dev/misc/NDK3.2.lha /NDK3.2.lha
ADD --checksum=sha256:2bd91ee2d7a9d7a474dc938a005db4e9c8b8cf6ff384f1b937bcd2042fd13137 \
    https://www.morphos-team.net/files/sdk-20130129.lha /morphos-sdk.lha

FROM debian:bookworm-slim AS toolchain
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash ca-certificates file gawk git lhasa m4 make patch perl texi2html texinfo texlive-base libtinfo6 xz-utils \
    && rm -rf /var/lib/apt/lists/*
ENV PATH="/opt/gg/bin:${PATH}"
ENV NDK_ASM_INCLUDE=/opt/ndk/Include_I \
    MORPHOS_SDK_INCLUDE=/opt/gg/os-include/morphos
COPY --from=m68k /opt/gg /opt/gg
COPY --from=ppc /opt/gg /opt/gg
COPY --from=ix86 /opt/gg /opt/gg
COPY --from=helpers /opt/gg /opt/gg
COPY --from=common /opt/gg/include/ /opt/gg/include/
COPY --from=common /opt/gg/lib/libbfd.* /opt/gg/lib/libopcodes.* /opt/gg/lib/libiberty.a /opt/gg/lib/
COPY --from=common /opt/gg/info/ /opt/gg/info/
COPY --from=common /opt/gg/man/ /opt/gg/man/
COPY --chmod=755 docker/install-sdk /opt/gg/bin/gg-install-sdk
COPY --chmod=755 docker/smoke /opt/gg/bin/gg-smoke
# SDK stubs include target C headers before the client libraries are built.
COPY ixemul/include/ /opt/gg/m68k-amigaos/include/
COPY ixemul/include/ /opt/gg/i686be-amithlon/include/
COPY ixemul/include/ /opt/gg/ppc-morphos/include/

FROM toolchain AS sdk
RUN --mount=from=os-sdk,target=/sdk \
    gg-install-sdk /sdk/NDK3.2.lha /sdk/morphos-sdk.lha && gg-smoke --headers

FROM sdk AS runtime-build
RUN apt-get update && apt-get install -y --no-install-recommends build-essential bison flex \
    && rm -rf /var/lib/apt/lists/*
COPY libnix /src/libnix
COPY libdebug /src/libdebug
COPY ixemul /src/ixemul
COPY docker/build-ixemul docker/build-gcc-runtime docker/build-libnix /usr/local/lib/gg-build/

FROM runtime-build AS runtime-m68k
COPY --from=m68k /src/gcc /src/gcc
COPY --from=m68k /build-gcc /build-gcc
RUN \
    bash /usr/local/lib/gg-build/build-ixemul m68k-amigaos && \
    bash /usr/local/lib/gg-build/build-gcc-runtime m68k-amigaos && \
    bash /usr/local/lib/gg-build/build-libnix m68k-amigaos

FROM runtime-build AS runtime-ppc
COPY --from=ppc /src/gcc /src/gcc
COPY --from=ppc /build-gcc /build-gcc
RUN \
    bash /usr/local/lib/gg-build/build-ixemul ppc-morphos && \
    bash /usr/local/lib/gg-build/build-gcc-runtime ppc-morphos && \
    bash /usr/local/lib/gg-build/build-libnix ppc-morphos

FROM runtime-build AS runtime-ix86
COPY --from=ix86 /src/gcc /src/gcc
COPY --from=ix86 /build-gcc /build-gcc
RUN \
    bash /usr/local/lib/gg-build/build-gcc-runtime i686be-amithlon && \
    bash /usr/local/lib/gg-build/build-libnix i686be-amithlon

FROM sdk AS tested
COPY --from=runtime-m68k /opt/gg/m68k-amigaos /opt/gg/m68k-amigaos
COPY --from=runtime-m68k /opt/gg/lib/gcc-lib/m68k-amigaos /opt/gg/lib/gcc-lib/m68k-amigaos
COPY --from=runtime-m68k /opt/gg/info/ /opt/gg/info/
COPY --from=runtime-m68k /opt/gg/guidedir/ /opt/gg/guidedir/
COPY --from=runtime-m68k /opt/gg/man/ /opt/gg/man/
COPY --from=runtime-ppc /opt/gg/ppc-morphos /opt/gg/ppc-morphos
COPY --from=runtime-ppc /opt/gg/lib/gcc-lib/ppc-morphos /opt/gg/lib/gcc-lib/ppc-morphos
COPY --from=runtime-ix86 /opt/gg/i686be-amithlon /opt/gg/i686be-amithlon
COPY --from=runtime-ix86 /opt/gg/lib/gcc-lib/i686be-amithlon /opt/gg/lib/gcc-lib/i686be-amithlon
# The MorphOS backend's original -noixemul specs name the earlier libnix
# layout. Use the startup objects and libraries built by this checkout.
RUN specs=/opt/gg/lib/gcc-lib/ppc-morphos/2.95.3/specs; \
    ppc-morphos-gcc -dumpspecs > "$specs.new" && \
    sed -e 's|libnix/startup.o%s|libnix/ncrt0.o%s libnix/crti.o%s|' \
        -e 's|noixemul:-lc -lamiga|noixemul:-lnixmain -lnix -lamiga|' \
        -e 's| -lsyscall| %{noixemul:-lstubs}|' \
        -e '/^\*endfile:$/ { n; s|^$|%{noixemul:libnix/crtn.o%s}|; }' \
        "$specs.new" > "$specs" && rm "$specs.new" && gg-smoke --release

# Start before SDK installation. Only copy GG runtime outputs, never the
# SDK layers, target sys-include trees or generated OS stub archives.
FROM toolchain AS release
COPY --from=tested /opt/gg/info/ /opt/gg/info/
COPY --from=tested /opt/gg/guidedir/ /opt/gg/guidedir/
COPY --from=tested /opt/gg/man/ /opt/gg/man/
COPY --from=tested /opt/gg/lib/gcc-lib/ /opt/gg/lib/gcc-lib/
COPY --from=tested /opt/gg/m68k-amigaos/include/libnix.h /opt/gg/m68k-amigaos/include/
COPY --from=tested /opt/gg/ppc-morphos/include/libnix.h /opt/gg/ppc-morphos/include/
COPY --from=tested /opt/gg/i686be-amithlon/include/libnix.h /opt/gg/i686be-amithlon/include/
COPY --from=tested --exclude=libamigastubs.a /opt/gg/m68k-amigaos/lib/ /opt/gg/m68k-amigaos/lib/
COPY --from=tested --exclude=libamigastubs.a /opt/gg/ppc-morphos/lib/ /opt/gg/ppc-morphos/lib/
COPY --from=tested --exclude=libamigastubs.a /opt/gg/i686be-amithlon/lib/ /opt/gg/i686be-amithlon/lib/
RUN gg-smoke --without-sdk
