class_name Dunia
extends Node3D
## Satu wilayah: jala, cahaya panggang, penghalang, langit, serta bahan untuk benda bergerak.

const JARAK_HALUS := 70.0
const JARAK_BAYANGAN := 26.0
const WARNA_MOTOR: Array[Color] = [Color("6b2126"), Color("22262c"), Color("c9ccd0"), Color("234a75"), Color("9a2420")]

## Setelan tiap waktu; petanya memakai akhiran nama berkas yang sama.
const WAKTU := {
	"sore": {"akhiran": "", "kabut": Vector4(0.62, 0.58, 0.52, 0.0032), "langit": 8.0, "malam": 0.0},
	"malam": {"akhiran": "_malam", "kabut": Vector4(0.020, 0.022, 0.032, 0.0042), "langit": 0.25, "malam": 1.0},
}

var data: Dictionary = {}
var waktu := ""
var _nama := ""
var _mutu := "sedang"
var _adegan: Node
var _langit: ShaderMaterial
var _pendar: MultiMeshInstance3D
var _lampu: Array[Vector4] = []
var _sorot: Array[Node3D] = []
var _sejak_lampu := 1.0
var _duga: Texture2D
var _pantul: Texture2D
var _simpan: Array[Resource] = []
var _bahan: Dictionary = {}
var _tanah: Array[MeshInstance3D] = []
var _halus: Array[MeshInstance3D] = []
var _bayangan: Array[Dictionary] = []


static func ke3(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3(x, z, -y)


func _init() -> void:
	name = "Dunia"


func muat(nama := "blok") -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://model/%s.json" % nama))
	_nama = nama
	_pasang_tabel()
	_pasang_langit()
	_pasang_penghalang()
	_pasang_kursi()
	atur_waktu("sore")


## Menukar seluruh cahaya. Peta lama dilepas dulu supaya dua set tidak pernah berada di memori bersama.
func atur_waktu(baru: String) -> void:
	if baru == waktu or not WAKTU.has(baru):
		return
	waktu = baru
	var w: Dictionary = WAKTU[baru]
	if _adegan != null:
		_adegan.free()
	_tanah.clear()
	_halus.clear()
	for bahan: ShaderMaterial in _bahan.values():
		if bahan.get_shader_parameter("cahaya") != null:
			bahan.set_shader_parameter("cahaya", null)
	_langit.set_shader_parameter("tekstur", null)
	var cahaya: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://model/%s%s.json" % [_nama, w.akhiran]))
	var e: Array = cahaya.e_matahari
	RenderingServer.global_shader_parameter_set("g_matahari", Vector3(e[0], e[1], e[2]))
	RenderingServer.global_shader_parameter_set("g_kabut", w.kabut)
	RenderingServer.global_shader_parameter_set("g_langit_skala", w.langit)
	RenderingServer.global_shader_parameter_set("g_malam", w.malam)
	_duga = _peta("duga%s.bin" % w.akhiran, 55, 258, Image.FORMAT_RGBAH)
	RenderingServer.global_shader_parameter_set("g_duga", _duga)
	_pantul = _tekstur("langit_pantul" + str(w.akhiran))
	RenderingServer.global_shader_parameter_set("g_langit", _pantul)
	_langit.set_shader_parameter("tekstur", _tekstur("langit" + str(w.akhiran)))
	_pasang_jala(_nama + str(w.akhiran))
	for id: String in _bahan:
		_pasang_cahaya(_bahan[id], id.get_slice("|", 0))
	_pasang_pendar(cahaya.get("lampion", []))
	for s in _sorot:
		if is_instance_valid(s):
			s.visible = w.malam > 0.5
	atur_mutu(_mutu)


## Lampu depan untuk motor yang dikendarai; hanya tampak pada malam hari. Depan motor = +X.
func pasang_lampu(akar: Node3D) -> void:
	var bidang := PlaneMesh.new()
	bidang.size = Vector2(8.0, 4.4)
	var sorot := MeshInstance3D.new()
	sorot.name = "Sorot"
	sorot.mesh = bidang
	sorot.material_override = _ambil("sorot")
	sorot.position = Vector3(5.3, 0.03, 0.0)
	sorot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sorot.visible = waktu == "malam"
	akar.add_child(sorot)
	_sorot.append(sorot)


func atur_mutu(mutu: String) -> void:
	_mutu = mutu
	var ringan := mutu == "ringan"
	for jala in _tanah:
		jala.material_override = _ambil("tanah_ringan" if ringan else "tanah", jala.get_meta("tekstur"))
	for jala in _halus:
		jala.visibility_range_end = 45.0 if ringan else (120.0 if mutu == "tinggi" else JARAK_HALUS)


# ---------- peta cahaya ----------

func _peta(berkas: String, lebar: int, tinggi: int, format: Image.Format) -> ImageTexture:
	var isi := FileAccess.get_file_as_bytes("res://model/" + berkas)
	return ImageTexture.create_from_image(Image.create_from_data(lebar, tinggi, false, format, isi))


func _pasang_tabel() -> void:
	var isi := FileAccess.get_file_as_bytes("res://model/lut.bin")
	var lapis: Array[Image] = []
	var besar := 33 * 33 * 8
	for i in 33:
		lapis.append(Image.create_from_data(33, 33, false, Image.FORMAT_RGBAH, isi.slice(i * besar, (i + 1) * besar)))
	var tabel := ImageTexture3D.new()
	tabel.create(Image.FORMAT_RGBAH, 33, 33, 33, false, lapis)
	var tinggi := _peta("tinggi.bin", 800, 464, Image.FORMAT_RH)
	_simpan.append_array([tabel, tinggi])
	RenderingServer.global_shader_parameter_set("g_lut", tabel)
	RenderingServer.global_shader_parameter_set("g_tinggi", tinggi)


func _pasang_langit() -> void:
	var bahan := ShaderMaterial.new()
	bahan.shader = load("res://bahan/langit.gdshader")
	_langit = bahan
	var bola := SphereMesh.new()
	bola.radius = 380.0
	bola.height = 760.0
	bola.radial_segments = 48
	bola.rings = 24
	bola.flip_faces = true
	var kubah := MeshInstance3D.new()
	kubah.name = "Langit"
	kubah.mesh = bola
	kubah.material_override = bahan
	kubah.custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
	kubah.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kubah)
	var alam := Environment.new()
	alam.background_mode = Environment.BG_COLOR
	alam.background_color = Color("8f8a80")
	alam.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	alam.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var simpul := WorldEnvironment.new()
	simpul.environment = alam
	add_child(simpul)


