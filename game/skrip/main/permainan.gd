class_name Permainan
extends Node3D
## Menyatukan pemain, motor, kamera, dan warga. Bagian lain hanya memakai anggota yang tercantum di kontrak.

const Pemain := preload("res://skrip/main/pemain.gd")
const Motor := preload("res://skrip/main/motor.gd")
const Kamera := preload("res://skrip/main/kamera.gd")
const Warga := preload("res://skrip/main/warga.gd")
const Parkiran := preload("res://skrip/main/parkiran.gd")
const Obrolan := preload("res://skrip/main/obrolan.gd")
const Lantai := preload("res://skrip/main/lantai.gd")

signal mode_berubah(mode: String)
signal ajakan_berubah(teks: String)
signal ucapan(nama: String, teks: String)
signal langkah(lari: bool)
signal benturan(kuat: float)

enum Tahap { JALAN, HAMPIRI, NAIK, MOTOR, TURUN }

const VERSI := 1
const JANGKAU := 1.8
const LAMA_NAIK := 0.55
const LAJU_TURUN := 0.83        ## m/s, 3 km/jam
const MATI := 0.3               ## tuas maju/mundur di bawah ini tidak dianggap gas atau rem

var kamera: Camera3D
var mode := "jalan"

var _dunia: Node3D
var _kendali: Kendali
var _pemain: Pemain
var _motor: Motor
var _kam: Kamera
var _warga: Array[Warga] = []
var _lantai := Lantai.new()
var _ruang_kosong := PhysicsShapeQueryParameters3D.new()
var _duduk := Transform3D(Basis.from_euler(Motor.DUDUK), Vector3.ZERO)

var _tahap := Tahap.JALAN
var _waktu := 0.0
var _asal := Transform3D.IDENTITY
var _sisi := 1.0
var _ajakan := ""
var _hitung := 0
var _calon: Warga
var _motor_dekat := false
var _motor_tenang := true
var _minta_aksi := false
var _jalur_rapi := false
var _bingkai_mulai := 0

var _lawan: Warga
var _kalimat: Array = []
var _ke := 0
var _sisa_ucap := 0.0

func siapkan(dunia: Node3D, kendali: Kendali) -> void:
	_dunia = dunia
	_bingkai_mulai = Engine.get_physics_frames()
	_kendali = kendali
	_pemain = Pemain.new()
	add_child(_pemain)
	_pemain.siapkan()
	_pemain.melangkah.connect(langkah.emit)
	_motor = Motor.new()
	add_child(_motor)
	_motor.siapkan()
	_motor.membentur.connect(benturan.emit)
	_kam = Kamera.new()
	kamera = _kam
	add_child(_kam)
	_ruang_kosong.shape = _pemain.bentuk()
	_ruang_kosong.collision_mask = 5
	dunia.pasang_bahan(_pemain.tokoh, "orang", "pemain")
	dunia.daftarkan_bayangan(_pemain.tokoh, "orang")
	dunia.pasang_bahan(_motor.miring.get_child(0), "motor")
	dunia.daftarkan_bayangan(_motor, "motor")
	_isi_dunia(dunia.data)
	_kam.langsung(_pemain.global_position, _pemain.arah + PI, false)
	_kam.make_current()
	kendali.aksi.connect(func() -> void: _minta_aksi = true)

func _isi_dunia(data: Dictionary) -> void:
	for b: Dictionary in data.get("benda", []):
		var p := Vector3(b.x, b.get("z", 0.0), -float(b.y))
		var h := deg_to_rad(b.get("h", 0.0))
		match b.jenis:
			"mulai":
				_pemain.letakkan(p, h)
			"motor_pemain":
				_motor.letakkan(p, h)
			"motor":
				var parkir := Parkiran.buat(p, h)
				add_child(parkir)
				_dunia.pasang_bahan(parkir, "motor", str(int(b.get("warna", 0))))
				_dunia.daftarkan_bayangan(parkir, "motor")
			"orang":
				var w := _tambah_warga(b.get("siapa", "warga1"), "jongkok" if b.get("siapa") == "kadek" else "diam")
				w.letakkan(p, h)
				if b.get("siapa") == "rahmat":
					w.jangkau = 3.0
	for j: Dictionary in data.get("jalur", []):
		var titik := PackedVector3Array()
		for t: Array in j.titik:
			titik.append(Vector3(t[0], 0, -float(t[1])))
		if titik.size() > 1:
			_tambah_warga(j.siapa, "diam").jalur(titik, 0.95 + 0.07 * (_warga.size() % 4))

