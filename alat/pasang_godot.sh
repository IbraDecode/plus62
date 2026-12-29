#!/bin/bash
# Pasang Godot dan templat ekspor yang dipakai, dengan pemeriksaan sidik jari. Dipakai di GitHub Actions.
set -euo pipefail
V=4.8-stable; D="${1:-$HOME/godot}"; T="$HOME/.local/share/godot/export_templates/${V/-/.}"; U=https://github.com/godotengine/godot/releases/download/$V
[ -x "$D/godot" ] && [ -f "$T/version.txt" ] && exit 0
mkdir -p "$D" "$T"; cd "$D"
curl -fsSL --retry 3 -o g.zip "$U/Godot_v${V}_linux.x86_64.zip"; echo "df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893  g.zip" | sha256sum -c
curl -fsSL --retry 3 -o t.zip "$U/Godot_v${V}_export_templates.tpz"; echo "b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78  t.zip" | sha256sum -c
unzip -qo g.zip; mv "Godot_v${V}_linux.x86_64" godot
unzip -qoj t.zip 'templates/android_*.apk' 'templates/web_nothreads_*' templates/icudt_godot.dat 'templates/linux_*.x86_64' 'templates/windows_*_x86_64*' templates/macos.zip templates/version.txt -d "$T"
rm g.zip t.zip
