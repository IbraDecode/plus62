extends AnimatableBody3D
## Warga: menunggu di tempat atau berjalan bolak-balik. Animasi dijarangkan menurut jarak dan pandangan.

const Tokoh := preload("res://skrip/main/tokoh.gd")
const Obrolan := preload("res://skrip/main/obrolan.gd")
const Jalur := preload("res://skrip/main/jalur.gd")

const DEKAT2 := 15.0 * 15.0
const JAUH2 := 45.0 * 45.0

var siapa := ""
var nama := ""
var ajakan := ""
var giliran := 0
var jangkau := 1.8          ## jarak ngobrol; lebih jauh untuk yang berdiri di balik meja
var tokoh := Tokoh.new()
var laju := 0.0

var _titik := PackedVector3Array()
var _tuju := 1
var _langkah := 1
var _laju_biasa := 1.0
var _arah := 0.0
var _arah_asal := 0.0
var _berdiri := true
var _bicara := false
var _tabungan := 0.0
var _terlihat: VisibleOnScreenNotifier3D

func siapkan(kunci: String, model: String, sikap: String, tinggi: float) -> void:
	siapa = kunci
	name = "Warga_" + kunci
	nama = Obrolan.nama(kunci)
	ajakan = "Ngobrol dengan " + nama
	sync_to_physics = false
	collision_layer = 4
	collision_mask = 0
	var kapsul := CapsuleShape3D.new()
	kapsul.radius = 0.24
	kapsul.height = tinggi
	var bentuk := CollisionShape3D.new()
	bentuk.shape = kapsul
	bentuk.position.y = tinggi * 0.5
	add_child(bentuk)
	add_child(tokoh)
	tokoh.siapkan(model)
	tokoh.mainkan(sikap, 0.0)
	_berdiri = sikap != "jongkok"
	_terlihat = VisibleOnScreenNotifier3D.new()
	_terlihat.aabb = AABB(Vector3(-0.6, 0, -0.6), Vector3(1.2, 1.8, 1.2))
	add_child(_terlihat)
	tokoh.acak_fase(fposmod(kunci.hash() * 0.137, 1.0))

func letakkan(p: Vector3, hadap: float) -> void:
	position = p
	_arah = hadap
	_arah_asal = hadap
	rotation.y = hadap

func jalur(titik: PackedVector3Array, laju_biasa: float) -> void:
	_titik = titik
	_laju_biasa = laju_biasa
	var arah := titik[1] - titik[0]
	letakkan(titik[0], atan2(arah.x, arah.z))

func rapikan(ruang: PhysicsDirectSpaceState3D) -> void:
	if _titik.size() > 1:
		jalur(Jalur.rapikan(_titik, ruang), _laju_biasa)

func dengarkan(ya: bool) -> void:
	_bicara = ya

func pikir(pemain: Vector3, bermotor: bool, delta: float) -> void:
	var ke_pemain := pemain - position
	ke_pemain.y = 0.0
	var jarak2 := ke_pemain.length_squared()
	if _titik.size() < 2:
		if _berdiri and jarak2 < DEKAT2:
			_hadap(atan2(ke_pemain.x, ke_pemain.z) if _bicara else _arah_asal, 3.0, delta)
		return
	var target := _laju_biasa
	if _bicara:
		target = 0.0
		_hadap(atan2(ke_pemain.x, ke_pemain.z), 4.0, delta)
	else:
		var sisa := _titik[_tuju] - position
		sisa.y = 0.0
		if sisa.length_squared() < 0.09:
			if _tuju + _langkah < 0 or _tuju + _langkah >= _titik.size():
				_langkah = -_langkah
			_tuju += _langkah
			return
		var hadap := atan2(sisa.x, sisa.z)
		_hadap(hadap, 3.5, delta)
		target *= clampf(1.2 - absf(angle_difference(_arah, hadap)), 0.0, 1.0)
		if _terhalang(ke_pemain, jarak2, bermotor):
			target = 0.0
	laju = move_toward(laju, target, (3.0 if target < laju else 1.2) * delta)
	if laju > 0.001:
		position += Vector3(sin(_arah), 0, cos(_arah)) * laju * delta

func _terhalang(ke_pemain: Vector3, jarak2: float, bermotor: bool) -> bool:
	var jangkau := 2.4 if bermotor else 1.25
	if jarak2 > jangkau * jangkau:
		return false
	var depan := ke_pemain.x * sin(_arah) + ke_pemain.z * cos(_arah)
	var samping := absf(ke_pemain.x * cos(_arah) - ke_pemain.z * sin(_arah))
	return depan > -0.1 and samping < (1.1 if bermotor else 0.6)

func _hadap(tuju: float, cepat: float, delta: float) -> void:
	if absf(angle_difference(_arah, tuju)) < 0.002:
		return
	_arah = wrapf(lerp_angle(_arah, tuju, 1.0 - exp(-cepat * delta)), -PI, PI)
	rotation.y = _arah

## Dipanggil tiap bingkai gambar.
func gerakkan(mata: Vector3, delta: float) -> void:
	if not _terlihat.is_on_screen():
		return
	var jarak2 := mata.distance_squared_to(position)
	if jarak2 > JAUH2:
		return
	_tabungan += delta
	if jarak2 > DEKAT2 and _tabungan < 0.066:
		return
	if _titik.size() > 1:
		tokoh.langkahkan(laju)
	tokoh.maju(minf(_tabungan, 0.2))
	_tabungan = 0.0