func _tambah_warga(siapa: String, sikap: String) -> Warga:
	var model := siapa
	if not ResourceLoader.exists("res://model/orang_%s.glb" % siapa):
		model = "warga2" if siapa.hash() % 2 == 0 else "warga1"
		if siapa == "warga3":
			model = "warga2"
	var w := Warga.new()
	add_child(w)
	w.siapkan(siapa, model, sikap, 1.0 if sikap == "jongkok" else 1.6)
	_dunia.pasang_bahan(w.tokoh, "orang", model)
	_dunia.daftarkan_bayangan(w.tokoh, "orang")
	_warga.append(w)
	return w

func posisi_pemain() -> Vector3:
	return _motor.global_position if mode == "motor" else _pemain.global_position

## Putaran y arah hadap: 0 = +Z, sama untuk berjalan dan bermotor.
func arah_pemain() -> float:
	return wrapf(_motor.arah + PI / 2, -PI, PI) if mode == "motor" else _pemain.arah

func laju_kmj() -> float:
	return (absf(_motor.laju) if mode == "motor" else _pemain.laju) * 3.6

func _physics_process(delta: float) -> void:
	if _kendali == null:
		return
	if not _jalur_rapi:
		# Penghalang dunia baru bisa ditanyai setelah langkah fisika pertama.
		_jalur_rapi = Engine.get_physics_frames() > _bingkai_mulai + 1
		if _jalur_rapi:
			for w in _warga:
				w.rapikan(get_world_3d().direct_space_state)
	var aksi := _minta_aksi and _kendali.aktif
	_minta_aksi = false
	var arah := _kendali.arah.limit_length(1.0) if _kendali.aktif else Vector2.ZERO
	match _tahap:
		Tahap.JALAN:
			_pemain.jalan(_ke_dunia(arah), _kendali.lari, delta)
			if aksi:
				_aksi_jalan()
		Tahap.HAMPIRI:
			_hampiri(delta)
		Tahap.NAIK:
			_pindah_badan(_duduk, delta)
			_motor.kendarai(0.0, 0.0, 0.0, delta)
			_pemain.tokoh.kemudikan(_motor.setang_tampak(), true)
			if _waktu >= LAMA_NAIK:
				_tahap = Tahap.MOTOR
		Tahap.MOTOR:
			_kendarai(arah, delta)
			if aksi and absf(_motor.laju) < LAJU_TURUN:
				_turun()
		Tahap.TURUN:
			_pindah_badan(Transform3D.IDENTITY, delta)
			if _waktu >= LAMA_NAIK:
				_tahap = Tahap.JALAN
				_pemain.aktifkan(true)
	if not _motor.ditunggangi and not _motor_tenang:
		_motor_tenang = not _motor.parkir(delta)
	var p := _motor.tengah() if mode == "motor" else _pemain.global_position
	for w in _warga:
		w.pikir(p, mode == "motor", delta)
	_atur_ucapan(p, delta)
	_hitung += 1
	if _hitung % 6 == 0:
		_cari_ajakan()

func _process(delta: float) -> void:
	if _kendali == null:
		return
	var tokoh := _pemain.tokoh
	tokoh.maju(delta)
	var geser := _kendali.ambil_lihat()
	if mode == "motor":
		var t := _motor.get_global_transform_interpolated()
		_kam.ikuti(t * Vector3(0.45, 0, 0), t.basis.get_euler().y - PI / 2, maxf(_motor.laju, 0.0), true, geser, delta)
	else:
		var t := _pemain.get_global_transform_interpolated()
		_kam.ikuti(t.origin, t.basis.get_euler().y + PI, _pemain.laju, false, geser, delta)
	# Terjepit di sudut sempit: badan disembunyikan daripada kamera berada di dalam kepala.
	tokoh.visible = _kam.jarak_nyata() > 0.55
	for w in _warga:
		w.gerakkan(_kam.global_position, delta)

func _ke_dunia(arah: Vector2) -> Vector3:
	var s := sin(_kam.putar)
	var c := cos(_kam.putar)
	return Vector3(c * arah.x - s * arah.y, 0, -s * arah.x - c * arah.y)

func _kendarai(arah: Vector2, delta: float) -> void:
	var gas := 0.0
	var rem := 0.0
	if _kendali.aktif:
		gas = maxf(_kendali.gas, clampf((arah.y - MATI) / 0.35, 0.0, 1.0))
		rem = maxf(_kendali.rem, clampf((-arah.y - MATI) / 0.35, 0.0, 1.0))
	_motor.kendarai(arah.x, gas, rem, delta)
	_pemain.global_position = _motor.global_position
	_pemain.tokoh.kemudikan(_motor.setang_tampak(), _motor.kaki_turun() and gas < 0.1)

