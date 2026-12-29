extends Camera3D
## Kamera orang ketiga: orbit milik pemain, cakrawala selalu datar, tidak menembus dinding.

const LAPIS := 3
const JARI := 0.18
const TUNGGU := 1.5             ## detik setelah geseran terakhir sebelum kamera ikut lagi
const KEJAR := 0.785            ## rad/detik, 45 derajat
const DUDUK_BAWAH := -0.35
const DUDUK_ATAS := 1.05

var putar := 0.0                ## 0 = memandang ke -Z
var tunduk := 0.08              ## positif = kamera di atas

var _pusat := Vector3.ZERO
var _jauh := 4.4
var _jauh_nyata := 4.4
var _tinggi := 1.35
var _diam := 10.0
var _kejar := 0.0
var _motor := false
var _bentuk := SphereShape3D.new()
var _kueri := PhysicsShapeQueryParameters3D.new()
var _jarak := Vector2(4.4, 5.2) ## jalan, motor

func _init() -> void:
	name = "Kamera"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	near = 0.08
	far = 800.0
	_bentuk.radius = JARI
	_kueri.shape = _bentuk
	_kueri.collision_mask = LAPIS

func _ready() -> void:
	get_viewport().size_changed.connect(_sesuaikan)
	_sesuaikan()

func _sesuaikan() -> void:
	var layar := get_viewport().get_visible_rect().size
	atur_layar(layar.x / maxf(layar.y, 1.0), OS.has_feature("mobile"))

## Bidang pandang tegak dan jarak menurut 62-Interaksi bagian 8 dan 62-Visual bagian 4.
func atur_layar(rasio: float, genggam: bool) -> void:
	keep_aspect = Camera3D.KEEP_HEIGHT
	if rasio < 1.0:
		fov = 65.0
		_jarak = Vector2(2.9, 3.4)
	elif rasio < 1.55:
		fov = 50.0
		_jarak = Vector2(3.9, 4.6)
	elif genggam or rasio > 1.95:
		fov = 45.0
		_jarak = Vector2(4.4, 5.2)
	else:
		fov = 55.0
		_jarak = Vector2(3.5, 4.1)

func langsung(kaki: Vector3, hadap: float, motor: bool) -> void:
	_motor = motor
	putar = hadap
	tunduk = 0.13 if motor else 0.08
	_jauh = _jarak.y if motor else _jarak.x
	_jauh_nyata = _jauh
	_tinggi = 1.25 if motor else 1.35
	_pusat = kaki + Vector3(0, _tinggi, 0)
	_diam = TUNGGU
	_kejar = 0.0
	_pasang(0.0)

## kaki: titik pijak sasaran; hadap: arah sasaran sebagai putaran kamera; laju dalam m/s.
func ikuti(kaki: Vector3, hadap: float, laju: float, motor: bool, geser: Vector2, delta: float) -> void:
	_motor = motor
	delta = minf(delta, 0.1)
	if geser.length_squared() > 0.0000001:
		putar = wrapf(putar - geser.x, -PI, PI)
		tunduk = clampf(tunduk - geser.y, DUDUK_BAWAH, DUDUK_ATAS)
		_diam = 0.0
		_kejar = 0.0
	else:
		_diam += delta
	if _diam > TUNGGU and laju > 0.6:
		_ikut_belakang(hadap, laju, delta)
	else:
		_kejar = 0.0
	_jauh = lerpf(_jauh, _jarak.y if motor else _jarak.x, 1.0 - exp(-3.0 * delta))
	_tinggi = lerpf(_tinggi, 1.25 if motor else 1.35, 1.0 - exp(-3.0 * delta))
	var tuju := kaki + Vector3(0, _tinggi, 0)
	var datar := 1.0 - exp(-18.0 * delta)
	_pusat.x = lerpf(_pusat.x, tuju.x, datar)
	_pusat.z = lerpf(_pusat.z, tuju.z, datar)
	_pusat.y = lerpf(_pusat.y, tuju.y, 1.0 - exp(-8.0 * delta))
	if _pusat.distance_squared_to(tuju) > 9.0:
		_pusat = tuju
	_pasang(delta)

func _ikut_belakang(hadap: float, laju: float, delta: float) -> void:
	var beda := angle_difference(putar, hadap)
	var batas := KEJAR
	if _motor:
		# Lebih cepat hanya bila arah jalan hampir keluar layar.
		batas += smoothstep(0.6, 1.2, absf(beda)) * 0.8
		tunduk = lerpf(tunduk, 0.13, 1.0 - exp(-0.8 * delta))
	else:
		# Saat berjalan hanya membantu sedikit, dan diam bila pemain berjalan ke arah kamera.
		batas = 0.3 * clampf(cos(beda) + 0.6, 0.0, 1.0)
	var ingin := clampf(beda * (2.2 if _motor else 0.8), -batas, batas) * minf(laju / 2.0, 1.0)
	_kejar = move_toward(_kejar, ingin, 2.2 * delta)
	putar = wrapf(putar + _kejar * delta, -PI, PI)

func _pasang(delta: float) -> void:
	var mundur := Vector3(sin(putar) * cos(tunduk), sin(tunduk), cos(putar) * cos(tunduk))
	var bebas := _jauh
	if is_inside_tree():
		_kueri.transform.origin = _pusat
		_kueri.motion = mundur * _jauh
		bebas = _jauh * get_world_3d().direct_space_state.cast_motion(_kueri)[0]
	# Masuk seketika supaya tidak pernah menembus, keluar pelan supaya tidak melompat.
	_jauh_nyata = bebas if bebas < _jauh_nyata else lerpf(_jauh_nyata, bebas, 1.0 - exp(-4.0 * delta))
	_jauh_nyata = maxf(_jauh_nyata, 0.02)
	global_transform = Transform3D(Basis.from_euler(Vector3(-tunduk, putar, 0)), _pusat + mundur * _jauh_nyata)

func jarak_nyata() -> float:
	return _jauh_nyata
