extends SceneTree
## Uji antarmuka dan suara tanpa layar. Keluar dengan kode 1 bila ada yang gagal.

class TiruanPermainan extends Node3D:
	signal mode_berubah(mode: String)
	signal ajakan_berubah(teks: String)
	signal ucapan(nama: String, teks: String)
	signal langkah(lari: bool)
	signal benturan(kuat: float)
	var kamera: Camera3D
	var mode := "jalan"
	var laju := 0.0
	var pos := Vector3(52.8, 0, -11.4)
	func posisi_pemain() -> Vector3: return pos
	func arah_pemain() -> float: return 0.6
	func laju_kmj() -> float: return laju
	func ganti(m: String) -> void:
		mode = m
		mode_berubah.emit(m)

class TiruanDunia extends Node3D:
	var data := {}

var gagal := 0
var ui: Antarmuka
var k: Kendali
var p: TiruanPermainan
var d: TiruanDunia

func _initialize() -> void:
	_jalan()

func cek(benar: bool, nama: String) -> void:
	print("  %s %s" % ["lolos" if benar else "GAGAL", nama])
	if not benar:
		gagal += 1

func kirim(e: InputEvent) -> void:
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func sentuh(i: int, pos_dp: Vector2, turun: bool, batal := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = pos_dp * ui.scale.x
	e.pressed = turun
	e.canceled = batal
	kirim(e)

func seret(i: int, dari: Vector2, ke: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = ke * ui.scale.x
	e.relative = (ke - dari) * ui.scale.x
	kirim(e)

func tuts(kode: Key, turun: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = kode
	e.keycode = kode
	e.pressed = turun
	kirim(e)

func bingkai(n := 2) -> void:
	for i in n:
		await process_frame

func tunggu(detik: float) -> void:
	await create_timer(detik).timeout

func _jalan() -> void:
	Pengaturan.berkas = "user://uji_pengaturan.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Pengaturan.berkas))
	await process_frame
	root.size = Vector2i(1604, 720)
	d = TiruanDunia.new()
	if FileAccess.file_exists("res://model/blok.json"):
		d.data = JSON.parse_string(FileAccess.get_file_as_string("res://model/blok.json"))
	p = TiruanPermainan.new()
	p.kamera = Camera3D.new()
	p.add_child(p.kamera)
	k = Kendali.new()
	ui = Antarmuka.new()
	ui.uji_kepadatan = 1.65
	ui.uji_aman = Rect2(80, 0, 1524, 720)
	var mutu: Array[String] = []
	ui.mutu_berubah.connect(func(m: String) -> void: mutu.append(m))
	for n: Node in [d, p, ui]:
		root.add_child(n)
	ui.siapkan(k, p, d)
	await bingkai(3)
	cek(mutu == ["otomatis"], "mutu awal dikabarkan")

	print("Pembuka")
	cek(not k.aktif and not ui.mulai, "kendali mati sebelum mulai")
	sentuh(0, Vector2(300, 200), true)
	cek(not ui.mulai, "mulai saat jari diangkat")
	sentuh(0, Vector2(300, 200), false)
	await bingkai()
	cek(ui.mulai and k.aktif and ui.alat == "sentuh", "ketuk memulai permainan")
	var s := ui._sentuh

	print("Jalan kaki, multi-sentuh")
	sentuh(0, Vector2(160, 300), true)
	sentuh(1, Vector2(620, 150), true)
	seret(0, Vector2(160, 300), Vector2(160, 260))
	seret(1, Vector2(620, 150), Vector2(660, 140))
	cek(s.arah.y > 0.5 and absf(s.arah.x) < 0.01, "tuas maju")
	await bingkai()
	var l := k.ambil_lihat()
	cek(k.arah.y > 0.5 and l.x > 0.0 and l.y > 0.0, "tuas dan kamera bersamaan, tanda arah benar")
	seret(0, Vector2(160, 260), Vector2(160, 210))
	await bingkai()
	cek(k.lari and is_equal_approx(k.arah.length(), 1.0), "tarik jauh untuk lari")
	sentuh(0, Vector2(160, 210), false)
	await bingkai()
	cek(k.arah == Vector2.ZERO and not k.lari, "tuas dilepas, berhenti")
	sentuh(2, Vector2(140, 300), true)
	sentuh(3, s.rect_tombol("lari").get_center(), true)
	sentuh(3, s.rect_tombol("lari").get_center(), false)
	await bingkai()
	cek(k.lari, "tombol lari mengunci")
	sentuh(2, Vector2(140, 300), false)
	sentuh(1, Vector2(660, 140), false)
	await bingkai()
	cek(not k.lari and s._jari.is_empty(), "semua jari lepas")

	print("Aksi")
	var hitung := {"aksi": 0, "klakson": 0, "hp": 0}
	k.aksi.connect(func() -> void: hitung["aksi"] += 1)
	k.klakson.connect(func() -> void: hitung["klakson"] += 1)
	k.buka_hp.connect(func() -> void: hitung["hp"] += 1)
	cek(s.rect_tombol("aksi").size == Vector2.ZERO, "tanpa ajakan tidak ada tombol aksi")
	p.ajakan_berubah.emit("Ngobrol dengan Pak Rahmat")
	sentuh(0, s.rect_tombol("aksi").get_center(), true)
	sentuh(0, s.rect_tombol("aksi").get_center(), false)
	cek(hitung["aksi"] == 1, "tombol aksi sekali tekan sekali kirim")

	print("Naik motor")
	p.ganti("motor")
	p.ajakan_berubah.emit("Turun")
	await bingkai()
	sentuh(0, Vector2(160, 300), true)
	seret(0, Vector2(160, 300), Vector2(210, 296))
	sentuh(1, s.rect_tombol("gas").get_center(), true)
	sentuh(2, Vector2(560, 120), true)
	seret(2, Vector2(560, 120), Vector2(520, 120))
	sentuh(3, s.rect_tombol("klakson").get_center(), true)
	await bingkai()
	cek(k.arah.x > 0.7 and k.arah.y == 0.0 and k.gas == 1.0 and k.rem == 0.0 and k.ambil_lihat().x < 0.0 and hitung["klakson"] == 1, "tuas, gas, kamera, klakson: empat jari")
	seret(1, s.rect_tombol("gas").get_center(), s.rect_tombol("rem").get_center())
	await bingkai()
	cek(k.gas == 0.0 and k.rem == 1.0, "jempol bergeser dari gas ke rem")
	sentuh(1, Vector2.ZERO, false, true)
	await bingkai()
	cek(k.rem == 0.0, "sentuhan batal melepas rem")
	sentuh(1, s.rect_tombol("gas").get_center(), true)
	p.laju = 32.4
	await bingkai()
	cek(k.gas == 1.0 and s.rect_tombol("hp").size == Vector2.ZERO, "HP hilang saat melaju")
	ui.buka_hp()
	cek(not ui.hp_terbuka, "HP tidak bisa dibuka saat melaju")
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	cek(k.gas == 0.0 and s._jari.is_empty(), "pindah aplikasi melepas semua")
	for i in 4:
		sentuh(i, Vector2.ZERO, false)
	p.laju = 0.0
	await bingkai()

	print("HP")
	sentuh(0, Vector2(160, 300), true)
	seret(0, Vector2(160, 300), Vector2(160, 250))
	await bingkai()
	sentuh(1, s.rect_tombol("hp").get_center(), true)
	sentuh(1, s.rect_tombol("hp").get_center(), false)
	await bingkai()
	cek(ui.hp_terbuka and not k.aktif and k.arah == Vector2.ZERO and k.gas == 0.0 and hitung["hp"] == 1, "HP terbuka, masukan nol")
	seret(0, Vector2(160, 250), Vector2(160, 200))
	await bingkai()
	cek(k.arah == Vector2.ZERO, "jari lama tidak menggerakkan pemain")
	sentuh(0, Vector2(160, 200), false)
	await tunggu(0.5)
	for h in ["peta", "setelan", "tentang"]:
		ui._hp.buka_halaman(h)
		await bingkai()
		cek(ui._hp._isi.get_child_count() > 0, "halaman " + h)
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	cek(ui.hp_terbuka and ui._hp.halaman == "utama", "tombol kembali ke layar utama HP")
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tunggu(0.4)
	cek(not ui.hp_terbuka and not ui._hp.visible and k.aktif, "tombol kembali menutup HP")
	d.data = {}
	ui._hp.data = {}
	ui.buka_hp("peta")
	await bingkai()
	cek(ui._hp._peta.kosong(), "peta aman tanpa data")
	ui._hp.data = {"kol": [1, [1, 2], [0, 0, 0, 4, 5, 3]], "benda": ["x"]}
	ui._hp.buka_halaman("peta")
	cek(ui._hp._peta._kotak.size() == 1, "data peta rusak dilewati")

	print("Pengaturan")
	ui._hp.buka_halaman("setelan")
	await bingkai()
	var geser: HSlider = ui._hp._isi.find_child("volume", true, false)
	geser.value = 0.35
	cek(absf(AudioServer.get_bus_volume_linear(0) - 0.35) < 0.01, "volume langsung terasa")
	ui.pilihan.mutu = "ringan"
	ui._terapkan("mutu")
	cek(mutu[-1] == "ringan", "sinyal mutu_berubah")
	ui.pilihan.teks = 1.6
	ui.tutup_hp()
	var baca := Pengaturan.new()
	baca.muat()
	cek(baca.mutu == "ringan" and is_equal_approx(baca.volume, 0.35) and is_equal_approx(baca.teks, 1.6), "tersimpan dan terbaca lagi")
	var f := FileAccess.open(Pengaturan.berkas, FileAccess.WRITE)
	f.store_string("[tampilan]\nmutu=\"ngawur\"\nteks=\"x\"\n[suara]\nvolume=99\n[kamera]\nkepekaan=nan\n")
	f.close()
	baca = Pengaturan.new()
	baca.muat()
	cek(baca.mutu == "otomatis" and baca.teks == 1.0 and baca.volume == 1.0 and baca.kepekaan == 1.0, "berkas rusak kembali ke bawaan")
	await tunggu(0.4)

	print("Papan ketik dan gamepad")
	p.ganti("jalan")
	tuts(KEY_W, true)
	tuts(KEY_SHIFT, true)
	await bingkai()
	cek(ui.alat == "papan" and not s.visible and k.arah.y == 1.0 and k.lari, "WASD dan Shift, tombol sentuh hilang")
	p.ganti("motor")
	await bingkai()
	cek(k.gas == 1.0, "W menjadi gas")
	tuts(KEY_W, false)
	tuts(KEY_SHIFT, false)
	tuts(KEY_E, true)
	tuts(KEY_E, false)
	tuts(KEY_H, true)
	tuts(KEY_H, false)
	cek(hitung["aksi"] == 2 and hitung["klakson"] == 2, "E dan H")
	tuts(KEY_TAB, true)
	tuts(KEY_TAB, false)
	await bingkai()
	cek(ui.hp_terbuka and root.gui_get_focus_owner() != null, "Tab membuka HP dengan fokus")
	tuts(KEY_ESCAPE, true)
	tuts(KEY_ESCAPE, false)
	cek(not ui.hp_terbuka, "Esc menutup HP")
	var g := InputEventJoypadMotion.new()
	g.axis = JOY_AXIS_TRIGGER_RIGHT
	g.axis_value = 0.8
	kirim(g)
	await bingkai()
	cek(ui.alat == "gamepad" and absf(k.gas - 0.8) < 0.01, "gas gamepad bertahap")
	sentuh(0, Vector2(600, 100), true)
	sentuh(0, Vector2(600, 100), false)
	await bingkai()
	cek(s.visible and k.gas == 0.0, "kembali ke sentuh")

	print("Ukuran layar")
	ui.pilihan.teks = 2.0
	p.ajakan_berubah.emit("Turun")
	for u: Array in [[1604, 720, 1.65, 80], [1604, 720, 2.0, 80], [2400, 1080, 2.6, 100], [1280, 720, 2.25, 0], [720, 1604, 1.65, 0], [720, 1280, 2.0, 0], [2000, 1200, 1.5, 0]]:
		ui.uji_kepadatan = u[2]
		ui.uji_aman = Rect2(u[3], 0, u[0] - u[3], u[1])
		root.size = Vector2i(u[0], u[1])
		await bingkai()
		for m in ["jalan", "motor"]:
			p.ganti(m)
			for teks in ["Turun", "Ngobrol dengan Bang Yusuf"]:
				p.ajakan_berubah.emit(teks)
				_cek_letak("%dx%d @%.2f %s" % [u[0], u[1], u[2], m])
		ui.buka_hp("setelan")
		await bingkai()
		var pn := ui._hp._tempat
		cek(Rect2(Vector2.ZERO, ui._layar).encloses(pn) and ui._hp._panel.size.is_equal_approx(pn.size), "HP muat di %dx%d @%.2f" % [u[0], u[1], u[2]])
		ui.tutup_hp()
		await tunggu(0.3)

	await _suara()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Pengaturan.berkas))
	print("GAGAL: %d" % gagal if gagal else "SEMUA LOLOS")
	quit(1 if gagal else 0)

func _cek_letak(nama: String) -> void:
	var s := ui._sentuh
	var aman := ui._aman.grow(0.5)
	var rapi := true
	var daftar: Array = s._tombol.keys()
	for a: String in daftar:
		var r: Rect2 = s._tombol[a]
		if not aman.encloses(r) or minf(r.size.x, r.size.y) < 48.0:
			rapi = false
			print("    keluar atau kecil: ", a, r, aman)
		for b: String in daftar:
			if a < b and r.intersects(s._tombol[b]):
				rapi = false
				print("    tumpang tindih: ", a, " ", b)
		if r.intersects(Rect2(s.tuas_diam() - Vector2(56, 56), Vector2(112, 112))):
			rapi = false
			print("    menutup tuas: ", a)
	cek(rapi, "letak " + nama)

func _suara() -> void:
	print("Suara")
	d.data = {"benda": [{"jenis": "orang", "siapa": "kadek", "x": 10.0, "y": 20.0}, {"jenis": "orang", "siapa": "rahmat", "x": 90.0, "y": 20.0}, "rusak"]}
	p.laju = 0.0
	p.ganti("jalan")
	p.pos = Vector3(12, 0, -20)
	var v := Suara.new()
	root.add_child(v)
	v.siapkan(p, d, k)
	await tunggu(0.7)
	cek(v._tempat.size() == 2 and v._tempat[0]["p"].playing and not v._tempat[1]["p"].playing, "bengkel dekat berbunyi, warung jauh diam")
	cek(v._tempat[0]["p"].position.is_equal_approx(Vector3(10, 1, -20)), "letak bunyi di koordinat Godot")
	cek(not v._mesin[0].playing, "mesin mati saat jalan kaki")
	p.ganti("motor")
	ui.set_process(false)
	await tunggu(1.5)
	var diam := v._letup
	cek(v._mesin[0].playing and absf(diam - Suara.LANGSAM) < 1.0, "langsam")
	k.gas = 1.0
	await tunggu(0.8)
	var gas := v._letup
	p.laju = 55.0
	await tunggu(1.2)
	cek(gas > diam + 8.0 and v._letup > gas + 10.0, "nada naik mengikuti gas lalu laju (%.0f, %.0f, %.0f)" % [diam, gas, v._letup])
	var rapi := true
	for i in range(8, 90):
		v._letup = i
		rapi = rapi and absf(v._bobot(0) ** 2 + v._bobot(1) ** 2 + v._bobot(2) ** 2 - 1.0) < 0.001
	cek(rapi, "silang antarputaran tanpa lubang")
	k.klakson.emit()
	p.langkah.emit(true)
	p.benturan.emit(0.7)
	cek(v._klakson.playing and v._langkah.playing and v._benturan.playing, "klakson, langkah, benturan")
	k.gas = 0.0
	p.ganti("jalan")
	await tunggu(0.8)
	cek(not v._mesin[0].playing, "mesin berhenti setelah turun")
	v.atur_volume(0.5)
	cek(absf(AudioServer.get_bus_volume_linear(0) - 0.5) < 0.01, "atur_volume")
	v.free()