# ---------- naik dan turun ----------

func _aksi_jalan() -> void:
	_cari_ajakan()
	if _calon != null:
		_bicara(_calon)
	elif _motor_dekat:
		_tutup_ucapan()
		_waktu = 0.0
		_tahap = Tahap.HAMPIRI
		_sisi = signf((_motor.global_transform.affine_inverse() * _pemain.global_position).z)
		if _sisi == 0.0:
			_sisi = -1.0
		_atur_ajakan("")

func _hampiri(delta: float) -> void:
	_waktu += delta
	var tuju := _motor.global_transform * Vector3(0.12, 0, 0.58 * _sisi) - _pemain.global_position
	tuju.y = 0.0
	if tuju.length_squared() < 0.03 or _waktu > 1.1:
		_naik()
		return
	_pemain.jalan(tuju.normalized(), false, delta)

func _naik() -> void:
	_pemain.aktifkan(false)
	_motor.ditunggangi = true
	_motor_tenang = false
	_pindah_induk(_motor.miring)
	_tahap = Tahap.NAIK
	_ganti_mode("motor")

func _turun() -> void:
	var tempat := _cari_tempat_turun()
	if not tempat.is_finite():
		return
	_motor.ditunggangi = false
	_motor.laju = 0.0
	_motor.velocity = Vector3.ZERO
	_motor_tenang = false
	_pemain.letakkan(tempat, wrapf(_motor.arah + PI / 2, -PI, PI))
	_pindah_induk(_pemain)
	_pemain.tokoh.mainkan("diam", 0.4)
	_tahap = Tahap.TURUN
	_ganti_mode("jalan")

func _pindah_induk(induk: Node3D) -> void:
	_pemain.tokoh.reparent(induk, true)
	_pemain.tokoh.reset_physics_interpolation()
	_asal = _pemain.tokoh.transform.orthonormalized()
	_waktu = 0.0

func _pindah_badan(tuju: Transform3D, delta: float) -> void:
	_waktu += delta
	var t := smoothstep(0.0, 1.0, minf(_waktu / LAMA_NAIK, 1.0))
	var kini := _asal.interpolate_with(tuju, t)
	kini.origin.y += sin(t * PI) * 0.1
	_pemain.tokoh.transform = kini if t < 1.0 else tuju

## Kiri dulu (sisi standar), lalu kanan, lalu belakang dan depan. INF bila semua sisi tertutup.
func _cari_tempat_turun() -> Vector3:
	var ruang := get_world_3d().direct_space_state
	var dari := _motor.global_transform * Vector3(0.12, 0.9, 0)
	for geser: Vector3 in [Vector3(0.12, 0, -0.62), Vector3(0.12, 0, 0.62), Vector3(0.1, 0, -0.85), Vector3(0.1, 0, 0.85), Vector3(-1.0, 0, 0), Vector3(-0.9, 0, -0.6), Vector3(-0.9, 0, 0.6), Vector3(1.75, 0, 0)]:
		var p := _motor.global_transform * geser
		var dasar := _lantai.tinggi(ruang, p)
		if dasar == Lantai.TIADA or absf(dasar - p.y) > 0.4:
			continue
		p.y = dasar
		if _kosong(p) and not _lantai.terhalang(ruang, dari, p + Vector3(0, 0.9, 0)):
			return p
	return Vector3.INF

