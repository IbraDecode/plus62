extends RefCounted
## Menyesuaikan animasi dengan hitungan dua tulang. Dipakai sekali saat memuat, bukan tiap bingkai.
## Ruang tokoh: +X kiri, +Y atas, +Z depan.

const FPS := 30.0

static func panjangkan(asal: Animation, rangka: Skeleton3D, kali: float, angkat := 1.0) -> Animation:
	var hasil: Animation = asal.duplicate(true)
	var panggul := rangka.find_bone("pelvis")
	var dasar := rangka.get_bone_global_rest(rangka.get_bone_parent(panggul))
	var jumlah := roundi(asal.length * FPS)
	var awal := str(asal.track_get_path(0)).get_slice(":", 0)
	var kaki: Array[PackedInt32Array] = []
	for sisi: String in ["l", "r"]:
		kaki.append(PackedInt32Array([rangka.find_bone("thigh_" + sisi), rangka.find_bone("calf_" + sisi), rangka.find_bone("foot_" + sisi)]))
	var turun := 0.0
	for i in jumlah + 1:
		var p := dasar * _pose(asal, rangka, awal, panggul, i / FPS)
		for k in kaki:
			var t := _kaki(asal, rangka, awal, p, k, i / FPS)
			if t[2].origin.y < 0.105:
				var jauh := _raih(rangka, k)
				var mata := _geser(t[2].origin, p.origin.z, kali, angkat)
				var datar := Vector2(mata.x - t[0].origin.x, mata.z - t[0].origin.z).length()
				turun = maxf(turun, t[0].origin.y - mata.y - sqrt(maxf(jauh * jauh - datar * datar, 0.0)))
	turun = minf(turun, 0.05)
	var kunci: Array[Array] = [[], [], [], [], [], []]
	var letak: Array[Vector3] = []
	for i in jumlah + 1:
		var waktu := i / FPS
		var lama := dasar * _pose(asal, rangka, awal, panggul, waktu)
		var p := lama
		p.origin.y -= turun
		letak.append((dasar.affine_inverse() * p).origin)
		for s in 2:
			var t := _kaki(asal, rangka, awal, lama, kaki[s], waktu)
			var pinggul := t[0].origin - Vector3(0, turun, 0)
			var baru := _dua_tulang(pinggul, t[1].origin - t[0].origin + Vector3(0, 0, 0.12), _geser(t[2].origin, p.origin.z, kali, angkat), rangka, kaki[s])
			var paha := Basis(Quaternion((t[1].origin - t[0].origin).normalized(), (baru[0] - pinggul).normalized())) * t[0].basis
			var betis := Basis(Quaternion((t[2].origin - t[1].origin).normalized(), (baru[1] - baru[0]).normalized())) * t[1].basis
			kunci[s * 3].append((p.basis.inverse() * paha).get_rotation_quaternion())
			kunci[s * 3 + 1].append((paha.inverse() * betis).get_rotation_quaternion())
			kunci[s * 3 + 2].append((betis.inverse() * t[2].basis).get_rotation_quaternion())
	for s in 2:
		for b in 3:
			var jalur := _jalur_baru(hasil, awal, rangka.get_bone_name(kaki[s][b]), Animation.TYPE_ROTATION_3D)
			for i in jumlah + 1:
				hasil.rotation_track_insert_key(jalur, minf(i / FPS, asal.length), kunci[s * 3 + b][i])
	var jalur_letak := _jalur_baru(hasil, awal, "pelvis", Animation.TYPE_POSITION_3D)
	for i in jumlah + 1:
		hasil.position_track_insert_key(jalur_letak, minf(i / FPS, asal.length), letak[i])
	return hasil

static func _geser(p: Vector3, tengah: float, kali: float, angkat: float) -> Vector3:
	return Vector3(p.x, p.y + maxf(p.y - 0.12, 0.0) * (angkat - 1.0), tengah + (p.z - tengah) * kali)

