extends SceneTree
## Uji gambar permainan di dunia jadi (atau dunia tiruan). Simpan ke folder dari argumen setelah "--".
## xvfb-run -a -s "-screen 0 1280x720x24" $GODOT --path game --rendering-driver opengl3 --fixed-fps 30 --script uji/uji_main_gambar.gd -- /tmp/gambar

var g: Node3D
var k: RefCounted
var folder := "/tmp/gambar"
var _bebas: Camera3D

func _initialize() -> void:
	_mulai.call_deferred()

func tunggu(detik: float) -> void:
	for i in roundi(detik * 30.0):
		await process_frame

func potret(nama: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [folder, nama])

## Memotret dari kamera lepas di sekitar titik.
func dekat(nama: String, pusat: Vector3, dari: Vector3, fov := 40.0) -> void:
	_bebas.fov = fov
	_bebas.look_at_from_position(pusat + dari, pusat)
	_bebas.make_current()
	await process_frame
	await process_frame
	await potret(nama)
	g.kamera.make_current()

func _mulai() -> void:
	var sisa := OS.get_cmdline_user_args()
	if not sisa.is_empty():
		folder = sisa[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var d: Node3D
	if ResourceLoader.exists("res://skrip/dunia/dunia.gd") and not sisa.has("tiruan"):
		d = load("res://skrip/dunia/dunia.gd").new()
		root.add_child(d)
		d.muat()
	else:
		d = load(get_script().resource_path.get_base_dir() + "/uji_main_dunia.gd").new()
		d.berwarna = true
		root.add_child(d)
		var cahaya := DirectionalLight3D.new()
		cahaya.rotation_degrees = Vector3(-40, 40, 0)
		root.add_child(cahaya)
	k = load("res://skrip/kendali.gd").new()
	g = load("res://skrip/main/permainan.gd").new()
	root.add_child(g)
	g.siapkan(d, k)
	_bebas = Camera3D.new()
	_bebas.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(_bebas)
	await tunggu(1.0)
	await potret("01_mulai")
	var arah: Vector3 = g.kamera.global_basis.x
	k.arah = Vector2(0, 1)
	await tunggu(1.2)
	await potret("02_jalan")
	await dekat("03_jalan_samping", g.posisi_pemain() + Vector3(0, 0.8, 0), arah * 3.0)
	k.arah = Vector2.ZERO
	await tunggu(0.5)
	await dekat("05_motor_parkir", g._motor.tengah() + Vector3(0, 0.5, 0), g._motor.global_transform.basis * Vector3(0.8, 0.5, -2.2))
	# Naik motor dari dekat.
	var p: Vector3 = g._motor.global_transform * Vector3(0.4, 0, -1.1)
	g._pemain.letakkan(p, g._motor.arah)
	g._kam.langsung(p, g._motor.arah - PI / 2, false)
	await tunggu(0.4)
	k.aksi.emit()
	await tunggu(0.75)
	await dekat("06_sedang_naik", g._motor.tengah() + Vector3(0, 0.8, 0), g._motor.global_transform.basis * Vector3(1.2, 0.6, -2.6))
	await tunggu(1.5)
	await potret("07_di_motor")
	for sudut: Array in [["08_berhenti_kiri", Vector3(0.6, 0.5, -2.6)], ["09_berhenti_depan", Vector3(2.4, 0.6, 1.2)]]:
		await dekat(sudut[0], g._motor.tengah() + Vector3(0, 0.75, 0), g._motor.global_transform.basis * sudut[1])
	# Melaju di jalan utama.
	var letak := Vector3(20, 0, -75.6)
	g._motor.letakkan(letak, 0.0)
	g._kam.langsung(letak, -PI / 2, true)
	k.gas = 1.0
	await tunggu(3.0)
	await potret("10_melaju")
	k.arah = Vector2(1, 0)
	k.gas = 0.3
	k.rem = 0.2
	await tunggu(0.35)
	await potret("11_belok")
	await dekat("12_belok_depan", g._motor.tengah() + Vector3(0, 0.75, 0), g._motor.global_transform.basis * Vector3(2.6, 0.5, 0.8))
	await dekat("13_belok_tangan", g._motor.global_transform * Vector3(0.75, 1.0, 0), g._motor.global_transform.basis * Vector3(0.7, 0.7, -0.9))
	k.arah = Vector2.ZERO
	k.gas = 0.0
	k.rem = 1.0
	await tunggu(2.0)
	k.rem = 0.0
	k.aksi.emit()
	await tunggu(1.5)
	await potret("14_turun")
	# Warga.
	for w: Node3D in g._warga:
		var hadap := Vector3(sin(w.rotation.y), 0, cos(w.rotation.y))
		if w.siapa in ["rahmat", "kadek"]:
			var q: Vector3 = w.position + hadap * 1.4
			g._ke_jalan()
			g._pemain.letakkan(q, w.rotation.y + PI)
			g._kam.langsung(q, w.rotation.y, false)
			await tunggu(0.6)
			k.aksi.emit()
			await tunggu(0.5)
			await potret("20_" + w.siapa)
			await dekat("21_%s_dekat" % w.siapa, w.position + Vector3(0, 0.7, 0), hadap * 2.0 + Vector3(-hadap.z, 0.3, hadap.x) * 1.6)
		else:
			var q: Vector3 = w.position + hadap * 5.0 + Vector3(0, 0, 0.8)
			g._ke_jalan()
			g._pemain.letakkan(q, w.rotation.y + PI)
			g._kam.langsung(q, w.rotation.y, false)
			await tunggu(1.0)
			await potret("22_" + w.siapa)
	# Lari.
	g._pemain.letakkan(Vector3(20, 0, -77), PI / 2)
	g._kam.langsung(g._pemain.position, -PI / 2, false)
	k.arah = Vector2(0, 1)
	k.lari = true
	await tunggu(1.5)
	for i in 4:
		await dekat("3%d_lari" % i, g.posisi_pemain() + Vector3(0, 0.8, 0), Vector3(0.3, 0.1, 3.0))
		await process_frame
	quit()
