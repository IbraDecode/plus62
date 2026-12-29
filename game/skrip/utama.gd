extends Node3D
## Menyusun dunia, permainan, antarmuka, dan suara; mengatur mutu gambar dan simpanan.

const BERKAS_SIMPAN := "user://simpanan.json"
const JEDA_SIMPAN := 20.0

## skala = resolusi 3D terhadap layar. "otomatis" bergerak di antara bawah dan atas.
const MUTU := {
	"ringan": {"skala": 0.62, "msaa": Viewport.MSAA_2X},
	"sedang": {"skala": 0.8, "msaa": Viewport.MSAA_2X},
	"tinggi": {"skala": 1.0, "msaa": Viewport.MSAA_4X},
}
const SKALA_BAWAH := 0.5

var dunia: Dunia
var permainan: Permainan
var antarmuka: Antarmuka
var suara: Suara
var kendali := Kendali.new()

var _otomatis := true
var _tingkat := "sedang"
var _sasaran_ms := 1000.0 / 30.0
var _waktu := 0.0
var _jumlah := 0
var _lambat := 0
var _longgar := 0
var _tahan := 0        ## putaran tunggu setelah kenaikan yang gagal
var _baru_naik := false
var _sejak_simpan := 0.0
var _siap := false


func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	var tirai := _buat_tirai()
	await _dua_bingkai()
	dunia = Dunia.new()
	add_child(dunia)
	dunia.muat()
	await _dua_bingkai()
	permainan = Permainan.new()
	add_child(permainan)
	permainan.siapkan(dunia, kendali)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_muat_simpanan()
	suara = Suara.new()
	add_child(suara)
	suara.siapkan(permainan, dunia, kendali)
	atur_mutu("otomatis")
	antarmuka = Antarmuka.new()
	antarmuka.mutu_berubah.connect(atur_mutu)
	add_child(antarmuka)
	antarmuka.siapkan(kendali, permainan, dunia)
	antarmuka.tampilkan_mutu(_tingkat)
	await _panaskan()
	tirai.queue_free()
	_siap = true


func _dua_bingkai() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func _buat_tirai() -> CanvasLayer:
	var lapis := CanvasLayer.new()
	lapis.layer = 100
	var latar := ColorRect.new()
	latar.color = Color("101116")
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	lapis.add_child(latar)
	var logo := TextureRect.new()
	logo.texture = load("res://ui/logo-gelap.svg")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.set_anchors_preset(Control.PRESET_FULL_RECT)
	logo.anchor_left = 0.32
	logo.anchor_right = 0.68
	logo.anchor_top = 0.3
	logo.anchor_bottom = 0.7
	lapis.add_child(logo)
	add_child(lapis)
	return lapis


## Semua bahan digambar sekali di balik tirai supaya tidak tersendat saat pertama terlihat.
func _panaskan() -> void:
	var jala: Array[GeometryInstance3D] = []
	var batas := PackedFloat32Array()
	for simpul in find_children("*", "GeometryInstance3D", true, false):
		var g := simpul as GeometryInstance3D
		jala.append(g)
		batas.append(g.visibility_range_end)
		g.visibility_range_end = 0.0
	var atas := Camera3D.new()
	add_child(atas)
	atas.far = 600.0
	atas.look_at_from_position(Dunia.ke3(60.0, -45.0, 90.0), Dunia.ke3(60.0, 40.0, 0.0))
	atas.current = true
	for i in 3:
		await get_tree().process_frame
	for i in jala.size():
		if is_instance_valid(jala[i]):
			jala[i].visibility_range_end = batas[i]
	permainan.kamera.current = true
	atas.queue_free()
	await _dua_bingkai()


# ---------- mutu gambar ----------

