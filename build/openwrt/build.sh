#!/bin/sh
set -eu

# Run in a clean OpenWrt SDK; this script builds the binary from this checkout.
if [ "$#" -ne 3 ]; then
	echo "usage: $0 SDK_DIRECTORY VERSION OUTPUT_DIRECTORY" >&2
	exit 2
fi
sdk=$(cd "$1" && pwd)
version=$2
mkdir -p "$3"
output=$(cd "$3" && pwd)
root=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
case "$version" in
	''|*[!0-9.]*|.*|*.|*..*) echo "version must contain numeric components separated by single dots" >&2; exit 2 ;;
esac

cd "$root"
go run ./build/assetpack internal/gui/assets internal/gui/assets.zip
CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -tags nogui,packedassets,grpcnotrace \
	-trimpath -buildvcs=false -ldflags "-s -w -X main.version=$version" -o "$sdk/magpie-arm64" .

mkdir -p "$sdk/package/magpie" "$sdk/package/luci-app-magpie"
cp -R build/openwrt/packages/magpie/. "$sdk/package/magpie/"
cp -R build/openwrt/packages/luci-app-magpie/. "$sdk/package/luci-app-magpie/"
cd "$sdk"
make defconfig
make package/magpie/clean package/luci-app-magpie/clean MAGPIE_VERSION="$version"
make package/magpie/compile package/luci-app-magpie/compile \
	MAGPIE_VERSION="$version" MAGPIE_BINARY="$sdk/magpie-arm64" V=s
find bin/packages -type f \( -name "magpie-$version-r1.apk" -o -name "luci-app-magpie-$version-r1.apk" -o -name "magpie_${version}-r1_*.ipk" -o -name "luci-app-magpie_${version}-r1_*.ipk" \) -exec cp {} "$output/" \;
test -n "$(find "$output" -maxdepth 1 -name "magpie*$version*" -print -quit)"
test -n "$(find "$output" -maxdepth 1 -name "luci-app-magpie*$version*" -print -quit)"
