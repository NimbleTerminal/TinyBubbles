#!/bin/sh
# Download the Xtensa-capable Zig that builds the ESP32-S3 archive.
#
#   scripts/fetch-zig-xtensa.sh [dir]   # default .tools/zig-xtensa
#
# Upstream Zig 0.17 has no esp32s3 CPU. kassane/zig-espressif-bootstrap builds
# Zig 0.17.0 on Espressif's LLVM fork; this pins one release and checks its
# sha256. The fork is maintained outside Zig and Espressif, and it can replace a
# release's files under the same tag, as it did on 2026-12-28.
set -eu

tag=0.17.0-xtensa
here=$(cd "$(dirname "$0")/.." && pwd)
dir=${1:-$here/.tools/zig-xtensa}

case $(uname -s)-$(uname -m) in
Darwin-arm64) host=aarch64-macos sum=9be0720ee8af08972a0a6d84a9b830be1625a15b4ec2bdc21cfb254fc05e62ae ;;
Linux-aarch64 | Linux-arm64) host=aarch64-linux-musl sum=aef1de2ba9bacfc7d25582194d7f2e26ad1845d6fc57379cf8dd85f1e7bbf2c3 ;;
Linux-x86_64) host=x86_64-linux-musl sum=1dc2bbcfcb48b38a88e732f2169fec25707c3f592c1202012ac65c464d8edb80 ;;
*) echo "no $tag build for $(uname -s) $(uname -m); build kassane/zig-espressif-bootstrap and set ZIG_XTENSA" >&2; exit 2 ;;
esac
name=zig-relsafe-$host-baseline

if [ -x "$dir/zig" ] && [ "$("$dir/zig" version)" = "$tag" ]; then
	echo "$dir/zig"
	exit 0
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "fetching $name ($tag)" >&2
curl -fsSL -o "$tmp/zig.tar.xz" "https://github.com/kassane/zig-espressif-bootstrap/releases/download/$tag/$name.tar.xz"
if command -v sha256sum >/dev/null; then
	echo "$sum  $tmp/zig.tar.xz" | sha256sum -c - >&2
else
	echo "$sum  $tmp/zig.tar.xz" | shasum -a 256 -c - >&2
fi
tar -xf "$tmp/zig.tar.xz" -C "$tmp"
rm -rf "$dir"
mkdir -p "$(dirname "$dir")"
mv "$tmp/$name" "$dir"
echo "$dir/zig"
