extends SceneTree
## Seluruh aplikasi: buka, ketuk mulai, jalan, naik motor, gas, buka HP. Dijalankan dengan layar; menyimpan foto.
var utama: Node
var galat := 0
var folder := "/tmp"

func _initialize() -> void:
	_jalan.call_deferred()

func _tunggu(detik: float) -> void:
	await create_timer(detik).timeout

func _foto(nama: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [folder, nama])
	print("FOTO ", nama, " gambar=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " segitiga=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))

func _periksa(syarat: bool, teks: String) -> void:
	print("LULUS " if syarat else "GAGAL ", teks)
	galat += 0 if syarat else 1

func _ketuk(p: Vector2) -> void:
	for tekan: bool in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = tekan
		Input.parse_input_event(e)
		await _tunggu(0.15)

func _jalan() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("keluar="):
			folder = a.trim_prefix("keluar=")
	for f in ["user://simpanan.json", "user://pengaturan.cfg"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	utama = (load("res://adegan/utama.tscn") as PackedScene).instantiate()
	root.add_child(utama)
	var mulai := Time.get_ticks_msec()
	while not utama._siap and Time.get_ticks_msec() - mulai < 90000:
		await process_frame
	_periksa(utama._siap, "termuat dalam %d ms" % (Time.get_ticks_msec() - mulai))
	await _foto("1_pembuka")
	await _ketuk(root.get_visible_rect().size * 0.5)
	await _tunggu(1.5)
	await _foto("2_mulai")
	var k: Kendali = utama.kendali
	var p: Permainan = utama.permainan
	var awal := p.posisi_pemain()
	var tekan := InputEventKey.new()
	tekan.physical_keycode = KEY_W
	tekan.keycode = KEY_W
	tekan.pressed = true
	Input.parse_input_event(tekan)
	await _tunggu(1.5)
	await _foto("3_jalan")
	tekan = tekan.duplicate()
	tekan.pressed = false
	Input.parse_input_event(tekan)
	_periksa(p.posisi_pemain().distance_to(awal) > 0.5, "berjalan %.2f m" % p.posisi_pemain().distance_to(awal))
	# kembali ke dekat motor lewat simpanan, sekaligus menguji muat
	p.muat({})
	await _tunggu(0.5)
	var motor: Dictionary = {}
	for b: Dictionary in utama.dunia.data.benda:
		if b.jenis == "motor_pemain":
			motor = b
	var data := p.simpan()
	print("SIMPANAN ", data)
	var samping := Dunia.ke3(motor.x + 0.4, motor.y + 0.95)
	data.pemain = [samping.x, samping.y, samping.z]
	p.muat(data)
	await _tunggu(0.6)
	k.aksi.emit()
	await _tunggu(2.0)
	_periksa(p.mode == "motor", "naik motor")
	await _foto("4_motor")
	tekan = tekan.duplicate()
	tekan.pressed = true
	Input.parse_input_event(tekan)
	await _tunggu(1.6)
	await _foto("5_gas")
	_periksa(p.laju_kmj() > 3.0, "melaju %.1f km/jam" % p.laju_kmj())
	tekan = tekan.duplicate()
	tekan.pressed = false
	Input.parse_input_event(tekan)
	# HP hanya bisa dibuka saat motor hampir berhenti
	var spasi := InputEventKey.new()
	spasi.physical_keycode = KEY_SPACE
	spasi.keycode = KEY_SPACE
	spasi.pressed = true
	Input.parse_input_event(spasi)
	for i in 60:
		await _tunggu(0.1)
		if p.laju_kmj() < 1.0:
			break
	spasi = spasi.duplicate()
	spasi.pressed = false
	Input.parse_input_event(spasi)
	await _tunggu(0.6)
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	tab.keycode = KEY_TAB
	tab.pressed = true
	Input.parse_input_event(tab)
	await _tunggu(2.5)
	_periksa(not k.aktif, "HP terbuka")
	await _foto("6_hp")
	utama._simpan()
	_periksa(FileAccess.file_exists("user://simpanan.json"), "simpanan tertulis")
	print("HASIL galat=", galat)
	quit(1 if galat else 0)