static func _raih(rangka: Skeleton3D, k: PackedInt32Array) -> float:
	return (rangka.get_bone_rest(k[1]).origin.length() + rangka.get_bone_rest(k[2]).origin.length()) * 0.995

static func _pose(a: Animation, rangka: Skeleton3D, awal: String, tulang: int, waktu: float) -> Transform3D:
	var diam := rangka.get_bone_rest(tulang)
	var jalan := NodePath(awal + ":" + rangka.get_bone_name(tulang))
	var putar := a.find_track(jalan, Animation.TYPE_ROTATION_3D)
	var pindah := a.find_track(jalan, Animation.TYPE_POSITION_3D)
	waktu = minf(waktu, a.length)
	return Transform3D(Basis(a.rotation_track_interpolate(putar, waktu)) if putar >= 0 else diam.basis,
		a.position_track_interpolate(pindah, waktu) if pindah >= 0 else diam.origin)

static func _kaki(a: Animation, rangka: Skeleton3D, awal: String, induk: Transform3D, k: PackedInt32Array, waktu: float) -> Array[Transform3D]:
	var hasil: Array[Transform3D] = []
	for tulang in k:
		induk = induk * _pose(a, rangka, awal, tulang, waktu)
		hasil.append(induk)
	return hasil

## Letak sendi tengah dan ujung; kutub menunjuk arah tekukan.
static func _dua_tulang(a: Vector3, kutub: Vector3, tuju: Vector3, rangka: Skeleton3D, k: PackedInt32Array) -> Array[Vector3]:
	var p1 := rangka.get_bone_rest(k[1]).origin.length()
	var p2 := rangka.get_bone_rest(k[2]).origin.length()
	var arah := (tuju - a).normalized()
	var jauh := minf(a.distance_to(tuju), (p1 + p2) * 0.998)
	var sejajar := (p1 * p1 + jauh * jauh - p2 * p2) / (2.0 * jauh)
	kutub = (kutub - arah * kutub.dot(arah)).normalized()
	return [a + arah * sejajar + kutub * sqrt(maxf(p1 * p1 - sejajar * sejajar, 0.0)), a + arah * jauh]

const MAJU_DUDUK := 0.16
const CONDONG := 0.2
const PERGELANGAN := Vector3(0.275, 1.043, 0.72)
const POROS := Vector3(0, 0.895, -0.446)
const PANGKAL := Vector3(0, 0.25, 1.222)

