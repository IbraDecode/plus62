#!/bin/bash
# bangun.sh Android|Windows|Linux|macOS|Web ... : ekspor ke rilis/
set -euo pipefail
. "$(dirname "$0")/lingkungan.sh"; cd "$PLUS62/game"; mkdir -p ../rilis
ES="${XDG_CONFIG_HOME:-$HOME/.config}/godot/editor_settings-4.8.tres"
if [ ! -f "$ES" ]; then mkdir -p "$(dirname "$ES")"; printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "${JAVA_HOME:-}" "${ANDROID_HOME:-}" > "$ES"; fi
"$GODOT" --headless --import
for p in "$@"; do
  case $p in Android) f=plus62.apk;; Windows) f=plus62.exe;; Linux) f=plus62.x86_64;; macOS) f=plus62-macos.zip;; Web) f=web/index.html; rm -rf ../rilis/web; mkdir -p ../rilis/web;; *) echo "tidak dikenal: $p"; exit 1;; esac
  rm -f "../rilis/$f"; "$GODOT" --headless --export-release "$p" "../rilis/$f" 2>&1 | tee ../rilis/log-$p.txt | grep -iE 'error|savepack: end' || true
  [ -s "../rilis/$f" ] || { echo "GAGAL $p"; tail -20 ../rilis/log-$p.txt; exit 1; }
done
ls -la ../rilis