func _tingkat_awal() -> String:
	var gpu := RenderingServer.get_video_adapter_name().to_lower()
	if not OS.has_feature("mobile"):
		return "tinggi"
	for lemah in ["adreno (tm) 5", "adreno (tm) 60", "adreno (tm) 61", "mali-g5", "mali-t", "powervr"]:
		if gpu.contains(lemah):
			return "ringan"
	for kuat in ["adreno (tm) 7", "adreno (tm) 8", "mali-g7", "immortalis", "apple"]:
		if gpu.contains(kuat):
			return "tinggi"
	return "sedang"


func atur_mutu(pilihan: String) -> void:
	_otomatis = pilihan == "otomatis"
	_tingkat = _tingkat_awal() if _otomatis else pilihan
	var m: Dictionary = MUTU.get(_tingkat, MUTU.sedang)
	var layar := get_viewport()
	layar.msaa_3d = m.msaa
	layar.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	layar.scaling_3d_scale = m.skala
	layar.mesh_lod_threshold = {"ringan": 4.0, "sedang": 2.0}.get(_tingkat, 1.0)
	dunia.atur_mutu(_tingkat)
	Engine.max_fps = 30 if _tingkat == "ringan" else 60
	_sasaran_ms = 1000.0 / Engine.max_fps
	_tahan = 0
	_baru_naik = false
	_lambat = 0
	_longgar = 0
	if antarmuka != null and antarmuka.is_inside_tree():
		antarmuka.tampilkan_mutu(_tingkat)


## Tiap dua detik: turunkan resolusi bila berat, naikkan perlahan bila lama longgar.
func _sesuaikan(delta: float) -> void:
	_waktu += delta
	_jumlah += 1
	if _waktu < 2.0:
		return
	var ms := _waktu * 1000.0 / _jumlah
	_waktu = 0.0
	_jumlah = 0
	if not _otomatis:
		return
	var layar := get_viewport()
	var atas: float = MUTU[_tingkat].skala
	_tahan = maxi(_tahan - 1, 0)
	if ms > _sasaran_ms * 1.12:
		_lambat += 1
		_longgar = 0
	elif ms < _sasaran_ms * 1.02:
		_longgar += 1
		_lambat = 0
	else:
		_lambat = 0
		_longgar = 0
	if _lambat >= 2 and layar.scaling_3d_scale > SKALA_BAWAH:
		layar.scaling_3d_scale = maxf(layar.scaling_3d_scale - 0.08, SKALA_BAWAH)
		_lambat = 0
		if _baru_naik:
			_tahan = 60
		_baru_naik = false
	elif _longgar >= 10 and _tahan == 0 and layar.scaling_3d_scale < atas:
		layar.scaling_3d_scale = minf(layar.scaling_3d_scale + 0.05, atas)
		_longgar = 0
		_baru_naik = true


func _process(delta: float) -> void:
	if not _siap:
		return
	_sesuaikan(delta)
	_sejak_simpan += delta
	if _sejak_simpan > JEDA_SIMPAN:
		_simpan()


# ---------- simpanan ----------

func _simpan() -> void:
	_sejak_simpan = 0.0
	if not _siap:
		return
	# Ditulis ke berkas sementara dulu supaya simpanan lama tetap utuh bila HP mati mendadak.
	var berkas := FileAccess.open(BERKAS_SIMPAN + ".baru", FileAccess.WRITE)
	if berkas == null:
		return
	berkas.store_string(JSON.stringify(permainan.simpan()))
	berkas.close()
	DirAccess.rename_absolute(BERKAS_SIMPAN + ".baru", BERKAS_SIMPAN)


func _muat_simpanan() -> void:
	if not FileAccess.file_exists(BERKAS_SIMPAN):
		return
	var isi: Variant = JSON.parse_string(FileAccess.get_file_as_string(BERKAS_SIMPAN))
	if isi is Dictionary:
		permainan.muat(isi)


func _notification(apa: int) -> void:
	match apa:
		NOTIFICATION_APPLICATION_PAUSED:
			_simpan()
			get_tree().paused = true
		NOTIFICATION_APPLICATION_RESUMED:
			get_tree().paused = false
		NOTIFICATION_WM_CLOSE_REQUEST:
			_simpan()
			get_tree().quit()
