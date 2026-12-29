# Lokasi alat. Ubah lewat alat/lokal.sh (tidak masuk repo) bila letaknya berbeda.
export PLUS62="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ -f "$PLUS62/alat/lokal.sh" ] && . "$PLUS62/alat/lokal.sh"
export B="${BLENDER:-blender}" GODOT="${GODOT:-godot}" PY="${PY:-python3}" OIDN_LIB="${OIDN_LIB:-/usr/lib}"
