croc_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

set -o pipefail

SUPPORTED="amd64, arm64, armel, armhf, i386, riscv64"

if [ -z "$croc_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <croc_version> <build_version> [architecture]"
    echo "Example: $0 11.7.5 1 arm64"
    echo "Example: $0 11.7.5 1 all    # Build for all architectures"
    echo "Supported architectures: $SUPPORTED, all"
    exit 1
fi

UPSTREAM_URL="https://github.com/schollz/croc/releases/download/v${croc_VERSION}"
CHECKSUMS="croc_v${croc_VERSION}_checksums.txt"

# Upstream publishes its own .deb per architecture, named
# croc_<ver>-<rev>_<arch>.deb with Debian's arch spellings. The revision is
# upstream's (1 so far), so take the exact file name from the release's
# checksums file rather than assuming it.
get_croc_release() {
    local arch=$1
    case "$arch" in
        "amd64"|"arm64"|"armel"|"armhf"|"i386"|"riscv64")
            grep -oE "croc_${croc_VERSION//./\\.}-[0-9]+_${arch}\.deb$" "$CHECKSUMS" | head -n 1
            ;;
        *)
            echo ""
            ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local croc_deb croc_release

    case "$build_arch" in
        "amd64"|"arm64"|"armel"|"armhf"|"i386"|"riscv64") ;;
        *)
            echo "❌ Unsupported architecture: $build_arch"
            echo "Supported architectures: $SUPPORTED"
            return 1
            ;;
    esac

    croc_deb=$(get_croc_release "$build_arch")
    if [ -z "$croc_deb" ]; then
        echo "❌ No croc .deb for $build_arch listed in $CHECKSUMS"
        return 1
    fi
    croc_release="${croc_deb%.deb}"

    echo "Building for architecture: $build_arch using $croc_deb"

    # Clean up any previous builds for this architecture
    rm -rf "$croc_release" || true
    rm -f "$croc_deb" || true

    # Download upstream's .deb for this architecture and check it against
    # upstream's published SHA-256
    if ! wget -q "${UPSTREAM_URL}/${croc_deb}"; then
        echo "❌ Failed to download $croc_deb"
        return 1
    fi
    if ! grep -E "^[0-9a-f]{64}  ${croc_deb//./\\.}$" "$CHECKSUMS" | sha256sum -c -; then
        echo "❌ Checksum mismatch for $croc_deb"
        return 1
    fi

    # Unpack only the payload; the control data is replaced by ours
    if ! dpkg-deb -x "$croc_deb" "$croc_release"; then
        echo "❌ Failed to extract $croc_deb"
        return 1
    fi

    rm -f "$croc_deb"

    for f in usr/bin/croc \
             usr/share/bash-completion/completions/croc \
             usr/share/zsh/site-functions/_croc \
             usr/share/fish/vendor_completions.d/croc.fish \
             usr/share/man/man1/croc.1.gz \
             usr/share/doc/croc/THIRD_PARTY_NOTICES.md \
             usr/share/doc/croc/THIRD_PARTY_LICENSES.txt \
             usr/share/doc/croc/wordlists-LICENSE.txt; do
        if [ ! -f "$croc_release/$f" ]; then
            echo "❌ Unexpected package layout: $croc_release/$f not found"
            return 1
        fi
    done

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$croc_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "croc-$build_arch" \
        --build-arg croc_VERSION="$croc_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg CROC_RELEASE="$croc_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "croc-$build_arch")"
    if ! docker cp "$id:/croc_$FULL_VERSION.deb" - > "./croc_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./croc_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$croc_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Upstream's checksums file names every asset of the release and its SHA-256
rm -f "$CHECKSUMS"
if ! wget -q "${UPSTREAM_URL}/${CHECKSUMS}"; then
    echo "❌ Failed to download $CHECKSUMS"
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building croc $croc_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes a .deb for
    ARCHITECTURES=("amd64" "arm64" "armel" "armhf" "i386" "riscv64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            rm -f "$CHECKSUMS"
            exit 1
        fi

        echo ""
    done

    rm -f "$CHECKSUMS"
    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la croc_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        rm -f "$CHECKSUMS"
        exit 1
    fi
    rm -f "$CHECKSUMS"
fi
