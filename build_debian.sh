#!/bin/bash
# Builds the CopyQ binary packages for one architecture from an upstream tag.
#
# Upstream (hluk/CopyQ) publishes no Linux binaries apart from an AppImage, so
# it is compiled here, natively: amd64 on an amd64 host, arm64 on an arm64
# host (GitHub's ubuntu-24.04-arm runner). The build is debian/rules itself
# (dpkg-buildpackage in debian:trixie), so these .debs are exactly what the
# source package builds, with Debian's split:
#   copyq          the application (amd64, arm64)
#   copyq-plugins  item plugins (amd64, arm64)
#   copyq-doc      HTML manual (all; built on amd64 only)

copyq_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}

UPSTREAM_REPO="hluk/CopyQ"

if [ -z "$copyq_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <copyq_version> <build_version> [architecture]"
    echo "Example: $0 17.0.0 1 amd64"
    echo "Supported architectures: amd64, arm64 (the host's own: the build is native)"
    exit 1
fi

case "$ARCH" in
    amd64) BUILD_OPTS="-b" ;;   # arch packages + copyq-doc
    arm64) BUILD_OPTS="-B" ;;   # arch packages only
    *)
        echo "❌ Unsupported architecture: $ARCH"
        echo "Supported architectures: amd64, arm64"
        exit 1
        ;;
esac

HOST_ARCH=$(dpkg --print-architecture 2>/dev/null || true)
if [ -z "$HOST_ARCH" ]; then
    case "$(uname -m)" in
        x86_64) HOST_ARCH=amd64 ;;
        aarch64) HOST_ARCH=arm64 ;;
        *) HOST_ARCH=$(uname -m) ;;
    esac
fi
if [ "$ARCH" != "$HOST_ARCH" ]; then
    echo "❌ $ARCH is compiled natively and this host is $HOST_ARCH"
    exit 1
fi

SRC_DIR="copyq-src"
rm -rf "$SRC_DIR"
mkdir -p "$SRC_DIR"
if ! wget -q "https://github.com/${UPSTREAM_REPO}/archive/refs/tags/v${copyq_VERSION}.tar.gz" -O "$SRC_DIR.tar.gz"; then
    echo "❌ Failed to download upstream source for v${copyq_VERSION}"
    exit 1
fi
tar -xzf "$SRC_DIR.tar.gz" -C "$SRC_DIR" --strip-components=1
rm -f "$SRC_DIR.tar.gz"
for f in CMakeLists.txt LICENSE src/version.cmake docs/conf.py shared/copyq.1 shared/com.github.hluk.copyq.desktop.in; do
    if [ ! -e "$SRC_DIR/$f" ]; then
        echo "❌ Unexpected source layout: $SRC_DIR/$f not found"
        exit 1
    fi
done
CMAKE_VERSION=$(sed -n 's/^set(copyq_version "\(.*\)")$/\1/p' "$SRC_DIR/src/version.cmake" | head -1)
if [ "$CMAKE_VERSION" != "$copyq_VERSION" ]; then
    echo "❌ src/version.cmake at v${copyq_VERSION} says version '${CMAKE_VERSION}'"
    exit 1
fi

# One set of packages for every suite, versioned <ver>-<build>~gaofn: the ~
# keeps it below a distro's own build of the same version.
FULL_VERSION="$copyq_VERSION-${BUILD_VERSION}~gaofn"
echo "🚀 Building copyq $FULL_VERSION for $ARCH"

if ! docker build . -t "copyq-$ARCH" \
    --build-arg COPYQ_SRC="$SRC_DIR" \
    --build-arg FULL_VERSION="$FULL_VERSION" \
    --build-arg copyq_VERSION="$copyq_VERSION" \
    --build-arg BUILD_OPTS="$BUILD_OPTS"; then
    echo "❌ Failed to build Docker image for $ARCH"
    exit 1
fi

id="$(docker create "copyq-$ARCH")"
if ! docker cp "$id:/out/." .; then
    echo "❌ Failed to extract .deb packages for $ARCH"
    docker rm "$id" >/dev/null || true
    exit 1
fi
docker rm "$id" >/dev/null || true

expected="copyq_${FULL_VERSION}_${ARCH}.deb copyq-plugins_${FULL_VERSION}_${ARCH}.deb"
[ "$ARCH" = amd64 ] && expected="$expected copyq-doc_${FULL_VERSION}_all.deb"
for deb in $expected; do
    if [ ! -f "$deb" ]; then
        echo "❌ $deb was not built"
        exit 1
    fi
done

rm -rf "$SRC_DIR"
echo "✅ Successfully built: $expected"
