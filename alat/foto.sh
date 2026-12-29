#!/usr/bin/env bash
# foto.sh <kamera,...> [folder] [mutu]: foto dunia di dalam Godot tanpa GPU
cd "$(dirname "$0")/.." && . alat/lingkungan.sh; D=${2:-/tmp/opencode/d}; mkdir -p "$D"
xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path game --rendering-driver opengl3 --resolution 1280x720 --script "$PWD/uji/foto.gd" -- kam="$1" keluar="$D" mutu="${3:-sedang}" lod="${4:-2}" waktu="${5:-sore}" 2>&1 | grep -E 'gambar=|ERROR|SCRIPT|   at:|\[[0-9]\]' | grep -v 'status < 0'