# ---------- bahan ----------

func _tekstur(nama: String) -> Texture2D:
	var jalur := "res://tekstur/%s.png" % nama
	return load(jalur) if ResourceLoader.exists(jalur) else null


## Bahan dibuat sekali lalu dipakai bersama.
func _ambil(shader: String, tekstur := "", kunci := "") -> ShaderMaterial:
	var id := "%s|%s|%s" % [shader, tekstur, kunci]
	if _bahan.has(id):
		return _bahan[id]
	var bahan := ShaderMaterial.new()
	bahan.shader = load("res://bahan/%s.gdshader" % shader)
	if tekstur != "":
		bahan.set_shader_parameter("tekstur", _tekstur(tekstur))
	if shader == "daun":
		bahan.render_priority = 1  # setelah dinding, supaya daun yang tertutup cepat ditolak
	_pasang_cahaya(bahan, shader)
	_bahan[id] = bahan
	return bahan


func _pasang_cahaya(bahan: ShaderMaterial, shader: String) -> void:
	var akhiran: String = WAKTU[waktu].akhiran if waktu != "" else ""
	match shader:
		"statis":
			bahan.set_shader_parameter("cahaya", _tekstur("cahaya" + akhiran))
		"tanah", "tanah_ringan":
			bahan.set_shader_parameter("cahaya", _tekstur("cahaya_tanah" + akhiran))
			bahan.set_shader_parameter("basah", _tekstur("basah"))


