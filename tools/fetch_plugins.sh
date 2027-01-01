#!/usr/bin/env bash
# Mengunduh Terrain3D, Voxel Tools, dan Effekseer ke addons/. Butuh GitHub CLI (gh) dan unzip.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)

fetch() { # repo tag
	local dir="$tmp/${1##*/}"
	mkdir -p "$dir/zip" "$dir/out" addons
	gh release download "$2" -R "$1" -p '*.zip' -D "$dir/zip"
	for z in "$dir"/zip/*.zip; do unzip -oq "$z" -d "$dir/out"; done
	local found
	found=$(find "$dir/out" -type d -name addons -print -quit)
	[ -n "$found" ] || { echo "Folder addons tidak ada di rilis $1 $2" >&2; exit 1; }
	cp -r "$found"/. addons/
}

fetch TokisanGames/Terrain3D v1.1.0-stable
fetch Zylann/godot_voxel v1.7x
fetch effekseer/EffekseerForGodot4 1.80.5.1

# Plugin editor Effekseer diperlukan untuk mengimpor berkas .efkefc.
if [ -f addons/effekseer/plugin.cfg ] && ! grep -q '^\[editor_plugins\]' project.godot; then
	printf '\n[editor_plugins]\n\nenabled=PackedStringArray("res://addons/effekseer/plugin.cfg")\n' >> project.godot
fi
echo "Plugin terpasang:"; ls addons
