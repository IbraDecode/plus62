extends CharacterBody3D
## Motor matik: model sepeda kinematik. Akar di tanah di bawah poros belakang, menghadap +X.

const Lantai := preload("res://skrip/main/lantai.gd")

const SUMBU := 1.262
const LAJU_MAKS := 15.3         ## m/s, sekitar 55 km/jam
const LAJU_MUNDUR := 1.3
const TARIKAN := 3.1
const REM := 6.5
const SAMPING_MAKS := 3.9       ## m/s2, membatasi sudut setang saat kencang
const SETANG_MAKS := 0.56       ## rad, roda depan saat pelan
const SETANG_TAMPAK := 0.75     ## animasi tangan hanya sampai 24 derajat
const MIRING_MAKS := 0.42
const MIRING_PARKIR := -0.115
const POROS_SETANG := Vector3(-0.446, 0.895, 0)
const DUDUK := Vector3(0, PI / 2, 0)

signal membentur(kuat: float)

var miring := Node3D.new()      ## memuat model dan pengendara
var laju := 0.0
var arah := 0.0
var setang := 0.0               ## rad, kiri positif
var ditunggangi := false

var _bentuk := CollisionShape3D.new()
var _lantai := Lantai.new()
var _s: Node3D
var _depan: Node3D
var _belakang: Node3D
var _standar: Node3D
var _poros := POROS_SETANG.normalized()
var _dasar_setang: Basis
var _gas := 0.0
var _rem := 0.0
var _boleh_mundur := false
var _jeda_bentur := 0.0
var _rebah := MIRING_PARKIR
var _lipat := 0.0
var _putar_depan := 0.0
var _putar_belakang := 0.0

func _init() -> void:
	name = "MotorPemain"
	collision_layer = 4
	collision_mask = 7
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	var kotak := BoxShape3D.new()
	kotak.size = Vector3(1.86, 0.84, 0.5)
	_bentuk.shape = kotak
	_bentuk.position = Vector3(0.36, 0.58, 0)
	add_child(_bentuk)
	add_child(miring)

func siapkan() -> void:
	var model: Node3D = (load("res://model/motor.glb") as PackedScene).instantiate()
	miring.add_child(model)
	_s = model.get_node("setang")
	_depan = _s.get_node("roda_depan")
	_belakang = model.get_node("ayun/roda_belakang")
	_standar = model.get_node("standar")
	_dasar_setang = _s.basis
	_tampilkan()

func letakkan(p: Vector3, hadap: float) -> void:
	global_position = p
	arah = hadap
	rotation.y = hadap
	laju = 0.0
	setang = 0.0
	_gas = 0.0
	_rem = 0.0
	velocity = Vector3.ZERO
	_rebah = 0.0 if ditunggangi else MIRING_PARKIR
	_lipat = 1.0 if ditunggangi else 0.0
	_tampilkan()
	reset_physics_interpolation()

func depan() -> Vector3:
	return Vector3(cos(arah), 0, -sin(arah))

func tengah() -> Vector3:
	return global_position + depan() * 0.45

func kaki_turun() -> bool:
	return absf(laju) < 0.7 or laju < 0.0

## belok -1..1 (kanan positif); gas dan rem 0..1.
func kendarai(belok: float, gas: float, rem: float, delta: float) -> void:
	_gas = move_toward(_gas, gas, (2.2 if gas > _gas else 5.0) * delta)
	_rem = move_toward(_rem, rem, (4.0 if rem > _rem else 8.0) * delta)
	_atur_laju(rem, delta)
	_atur_setang(belok, delta)
	var laju_belok := laju * tan(setang) / SUMBU
	_putar(laju_belok * delta)
	_maju(delta)
	var rebah := clampf(-atan(laju * absf(laju) * tan(setang) / SUMBU / 9.81), -MIRING_MAKS, MIRING_MAKS)
	_rebah = lerpf(_rebah, rebah, 1.0 - exp(-7.0 * delta))
	_lipat = move_toward(_lipat, 1.0, 2.5 * delta)
	_tampilkan()

## Dipanggil saat tidak ditunggangi; mengembalikan false bila sudah tenang.
func parkir(delta: float) -> bool:
	laju = 0.0
	setang = lerpf(setang, 0.0, 1.0 - exp(-5.0 * delta))
	_rebah = lerpf(_rebah, MIRING_PARKIR, 1.0 - exp(-6.0 * delta))
	_lipat = move_toward(_lipat, 0.0, 3.0 * delta)
	_tampilkan()
	return _lipat > 0.0 or absf(_rebah - MIRING_PARKIR) > 0.001 or absf(setang) > 0.001