## Lampion: [x, y, z, besar, r, g, b] koordinat Blender.
func _pasang_pendar(daftar: Array) -> void:
	_lampu.clear()
	if _pendar != null:
		_pendar.free()
		_pendar = null
	if daftar.is_empty():
		return
	var papan := QuadMesh.new()
	papan.size = Vector2.ONE * 2.0
	var banyak := MultiMesh.new()
	banyak.transform_format = MultiMesh.TRANSFORM_3D
	banyak.use_custom_data = true
	banyak.mesh = papan
	banyak.instance_count = daftar.size()
	for i in daftar.size():
		var l: Array = daftar[i]
		var letak := ke3(l[0], l[1], l[2])
		banyak.set_instance_transform(i, Transform3D(Basis.IDENTITY, letak))
		banyak.set_instance_custom_data(i, Color(l[4], l[5], l[6], float(l[3]) * 0.45))
		_lampu.append(Vector4(letak.x, letak.y, letak.z, clampf(float(l[3]), 0.3, 1.5)))
	_pendar = MultiMeshInstance3D.new()
	_pendar.name = "Pendar"
	_pendar.multimesh = banyak
	_pendar.material_override = _ambil("pendar")
	_pendar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pendar)
	_sejak_lampu = 1.0


## Enam lampu terdekat dikirim ke bahan tanah dua kali per detik.
func _pilih_lampu(mata: Vector3) -> void:
	_lampu.sort_custom(func(a: Vector4, b: Vector4) -> bool:
		return mata.distance_squared_to(Vector3(a.x, a.y, a.z)) / a.w < mata.distance_squared_to(Vector3(b.x, b.y, b.z)) / b.w)
	var dekat := _lampu.slice(0, 6)
	for id: String in _bahan:
		if id.begins_with("tanah"):
			(_bahan[id] as ShaderMaterial).set_shader_parameter("lampu", dekat)


func _pasang_jala(nama: String) -> void:
	var adegan: Node = (load("res://model/%s.glb" % nama) as PackedScene).instantiate()
	_adegan = adegan
	add_child(adegan)
	for simpul in adegan.find_children("*", "MeshInstance3D", true, false):
		var jala := simpul as MeshInstance3D
		var potong := str(jala.name).split("_")
		var jenis := potong[0]
		var tekstur := "_".join(potong.slice(1, _awal_petak(potong)))
		jala.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jala.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		match jenis:
			"tn":
				jala.set_meta("tekstur", tekstur)
				_tanah.append(jala)
				jala.material_override = _ambil("tanah", tekstur)
			"ti":
				jala.material_override = _ambil("daun" if tekstur == "daun" else "titik", tekstur)
				if tekstur != "daun":
					_halus.append(jala)
					jala.visibility_range_end = JARAK_HALUS
					jala.visibility_range_end_margin = 4.0
			_:
				jala.material_override = _ambil("statis", tekstur)


## Nama jala: jenis_tekstur_petakx_petaky; nama tekstur boleh memuat garis bawah.
func _awal_petak(potong: PackedStringArray) -> int:
	for i in range(potong.size() - 1, 0, -1):
		if not potong[i].is_valid_int() and potong[i] != "":
			return i + 1
	return potong.size()


func pasang_bahan(akar: Node3D, jenis: String, kunci := "") -> void:
	var bahan: ShaderMaterial
	if jenis == "orang":
		bahan = _ambil("orang", "orang_" + kunci)
	else:
		bahan = _ambil("motor", "", kunci)
		bahan.set_shader_parameter("cat", WARNA_MOTOR[clampi(int(kunci), 0, WARNA_MOTOR.size() - 1)])
	for simpul in akar.find_children("*", "MeshInstance3D", true, false):
		var jala := simpul as MeshInstance3D
		jala.material_override = bahan
		jala.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---------- bayangan benda bergerak ----------