## Pose duduk yang tangannya benar-benar sampai ke setang: panggul maju, badan condong, lengan dihitung ulang.
## Hasilnya sepanjang satu detik: setang -24 sampai +24 derajat, juga untuk pose kaki di tanah.
static func dudukkan(asal: Animation, rangka: Skeleton3D) -> Animation:
	var hasil: Animation = asal.duplicate(true)
	hasil.length = 1.0
	var awal := str(asal.track_get_path(0)).get_slice(":", 0)
	var tengah := asal.length * 0.5
	var t: Array[Transform3D] = []
	for i in rangka.get_bone_count():
		var induk := rangka.get_bone_parent(i)
		t.append((t[induk] if induk >= 0 else Transform3D.IDENTITY) * _pose(asal, rangka, awal, i, tengah))
	var tulang := func(nama: String) -> int: return rangka.find_bone(nama)
	var pinggang: int = tulang.call("spine_01")
	var leher: int = tulang.call("neck_01")
	var panggul: int = tulang.call("pelvis")
	var maju := Vector3(0, 0, MAJU_DUDUK)
	var jalur_letak := _jalur_baru(hasil, awal, "pelvis", Animation.TYPE_POSITION_3D)
	hasil.position_track_insert_key(jalur_letak, 0.0, (t[rangka.get_bone_parent(panggul)].affine_inverse() * (t[panggul].origin + maju)))
	var jalur := {}
	for n: String in ["spine_01", "neck_01", "thigh_l", "calf_l", "foot_l", "thigh_r", "calf_r", "foot_r", "upperarm_l", "lowerarm_l", "hand_l", "upperarm_r", "lowerarm_r", "hand_r"]:
		jalur[n] = _jalur_baru(hasil, awal, n, Animation.TYPE_ROTATION_3D)
	for i in 7:
		var waktu := i / 6.0
		var sudut := deg_to_rad(-24.0 + 8.0 * i)
		var condong := Basis(Vector3.UP, sudut * 0.4) * Basis(Vector3.RIGHT, CONDONG)
		var akar := t[pinggang].origin
		var atas := Transform3D(condong, akar + maju - condong * akar)
		_kunci(hasil, jalur["spine_01"], waktu, t[panggul].basis, condong * t[pinggang].basis)
		_kunci(hasil, jalur["neck_01"], waktu, condong * t[rangka.get_bone_parent(leher)].basis, Basis(Vector3.UP, sudut * 0.25) * Basis(Vector3.RIGHT, CONDONG * 0.35) * t[leher].basis)
		for sisi: String in ["l", "r"]:
			var x := 1.0 if sisi == "l" else -1.0
			var kaki := PackedInt32Array([tulang.call("thigh_" + sisi), tulang.call("calf_" + sisi), tulang.call("foot_" + sisi)])
			var geser := Transform3D(Basis.IDENTITY, maju)
			_anggota(hasil, jalur, waktu, t, rangka, kaki, geser, t[kaki[2]].origin, t[kaki[2]].basis, Vector3(0.1 * x, 0.6, 1.0))
			var lengan := PackedInt32Array([tulang.call("upperarm_" + sisi), tulang.call("lowerarm_" + sisi), tulang.call("hand_" + sisi)])
			var putar := Basis(POROS.normalized(), sudut)
			var genggam := PANGKAL + putar * (PERGELANGAN * Vector3(x, 1, 1) - PANGKAL)
			_anggota(hasil, jalur, waktu, t, rangka, lengan, atas, genggam, putar * t[lengan[2]].basis, Vector3(0.7 * x, -0.9, -0.2))
	return hasil

static func _anggota(a: Animation, jalur: Dictionary, waktu: float, t: Array[Transform3D], rangka: Skeleton3D, k: PackedInt32Array, induk: Transform3D, tuju: Vector3, ujung: Basis, kutub: Vector3) -> void:
	var pangkal := induk * t[k[0]].origin
	var baru := _dua_tulang(pangkal, kutub, tuju, rangka, k)
	var satu := Basis(Quaternion((induk.basis * (t[k[1]].origin - t[k[0]].origin)).normalized(), (baru[0] - pangkal).normalized())) * induk.basis * t[k[0]].basis
	var dua := Basis(Quaternion((induk.basis * (t[k[2]].origin - t[k[1]].origin)).normalized(), (baru[1] - baru[0]).normalized())) * induk.basis * t[k[1]].basis
	_kunci(a, jalur[rangka.get_bone_name(k[0])], waktu, induk.basis * t[rangka.get_bone_parent(k[0])].basis, satu)
	_kunci(a, jalur[rangka.get_bone_name(k[1])], waktu, satu, dua)
	_kunci(a, jalur[rangka.get_bone_name(k[2])], waktu, dua, ujung)

static func _kunci(a: Animation, jalur: int, waktu: float, induk: Basis, anak: Basis) -> void:
	a.rotation_track_insert_key(jalur, waktu, (induk.inverse() * anak).get_rotation_quaternion())

## Jalur kosong untuk satu tulang; jalur lama dikosongkan di tempat supaya nomor jalur lain tidak bergeser.
static func _jalur_baru(a: Animation, awal: String, tulang: String, jenis: Animation.TrackType) -> int:
	var jalan := NodePath(awal + ":" + tulang)
	var jalur := a.find_track(jalan, jenis)
	if jalur < 0:
		jalur = a.add_track(jenis)
		a.track_set_path(jalur, jalan)
	for i in range(a.track_get_key_count(jalur) - 1, -1, -1):
		a.track_remove_key(jalur, i)
	a.track_set_interpolation_type(jalur, Animation.INTERPOLATION_LINEAR)
	return jalur
