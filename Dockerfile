FROM debian:bookworm

ARG croc_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG CROC_RELEASE

RUN mkdir -p /output/DEBIAN

# Upstream's .deb, extracted (and checksum-verified) by build_debian.sh: the
# static binary, its man page and its bash, zsh and fish completions. The zsh
# one moves from upstream's /usr/share/zsh/site-functions, which isn't on
# Debian's or Ubuntu's zsh fpath, to vendor-completions, which is.
COPY ${CROC_RELEASE}/usr/bin/croc /output/usr/bin/croc
COPY ${CROC_RELEASE}/usr/share/man/man1/croc.1.gz /output/usr/share/man/man1/croc.1.gz
COPY ${CROC_RELEASE}/usr/share/bash-completion/completions/croc /output/usr/share/bash-completion/completions/croc
COPY ${CROC_RELEASE}/usr/share/zsh/site-functions/_croc /output/usr/share/zsh/vendor-completions/_croc
COPY ${CROC_RELEASE}/usr/share/fish/vendor_completions.d/croc.fish /output/usr/share/fish/vendor_completions.d/croc.fish
# Licences of the Go modules compiled into the binary and of the code-phrase
# wordlists, as upstream's .deb ships them
COPY ${CROC_RELEASE}/usr/share/doc/croc/THIRD_PARTY_NOTICES.md /output/usr/share/doc/croc/THIRD_PARTY_NOTICES.md
COPY ${CROC_RELEASE}/usr/share/doc/croc/THIRD_PARTY_LICENSES.txt /output/usr/share/doc/croc/THIRD_PARTY_LICENSES.txt
COPY ${CROC_RELEASE}/usr/share/doc/croc/wordlists-LICENSE.txt /output/usr/share/doc/croc/wordlists-LICENSE.txt

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/croc/
COPY output/changelog.Debian /output/usr/share/doc/croc/
COPY output/README.md /output/usr/share/doc/croc/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/croc/changelog.Debian
RUN sed -i "s/croc_VERSION/$croc_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Normalise modes: COPY keeps the build host's (a 002 umask makes files group-writable)
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/croc /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /croc_${FULL_VERSION}.deb