func daftarkan_bayangan(akar: Node3D, jenis: String) -> void:
	var bahan := ShaderMaterial.new()
	bahan.shader = load("res://bahan/bayangan.gdshader")
	bahan.render_priority = 1
	var jala_: Array[MeshInstance3D] = []
	for simpul in akar.find_children("*", "MeshInstance3D", true, false):
		var jala := simpul as MeshInstance3D
		jala.extra_cull_margin = 2.5
		jala_.append(jala)
	var bidang := PlaneMesh.new()
	bidang.size = Vector2(0.62, 0.62) if jenis == "orang" else Vector2(2.0, 0.72)
	var kontak := MeshInstance3D.new()
	kontak.name = "Kontak"
	kontak.mesh = bidang
	kontak.material_override = _ambil("kontak")
	kontak.position = Vector3(0.0 if jenis == "orang" else 0.63, 0.018, 0.0)
	kontak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	akar.add_child(kontak)
	_bayangan.append({"akar": akar, "bahan": bahan, "lantai": INF, "jala": jala_, "tampak": false})


func _process(delta: float) -> void:
	var kamera := get_viewport().get_camera_3d()
	if kamera == null:
		return
	var mata := kamera.global_position
	_sejak_lampu += delta
	if _sejak_lampu > 0.5 and not _lampu.is_empty():
		_sejak_lampu = 0.0
		_pilih_lampu(mata)
	for b in _bayangan:
		if not is_instance_valid(b.akar):
			continue
		var akar: Node3D = b.akar
		if not akar.is_inside_tree():
			continue
		# Bayangan menggambar jala sekali lagi, jadi hanya untuk yang dekat.
		var tampak: bool = mata.distance_squared_to(akar.global_position) < (JARAK_BAYANGAN * JARAK_BAYANGAN * (1.2 if b.tampak else 1.0))
		if tampak != b.tampak:
			b.tampak = tampak
			for jala: MeshInstance3D in b.jala:
				jala.material_overlay = b.bahan if tampak else null
		if not tampak:
			continue
		var lantai := akar.global_position.y
		if absf(lantai - float(b.lantai)) > 0.004:
			b.lantai = lantai
			(b.bahan as ShaderMaterial).set_shader_parameter("lantai", lantai)


# ---------- penghalang ----------

func _pasang_penghalang() -> void:
	var dinding := StaticBody3D.new()
	dinding.name = "Dinding"
	dinding.collision_layer = 1
	dinding.collision_mask = 0
	add_child(dinding)
	for k: Array in data.kol:
		_kotak(dinding, k)
	var lantai := StaticBody3D.new()
	lantai.name = "Lantai"
	lantai.collision_layer = 2
	lantai.collision_mask = 0
	add_child(lantai)
	for k: Array in data.lantai:
		_kotak(lantai, k)
	var t: Array = data.tanah
	_kotak(lantai, [t[0], t[1], -1.0, t[2], t[3], 0.0])


func _kotak(induk: StaticBody3D, k: Array) -> void:
	var bentuk := BoxShape3D.new()
	bentuk.size = Vector3(maxf(k[3] - k[0], 0.02), maxf(k[5] - k[2], 0.02), maxf(k[4] - k[1], 0.02))
	var simpul := CollisionShape3D.new()
	simpul.shape = bentuk
	simpul.position = ke3((k[0] + k[3]) * 0.5, (k[1] + k[4]) * 0.5, (k[2] + k[5]) * 0.5)
	induk.add_child(simpul)


func _pasang_kursi() -> void:
	if not ResourceLoader.exists("res://model/kursi.glb"):
		return
	var asal := (load("res://model/kursi.glb") as PackedScene).instantiate()
	var jala := asal.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var letak: Array[Transform3D] = []
	for b: Dictionary in data.benda:
		if b.jenis == "kursi":
			letak.append(Transform3D(Basis(Vector3.UP, deg_to_rad(b.h)), ke3(b.x, b.y, b.z)))
	var banyak := MultiMesh.new()
	banyak.transform_format = MultiMesh.TRANSFORM_3D
	banyak.mesh = jala.mesh
	banyak.instance_count = letak.size()
	for i in letak.size():
		banyak.set_instance_transform(i, letak[i])
	var kursi := MultiMeshInstance3D.new()
	kursi.name = "Kursi"
	kursi.multimesh = banyak
	kursi.material_override = _ambil("kursi")
	kursi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kursi)
	asal.free()
