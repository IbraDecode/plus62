extends RefCounted
## Merapikan jalur warga sekali saat mulai: titik yang jatuh di tiang, pohon, atau tembok digeser ke samping.

const Lantai := preload("res://skrip/main/lantai.gd")
const LANGKAH := 0.6
const GESER: Array[float] = [0.0, 0.25, -0.25, 0.5, -0.5, 0.75, -0.75, 1.0, -1.0, 1.4, -1.4, 1.8, -1.8, 2.4, -2.4, 3.0, -3.0]

static func rapikan(titik: PackedVector3Array, ruang: PhysicsDirectSpaceState3D) -> PackedVector3Array:
	var badan := CapsuleShape3D.new()
	badan.radius = 0.32
	badan.height = 1.5
	var kueri := PhysicsShapeQueryParameters3D.new()
	kueri.shape = badan
	kueri.collision_mask = 1
	var lantai := Lantai.new()
	var hasil := PackedVector3Array()
	var geser_lama := 0.0
	for i in titik.size() - 1:
		var arah := titik[i + 1] - titik[i]
		var banyak := maxi(ceili(arah.length() / LANGKAH), 1)
		var samping := Vector3(arah.z, 0, -arah.x).normalized()
		for n in range(0 if i == 0 else 1, banyak + 1):
			var asal := titik[i] + arah * (float(n) / banyak)
			var terbaik := Vector3.INF
			var nilai := INF
			for g in GESER:
				var p := asal + samping * g
				# Sedikit menyimpang dari jalur, dan tidak zigzag.
				var biaya := absf(g) + absf(g - geser_lama) * 0.6
				if biaya >= nilai:
					continue
				kueri.transform.origin = p + Vector3(0, 0.95, 0)
				if not ruang.intersect_shape(kueri, 1).is_empty():
					continue
				if not hasil.is_empty() and lantai.terhalang(ruang, hasil[-1] + Vector3(0, 0.6, 0), p + Vector3(0, 0.6, 0)):
					continue
				terbaik = p
				nilai = biaya
			if terbaik.is_finite():
				geser_lama = (terbaik - asal).dot(samping)
				_tambah(hasil, terbaik)
	return hasil if hasil.size() > 1 else titik

## Titik segaris digabung supaya jalurnya tetap pendek.
static func _tambah(hasil: PackedVector3Array, p: Vector3) -> void:
	var n := hasil.size()
	if n > 0 and hasil[n - 1].distance_squared_to(p) < 0.01:
		return
	if n > 1 and (hasil[n - 1] - hasil[n - 2]).normalized().dot((p - hasil[n - 1]).normalized()) > 0.9999:
		hasil[n - 1] = p
	else:
		hasil.append(p)
