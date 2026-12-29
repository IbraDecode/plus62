extends CharacterBody3D
## Pemain berjalan kaki. Badan bertabrakan mulai 0,36 m di atas pijakan, sehingga undakan rendah tinggal dinaiki.

const Tokoh := preload("res://skrip/main/tokoh.gd")
const Lantai := preload("res://skrip/main/lantai.gd")

const LAJU_JALAN := 1.5
const LAJU_LARI := 3.6
const JARI := 0.22
const TINGGI := 1.62
const KOLONG := 0.36
const BELOK := 9.0

signal melangkah(lari: bool)

var tokoh := Tokoh.new()
var laju := 0.0
var arah := 0.0             ## rotation.y; 0 = +Z

var _bentuk := CollisionShape3D.new()
var _lantai := Lantai.new()
var _jatuh := 0.0
var _aman := Vector3.ZERO

func _init() -> void:
	name = "Pemain"
	collision_layer = 4
	collision_mask = 5
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	# Tabung tegak: sisinya lurus, jadi badan tidak bisa merambat naik di tepi benda setinggi pinggang.
	var tabung := CylinderShape3D.new()
	tabung.radius = JARI
	tabung.height = TINGGI - KOLONG
	_bentuk.shape = tabung
	_bentuk.position.y = KOLONG + tabung.height * 0.5
	add_child(_bentuk)
	add_child(tokoh)

func siapkan() -> void:
	tokoh.siapkan("pemain")
	tokoh.panjangkan("jalan", 1.25)
	tokoh.panjangkan("lari", 1.5, 1.5)
	tokoh.siapkan_duduk()
	tokoh.pijak.connect(melangkah.emit)

func letakkan(p: Vector3, hadap: float) -> void:
	global_position = p
	_aman = p
	arah = hadap
	rotation.y = hadap
	laju = 0.0
	velocity = Vector3.ZERO
	_jatuh = 0.0
	reset_physics_interpolation()

func aktifkan(ya: bool) -> void:
	_bentuk.disabled = not ya
	laju = 0.0
	velocity = Vector3.ZERO

## tuju: arah dunia pada bidang datar, panjang 0..1.
func jalan(tuju: Vector3, lari: bool, delta: float) -> void:
	var kuat := minf(tuju.length(), 1.0)
	var target := 0.0
	if kuat > 0.08:
		target = LAJU_LARI * maxf(kuat, 0.7) if lari else LAJU_JALAN * maxf(kuat, 0.4)
		var hadap := atan2(tuju.x, tuju.z)
		var beda := absf(angle_difference(arah, hadap))
		arah = wrapf(lerp_angle(arah, hadap, 1.0 - exp(-BELOK * delta)), -PI, PI)
		# Berputar dulu baru melaju saat berbalik arah.
		target *= clampf(1.35 - beda / PI * 1.2, 0.15, 1.0)
	laju = move_toward(laju, target, (4.5 if target > laju else 7.0) * delta)
	rotation.y = arah
	var maju := Vector3(sin(arah), 0, cos(arah))
	velocity = maju * laju
	var semula := global_position
	move_and_slide()
	var pindah := global_position - semula
	pindah.y = 0.0
	# Terhalang dinding: laju mengikuti gerak nyata supaya kaki tidak berjalan di tempat.
	laju = minf(laju, pindah.length() / delta + 0.35) if get_slide_collision_count() > 0 else laju
	_pijak(semula.y, maju, delta)
	tokoh.langkahkan(pindah.length() / delta if get_slide_collision_count() > 0 else laju)

func _pijak(semula: float, maju: Vector3, delta: float) -> void:
	var p := global_position
	p.y = semula
	var ruang := get_world_3d().direct_space_state
	var dasar := maxf(_lantai.tinggi(ruang, p), _lantai.tinggi(ruang, p + maju * (JARI * minf(laju, 1.0))))
	if dasar > Lantai.TIADA:
		if p.y - dasar > 0.45:
			_jatuh += 9.8 * delta
			p.y = maxf(p.y - _jatuh * delta, dasar)
		else:
			_jatuh = 0.0
			p.y = move_toward(p.y, dasar, maxf(absf(dasar - p.y) * 14.0, 0.25) * delta)
			_aman = p
	else:
		_jatuh = minf(_jatuh + 9.8 * delta, 25.0)
		p.y -= _jatuh * delta
		if p.y < _aman.y - 12.0:
			letakkan(_aman + Vector3(0, 0.05, 0), arah)
			return
	global_position = p

func bentuk() -> Shape3D:
	return _bentuk.shape

func tinggi_tengah() -> float:
	return _bentuk.position.y
