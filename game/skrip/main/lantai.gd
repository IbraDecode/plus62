extends RefCounted
## Mencari tinggi pijakan dengan satu sinar ke bawah. Kueri dipakai ulang supaya tidak membuat objek tiap bingkai.

const LAPIS := 3        ## dinding/benda + lantai
const NAIK := 0.34      ## tinggi undakan yang bisa dinaiki tanpa lompat
const TIADA := -1000.0

var _sinar := PhysicsRayQueryParameters3D.new()

func _init() -> void:
	_sinar.collision_mask = LAPIS

func tinggi(ruang: PhysicsDirectSpaceState3D, p: Vector3, dalam := 1.2) -> float:
	_sinar.from = p + Vector3(0, NAIK, 0)
	_sinar.to = p - Vector3(0, dalam, 0)
	var kena := ruang.intersect_ray(_sinar)
	return (kena.position as Vector3).y if not kena.is_empty() else TIADA

## Benar bila garis lurus antara dua titik terhalang dinding.
func terhalang(ruang: PhysicsDirectSpaceState3D, dari: Vector3, ke: Vector3) -> bool:
	_sinar.collision_mask = 1
	_sinar.from = dari
	_sinar.to = ke
	var kena := ruang.intersect_ray(_sinar)
	_sinar.collision_mask = LAPIS
	return not kena.is_empty()
