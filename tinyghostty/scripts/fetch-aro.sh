#!/bin/sh
# Put aro, a package that Ghostty's build needs, into Zig's package cache.
#
#   scripts/fetch-aro.sh
#
# Ghostty v1.4.0 gets aro through translate-c, which names Codeberg as its only
# source, so a build with an empty cache fails while Codeberg is down. Ghostty
# mirrors the same package. Zig finds it in the cache, checks its hash, and never
# asks Codeberg. Do not use zig fetch here: it nests the archive's top folder
# once more, and the hash check then fails.
#
# When Ghostty moves, compare the name with .aro in translate-c's build.zig.zon.
# A name that no longer matches is harmless: Zig goes back to Codeberg.
set -eu

name=aro-0.0.0-JSD1QtuBNwCASyBtNF3pqTl_W3oAJQGEVyFAtrBSE_Pa.tar.gz
url=https://deps.files.ghostty.org/aro-d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz
dir=${ZIG_GLOBAL_CACHE_DIR:-$HOME/.cache/zig}/p

[ ! -f "$dir/$name" ] || exit 0
mkdir -p "$dir"
curl -fsSL --retry 3 -o "$dir/$name.tmp" "$url"
mv "$dir/$name.tmp" "$dir/$name"