func _atur_laju(rem: float, delta: float) -> void:
	_jeda_bentur = maxf(_jeda_bentur - delta, 0.0)
	# Mundur dengan kaki baru boleh setelah motor berhenti dan rem dilepas dulu.
	if laju > 0.05:
		_boleh_mundur = false
	elif rem < 0.05:
		_boleh_mundur = true
	if _gas > 0.02 and _rem < 0.1:
		if laju < 0.0:
			laju = move_toward(laju, 0.0, 4.0 * delta)
		else:
			var sisa := 1.0 - pow(laju / LAJU_MAKS, 2.0)
			laju += TARIKAN * _gas * sisa * delta
	elif _rem > 0.02 and laju <= 0.0 and _boleh_mundur:
		laju = move_toward(laju, -LAJU_MUNDUR * _rem, 1.6 * delta)
	if laju > 0.0:
		var hambat := REM * _rem + (0.45 + laju * 0.055) * (1.0 - _gas)
		laju = maxf(laju - hambat * delta, 0.0)
	elif not (_rem > 0.02 and _boleh_mundur):
		laju = move_toward(laju, 0.0, 3.0 * delta)

func _atur_setang(belok: float, delta: float) -> void:
	var v := maxf(absf(laju), 0.1)
	var batas := minf(SETANG_MAKS, atan(SAMPING_MAKS * SUMBU / (v * v)))
	# Kurva lembut: geseran kecil jempol menghasilkan koreksi kecil.
	var tuju := -signf(belok) * pow(minf(absf(belok), 1.0), 1.4) * batas
	setang = lerpf(setang, tuju, 1.0 - exp(-(6.5 if absf(tuju) < absf(setang) else 4.5) * delta))

## Berputar hanya bila ujung motor tidak masuk ke dinding.
func _putar(sudut: float) -> void:
	if absf(sudut) < 0.00001:
		return
	var semula := global_transform
	arah = wrapf(arah + sudut, -PI, PI)
	var baru := Transform3D(Basis(Vector3.UP, arah), semula.origin)
	if test_move(baru, Vector3.ZERO, null, 0.001, true) and not test_move(semula, Vector3.ZERO, null, 0.001, true):
		arah = wrapf(arah - sudut, -PI, PI)
		return
	rotation.y = arah

func _maju(delta: float) -> void:
	var semula := global_position
	var hadap := depan()
	velocity = hadap * laju
	move_and_slide()
	var p := global_position
	if not p.is_finite():
		global_position = semula
		laju = 0.0
		return
	for i in get_slide_collision_count():
		var n := get_slide_collision(i).get_normal()
		n.y = 0.0
		if n.length_squared() < 0.01:
			continue
		n = n.normalized()
		var tegak := -hadap.dot(n) * signf(laju)
		if tegak <= 0.02:
			continue
		var kuat := absf(laju) * tegak
		laju *= 1.0 - clampf(tegak * tegak + 0.02, 0.0, 1.0)
		# Menyerempet: moncong pelan-pelan disejajarkan dengan dinding.
		if tegak < 0.75 and laju > 0.3:
			var singgung := (hadap + n * tegak).normalized()
			_putar(clampf(angle_difference(arah, atan2(-singgung.z, singgung.x)), -1.4 * delta, 1.4 * delta))
		if kuat > 0.8 and _jeda_bentur == 0.0:
			_jeda_bentur = 0.5
			membentur.emit(clampf(kuat / 9.0, 0.0, 1.0))
	var ruang := get_world_3d().direct_space_state
	p.y = semula.y
	var dasar := _lantai.tinggi(ruang, p + hadap * 0.6, 3.0)
	if dasar > Lantai.TIADA:
		p.y = move_toward(p.y, dasar, maxf(absf(dasar - p.y) * 12.0, 0.2) * delta)
		global_position = p
	else:
		# Tepi dunia: tahan di tempat, jangan jatuh.
		global_position = semula
		laju = 0.0
	_putar_depan = wrapf(_putar_depan - laju * delta / 0.25 / cos(setang), -PI, PI)
	_putar_belakang = wrapf(_putar_belakang - laju * delta / 0.259, -PI, PI)

func _tampilkan() -> void:
	miring.rotation.x = _rebah
	_s.basis = Basis(_poros, setang * SETANG_TAMPAK) * _dasar_setang
	_depan.rotation.z = _putar_depan
	_belakang.rotation.z = _putar_belakang
	_standar.rotation.z = -1.35 * smoothstep(0.0, 1.0, _lipat)

func setang_tampak() -> float:
	return rad_to_deg(setang * SETANG_TAMPAK)
