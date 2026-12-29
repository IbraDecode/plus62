extends "uji_ui.gd"
## Foto tiap keadaan antarmuka. Pakai: -- <folder> <kepadatan> <lubang kamera px> [alat]

func _jalan() -> void:
	var a := OS.get_cmdline_user_args()
	Pengaturan.berkas = "user://uji_gambar.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Pengaturan.berkas))
	await process_frame
	var u := Vector2(root.size)
	var lapis := CanvasLayer.new()
	root.add_child(lapis)
	for i in 2:
		var c := ColorRect.new()
		c.color = [Color("c9d6dc"), Color("7c756a")][i]
		c.position = Vector2(0, u.y * 0.45 * i)
		c.size = Vector2(u.x, u.y * (0.45 if i == 0 else 0.55))
		lapis.add_child(c)
	d = TiruanDunia.new()
	d.data = JSON.parse_string(FileAccess.get_file_as_string("res://model/blok.json"))
	p = TiruanPermainan.new()
	k = Kendali.new()
	ui = Antarmuka.new()
	ui.uji_kepadatan = float(a[1])
	var lubang := float(a[2])
	ui.uji_aman = Rect2(lubang, 0, u.x - lubang, u.y) if u.x > u.y else Rect2(0, lubang, u.x, u.y - lubang)
	for n: Node in [d, p, ui]:
		root.add_child(n)
	ui.siapkan(k, p, d)
	ui._ganti_alat(a[3] if a.size() > 3 else "sentuh", true)
	ui._gpu = "Adreno (TM) 610"
	await foto("01-pembuka")
	ui.mulai_main()
	await tunggu(0.6)
	await foto("02-jalan")
	p.ajakan_berubah.emit("Ngobrol dengan Pak Rahmat")
	p.ucapan.emit("Pak Rahmat", "Kadek sering ngopi di sini kalau bengkel sepi.")
	if ui.alat == "sentuh":
		sentuh(0, ui._sentuh.tuas_diam() + Vector2(20, -20), true)
		seret(0, Vector2.ZERO, ui._sentuh.tuas_diam() + Vector2(50, -70))
	await foto("03-ngobrol")
	if ui.alat == "sentuh":
		sentuh(0, Vector2.ZERO, false)
	p.ganti("motor")
	p.ajakan_berubah.emit("Turun")
	p.ucapan.emit("", "")
	await foto("04-motor-diam")
	p.ajakan_berubah.emit("")
	p.laju = 38.0
	await foto("05-motor-laju")
	p.ucapan.emit("Kadek", "Habis hujan begini, rem suka licin sebentar.")
	await foto("06-motor-ucapan")
	p.laju = 0.0
	p.ucapan.emit("", "")
	await bingkai(3)
	ui.buka_hp()
	await tunggu(0.6)
	await foto("07-hp")
	for h in ["peta", "setelan", "tentang"]:
		ui._hp.buka_halaman(h)
		await foto("08-" + h)
	ui._hp.buka_halaman("setelan")
	await bingkai()
	(ui._hp._isi.get_child(0) as ScrollContainer).scroll_vertical = 9999
	await foto("09-setelan-bawah")
	ui.pilihan.teks = 2.0
	ui._hp.buka_halaman("setelan")
	await foto("10-setelan-teks200")
	ui.tutup_hp()
	p.ucapan.emit("Kadek", "Kadek sering ngopi di sini kalau bengkel sepi.")
	await tunggu(0.4)
	await foto("11-ucapan-teks200")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Pengaturan.berkas))
	quit()

func foto(nama: String) -> void:
	await bingkai(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(nama + ".png"))
	print(nama, " perintah gambar 2D: ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