func _kosong(p: Vector3) -> bool:
	_ruang_kosong.transform.origin = p + Vector3(0, _pemain.tinggi_tengah(), 0)
	_ruang_kosong.exclude = [_motor.get_rid(), _pemain.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(_ruang_kosong, 1).is_empty()

func _ganti_mode(baru: String) -> void:
	mode = baru
	mode_berubah.emit(baru)
	_cari_ajakan()

# ---------- ajakan dan obrolan ----------

func _cari_ajakan() -> void:
	_calon = null
	_motor_dekat = false
	if _tahap == Tahap.MOTOR:
		_atur_ajakan("Turun" if absf(_motor.laju) < LAJU_TURUN else "")
		return
	if _tahap != Tahap.JALAN:
		_atur_ajakan("")
		return
	var p := _pemain.global_position
	var terdekat := INF
	for w in _warga:
		var jauh := p.distance_to(w.position)
		if jauh < minf(terdekat, w.jangkau) and not _lantai.terhalang(get_world_3d().direct_space_state, p + Vector3(0, 1.35, 0), w.position + Vector3(0, 1.35, 0)):
			terdekat = jauh
			_calon = w
	var ke_motor := p.distance_to(_motor.tengah())
	if ke_motor < JANGKAU and (ke_motor < terdekat or _calon == null) and _lawan == null:
		_motor_dekat = true
		_calon = null
	if _motor_dekat:
		_atur_ajakan("Naik motor")
	elif _calon == null:
		_atur_ajakan("")
	else:
		_atur_ajakan("Lanjut" if _calon == _lawan else _calon.ajakan)

func _atur_ajakan(teks: String) -> void:
	if teks != _ajakan:
		_ajakan = teks
		ajakan_berubah.emit(teks)

func _bicara(w: Warga) -> void:
	if w == _lawan:
		_kalimat_berikut()
		return
	_tutup_ucapan()
	_lawan = w
	w.dengarkan(true)
	_kalimat = Obrolan.ambil(w.siapa, w.giliran)
	w.giliran += 1
	_ke = -1
	_kalimat_berikut()

func _kalimat_berikut() -> void:
	_ke += 1
	if _ke >= _kalimat.size():
		_tutup_ucapan()
		return
	var teks: String = _kalimat[_ke]
	_sisa_ucap = 2.2 + teks.length() * 0.06
	ucapan.emit(_lawan.nama, teks)

func _atur_ucapan(p: Vector3, delta: float) -> void:
	if _lawan == null:
		return
	_sisa_ucap -= delta
	if p.distance_to(_lawan.position) > _lawan.jangkau + 1.2:
		_tutup_ucapan()
	elif _sisa_ucap <= 0.0:
		_kalimat_berikut()

func _tutup_ucapan() -> void:
	if _lawan == null:
		return
	_lawan.dengarkan(false)
	_lawan = null
	ucapan.emit("", "")

# ---------- simpanan ----------

func simpan() -> Dictionary:
	var p := posisi_pemain()
	var m := _motor.global_position
	return {
		"versi": VERSI,
		"mode": mode,
		"pemain": [p.x, p.y, p.z],
		"arah": arah_pemain(),
		"motor": [m.x, m.y, m.z],
		"arah_motor": _motor.arah,
	}

## Bagian yang rusak dilewati, sisanya tetap dipakai.
func muat(data: Dictionary) -> void:
	var versi: Variant = data.get("versi")
	if not _angka(versi) or int(versi) != VERSI:
		return
	_tutup_ucapan()
	_ke_jalan()
	var letak_motor := _titik(data.get("motor"))
	if letak_motor.is_finite():
		_motor.letakkan(letak_motor, _sudut(data.get("arah_motor"), _motor.arah))
	var letak := _titik(data.get("pemain"))
	if letak.is_finite() and (data.get("mode") is String and data.get("mode") == "motor" or _kosong(letak)):
		_pemain.letakkan(letak, _sudut(data.get("arah"), _pemain.arah))
	if data.get("mode") is String and data.get("mode") == "motor" and letak_motor.is_finite():
		_naik()
		_pemain.tokoh.transform = _duduk
		_pemain.tokoh.reset_physics_interpolation()
		_motor.letakkan(_motor.global_position, _motor.arah)
		_tahap = Tahap.MOTOR
	_kam.langsung(posisi_pemain(), arah_pemain() + PI, mode == "motor")
	_cari_ajakan()

func _ke_jalan() -> void:
	_tahap = Tahap.JALAN
	_motor.ditunggangi = false
	_motor_tenang = false
	if _pemain.tokoh.get_parent() != _pemain:
		_pemain.tokoh.reparent(_pemain, false)
	_pemain.tokoh.transform = Transform3D.IDENTITY
	_pemain.tokoh.reset_physics_interpolation()
	_pemain.aktifkan(true)
	_motor.laju = 0.0
	if mode != "jalan":
		_ganti_mode("jalan")

func _angka(nilai: Variant) -> bool:
	return (nilai is float or nilai is int) and is_finite(nilai)

func _sudut(nilai: Variant, cadangan: float) -> float:
	return wrapf(nilai, -PI, PI) if _angka(nilai) else cadangan

## INF bila bukan tiga angka wajar atau tidak ada pijakan di sana.
func _titik(nilai: Variant) -> Vector3:
	if not nilai is Array or nilai.size() != 3:
		return Vector3.INF
	for n: Variant in nilai:
		if not _angka(n) or absf(n) > 100000.0:
			return Vector3.INF
	var p := Vector3(nilai[0], nilai[1], nilai[2])
	var dasar := _lantai.tinggi(get_world_3d().direct_space_state, p + Vector3(0, 0.5, 0), 3.0)
	if dasar == Lantai.TIADA:
		return Vector3.INF
	return Vector3(p.x, dasar, p.z)
