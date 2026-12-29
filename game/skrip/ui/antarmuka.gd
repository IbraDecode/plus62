class_name Antarmuka
extends CanvasLayer
## Semua masukan dan tampilan 2D. Ukuran ditulis dalam dp; lapisan ini yang diperbesar sesuai kepadatan layar.

signal mutu_berubah(mutu: String)

const GAMEPAD_MATI := 0.18
const LAJU_LIHAT_GAMEPAD := 2.6   ## radian per detik
const PEKA_TETIKUS := 0.0024      ## radian per piksel

var pilihan := Pengaturan.new()
var alat := "sentuh"              ## "sentuh", "papan", atau "gamepad"
var mulai := false
var hp_terbuka := false
## Untuk uji: kepadatan (piksel per dp) dan daerah aman (piksel layar) pengganti.
var uji_kepadatan := 0.0
var uji_aman := Rect2()

var _kendali: Kendali
var _permainan: Node
var _layar := Vector2.ZERO        ## dp
var _aman := Rect2()              ## dp
var _s := 1.0
var _akar := Control.new()
var _sentuh := KendaliSentuh.new()
var _papan := Control.new()       ## laju, ucapan, dan petunjuk tombol
var _fps := Label.new()
var _hp: HpUI
var _pembuka := Control.new()
var _logo := TextureRect.new()
var _ketuk := Label.new()
var _bantuan := Label.new()
var _motor := false
var _laju := 0
var _ajakan := ""
var _nama := ""
var _ucapan := ""
var _mutu_aktif := ""
var _gpu := ""
var _fps_tampil := -1
var _jeda_detik := 0.0
var _lihat_tetikus := Vector2.ZERO
var _jari_mulai := -1
var _aman_lalu := Rect2()

func siapkan(kendali: Kendali, permainan: Node, dunia: Node) -> void:
	_kendali = kendali
	_permainan = permainan
	_kendali.aktif = false
	_hp.data = dunia.get("data") if dunia != null and dunia.get("data") is Dictionary else {}
	_hp.posisi = permainan.posisi_pemain
	_hp.arah = permainan.arah_pemain
	permainan.mode_berubah.connect(_mode)
	permainan.ajakan_berubah.connect(_ubah_ajakan)
	permainan.ucapan.connect(_ubah_ucapan)
	_mode(str(permainan.get("mode")))
	mutu_berubah.emit.call_deferred(pilihan.mutu)

## Opsional: mutu yang benar-benar dipakai saat pilihannya otomatis.
func tampilkan_mutu(nama: String) -> void:
	_mutu_aktif = nama
	_fps_tampil = -1

func _init() -> void:
	layer = 10
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	pilihan.muat()
	_hp = HpUI.new(pilihan)

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	get_tree().quit_on_go_back = false
	_gpu = RenderingServer.get_video_adapter_name()
	if _gpu == "":
		_gpu = "GPU tidak dikenal"
	if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		alat = "papan"
	_akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_akar)
	_akar.add_child(_sentuh)
	_sentuh.tekan.connect(_tekan)
	_papan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_papan.draw.connect(_lukis_papan)
	_akar.add_child(_papan)
	_fps.add_theme_font_override("font", Gaya.sedang)
	_fps.add_theme_font_size_override("font_size", 13)
	_fps.add_theme_color_override("font_color", Gaya.GADING)
	var latar := Gaya.kotak(Gaya.KACA, 13, 10)
	latar.content_margin_top = 4
	latar.content_margin_bottom = 4
	_fps.add_theme_stylebox_override("normal", latar)
	_akar.add_child(_fps)
	_akar.add_child(_hp)
	_hp.minta_tutup.connect(tutup_hp)
	_hp.pengaturan_berubah.connect(_terapkan)
	_buat_pembuka()
	get_viewport().size_changed.connect(_tata)
	_terapkan("volume")
	_terapkan("kepekaan")
	_fps.visible = pilihan.fps
	_tata()
	_ganti_alat(alat, true)

func _buat_pembuka() -> void:
	_pembuka.mouse_filter = Control.MOUSE_FILTER_STOP
	_akar.add_child(_pembuka)
	var latar := ColorRect.new()
	latar.color = Gaya.TINTA
	latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pembuka.add_child(latar)
	_logo.texture = load("res://ui/logo-gelap.svg")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pembuka.add_child(_logo)
	for l: Label in [_ketuk, _bantuan]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", Gaya.sedang)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_pembuka.add_child(l)
	_ketuk.add_theme_font_size_override("font_size", 19)
	_ketuk.add_theme_color_override("font_color", Gaya.GADING)
	_bantuan.add_theme_font_size_override("font_size", 14)
	_bantuan.add_theme_color_override("font_color", Gaya.REDUP)

# ---------- tata letak ----------

func _kepadatan(px: Vector2) -> float:
	if uji_kepadatan > 0.0:
		return uji_kepadatan
	var pendek := minf(px.x, px.y)
	if OS.has_feature("mobile"):
		# Sebagian HP melaporkan kepadatan yang aneh; sisi pendek dijaga antara 320 dan 480 dp untuk HP.
		var dpi := DisplayServer.screen_get_dpi() / 160.0
		return clampf(dpi, pendek / 900.0, pendek / 320.0) if dpi > 0.5 else pendek / 400.0
	if alat == "sentuh":
		return clampf(pendek / 400.0, 0.75, 4.0)
	return clampf(pendek / 720.0, 0.75, 4.0)

func _aman_px(jendela: Vector2) -> Rect2:
	if uji_aman.size.x > 0.0:
		return uji_aman
	var penuh := Rect2(Vector2.ZERO, jendela)
	if not OS.has_feature("mobile"):
		return penuh
	var a := Rect2(DisplayServer.get_display_safe_area())
	a.position -= Vector2(DisplayServer.window_get_position())
	a = penuh.intersection(a)
	return a if a.size.x > jendela.x * 0.5 and a.size.y > jendela.y * 0.5 else penuh

func _tata() -> void:
	var tampak := get_viewport().get_visible_rect().size
	var jendela := Vector2(DisplayServer.window_get_size())
	if jendela.x < 1.0 or DisplayServer.get_name() == "headless":
		jendela = tampak
	var kepadatan := _kepadatan(jendela)
	_s = kepadatan * tampak.x / jendela.x
	scale = Vector2(_s, _s)
	Gaya.sedang.oversampling = kepadatan
	Gaya.tebal.oversampling = kepadatan
	LembarIkon.siapkan(kepadatan)
	_layar = tampak / _s
	var a := _aman_px(jendela)
	var awal := a.position / kepadatan
	var sisa := _layar - a.end / kepadatan
	var kiri_atas := Vector2(maxf(24.0, awal.x + 12.0), maxf(12.0, awal.y + 8.0))
	var kanan_bawah := Vector2(maxf(24.0, sisa.x + 12.0), maxf(16.0, sisa.y + 12.0))
	_aman = Rect2(kiri_atas, _layar - kiri_atas - kanan_bawah)
	_akar.size = _layar
	_papan.size = _layar
	_sentuh.tata(_layar, _aman)
	_hp.tata(_layar, _aman)
	_fps.position = _aman.position
	_papan.queue_redraw()
	if _pembuka == null:
		return
	_pembuka.size = _layar
	var l := minf(_aman.size.x * 0.8, 420.0)
	var t := l * 240.0 / 900.0
	var y := _layar.y * 0.46 - t / 2.0
	_logo.position = Vector2((_layar.x - l) / 2.0, y)
	_logo.size = Vector2(l, t)
	_ketuk.position = Vector2(24.0, _layar.y * 0.46 + t / 2.0 + 20.0)
	_ketuk.size = Vector2(_layar.x - 48.0, 28)
	_bantuan.position = Vector2(24.0, _aman.end.y - 44.0)
	_bantuan.size = Vector2(_layar.x - 48.0, 40)

func _notification(apa: int) -> void:
	match apa:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_kembali()
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_sentuh.lepas()
			_nolkan()

func _kembali() -> void:
	if not mulai:
		get_tree().quit()
	elif not hp_terbuka:
		buka_hp()
	elif _hp.halaman != "utama":
		_hp.buka_halaman("utama")
	else:
		tutup_hp()

# ---------- pembuka dan HP ----------

func mulai_main() -> void:
	if mulai:
		return
	mulai = true
	_pembuka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := create_tween()
	t.tween_property(_pembuka, "modulate:a", 0.0, 0.35)
	t.tween_callback(_pembuka.queue_free)
	t.tween_callback(func() -> void: _pembuka = null)
	if _kendali != null:
		_kendali.aktif = true
	_atur_tetikus()

func buka_hp(halaman := "utama") -> void:
	if not mulai or hp_terbuka or _melaju():
		return
	hp_terbuka = true
	_sentuh.lepas()
	_nolkan()
	if _kendali != null:
		_kendali.aktif = false
		_kendali.buka_hp.emit()
	_hp.pakai_fokus = alat != "sentuh"
	_hp.buka(halaman)
	_tampilkan()

func tutup_hp() -> void:
	if not hp_terbuka:
		return
	hp_terbuka = false
	pilihan.simpan()
	_hp.tutup()
	_nolkan()
	if _kendali != null:
		_kendali.aktif = true
	_tampilkan()

func _melaju() -> bool:
	return _motor and _laju > 3

func _nolkan() -> void:
	_lihat_tetikus = Vector2.ZERO
	if _kendali == null:
		return
	_kendali.arah = Vector2.ZERO
	_kendali.lihat = Vector2.ZERO
	_kendali.lari = false
	_kendali.gas = 0.0
	_kendali.rem = 0.0

func _tampilkan() -> void:
	_sentuh.visible = not hp_terbuka and alat == "sentuh"
	_papan.visible = not hp_terbuka
	_papan.queue_redraw()
	_atur_tetikus()

func _atur_tetikus() -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("mobile"):
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mulai and not hp_terbuka and alat == "papan" else Input.MOUSE_MODE_VISIBLE

func _terapkan(nama: String) -> void:
	if nama in ["volume", "semua"]:
		AudioServer.set_bus_volume_linear(0, pilihan.volume)
	if nama in ["kepekaan", "semua"]:
		_sentuh.kepekaan = pilihan.kepekaan
	if nama in ["fps", "semua"]:
		_fps.visible = pilihan.fps
	if nama in ["mutu", "semua"]:
		_fps_tampil = -1
		mutu_berubah.emit(pilihan.mutu)
	_papan.queue_redraw()

# ---------- kabar dari permainan ----------

func _mode(mode: String) -> void:
	_motor = mode == "motor"
	_sentuh.ubah_mode(_motor)
	_papan.queue_redraw()

func _ubah_ajakan(teks: String) -> void:
	_ajakan = teks
	_sentuh.ubah_ajakan(teks)
	_papan.queue_redraw()

func _ubah_ucapan(nama: String, teks: String) -> void:
	_nama = nama
	_ucapan = teks
	_papan.queue_redraw()

# ---------- masukan ----------

func _ganti_alat(baru: String, paksa := false) -> void:
	if baru == alat and not paksa:
		return
	var tata_ulang := (baru == "sentuh") != (alat == "sentuh")
	alat = baru
	_sentuh.lepas()
	_hp.pakai_fokus = baru != "sentuh"
	if hp_terbuka and baru != "sentuh" and get_viewport().gui_get_focus_owner() == null:
		_hp.fokus_awal()
	if not mulai:
		_tulis_pembuka()
	if tata_ulang and not OS.has_feature("mobile"):
		_tata()
	_tampilkan()

func _tulis_pembuka() -> void:
	var baru := alat
	_ketuk.text = "Ketuk untuk mulai" if baru == "sentuh" else "Tekan Enter untuk mulai" if baru == "papan" else "Tekan A untuk mulai"
	_bantuan.text = "" if baru == "sentuh" else "WASD gerak   ·   Shift lari   ·   Spasi rem   ·   E aksi   ·   H klakson   ·   Tab HP" if baru == "papan" else "Tuas kiri gerak   ·   B lari   ·   RT gas   ·   LT rem   ·   A aksi   ·   X klakson   ·   Start HP"

func _tekan(peran: String) -> void:
	match peran:
		"hp":
			buka_hp()
		"aksi":
			if _kendali != null and _ajakan != "":
				_kendali.aksi.emit()
		"klakson":
			if _kendali != null and _motor:
				_kendali.klakson.emit()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		_ganti_alat("sentuh")
		if not mulai:
			if e.pressed and not e.canceled:
				_jari_mulai = e.index
			elif not e.pressed and e.index == _jari_mulai:
				_jari_mulai = -1
				if not e.canceled:
					mulai_main()
		elif not hp_terbuka:
			_sentuh.sentuh(e.index, e.position / _s if not e.canceled else Vector2(-99, -99), e.pressed and not e.canceled)
	elif e is InputEventScreenDrag:
		if mulai and not hp_terbuka:
			_sentuh.seret(e.index, e.position / _s, e.relative / _s)
	elif e is InputEventMouse:
		_tetikus(e)
	elif e is InputEventKey:
		_papan_ketik(e)
	elif e is InputEventJoypadButton:
		_ganti_alat("gamepad")
		if e.pressed:
			_gamepad(e.button_index)
	elif e is InputEventJoypadMotion and absf(e.axis_value) > 0.4:
		_ganti_alat("gamepad")

func _tetikus(e: InputEventMouse) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if e is InputEventMouseButton:
		if e.pressed:
			_ganti_alat("papan")
		elif not mulai:
			mulai_main()
	elif e is InputEventMouseMotion and alat == "papan" and mulai and not hp_terbuka:
		_lihat_tetikus += Vector2(e.screen_relative.x, -e.screen_relative.y) * PEKA_TETIKUS * pilihan.kepekaan

func _papan_ketik(e: InputEventKey) -> void:
	if e.keycode == KEY_BACK or e.keycode in [KEY_VOLUMEUP, KEY_VOLUMEDOWN, KEY_VOLUMEMUTE]:
		return
	_ganti_alat("papan")
	if not e.pressed or e.echo:
		return
	var k := e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode
	if not mulai:
		if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E]:
			mulai_main()
			get_viewport().set_input_as_handled()
		return
	match k:
		KEY_TAB, KEY_P:
			if hp_terbuka:
				tutup_hp()
			else:
				buka_hp()
			get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			_kembali()
			get_viewport().set_input_as_handled()
		KEY_E:
			if not hp_terbuka:
				_tekan("aksi")
		KEY_H:
			if not hp_terbuka:
				_tekan("klakson")

func _gamepad(tombol: JoyButton) -> void:
	if not mulai:
		mulai_main()
		get_viewport().set_input_as_handled()
	elif tombol == JOY_BUTTON_START:
		if hp_terbuka:
			tutup_hp()
		else:
			buka_hp()
	elif hp_terbuka:
		if tombol == JOY_BUTTON_B:
			_kembali()
			get_viewport().set_input_as_handled()
	elif tombol == JOY_BUTTON_A:
		_tekan("aksi")
	elif tombol == JOY_BUTTON_X:
		_tekan("klakson")

static func _tahan(k: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(k) else 0.0

static func _tuas_pad(x: JoyAxis, y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(0, x), -Input.get_joy_axis(0, y))
	var n := v.length()
	return Vector2.ZERO if n < GAMEPAD_MATI else v / n * minf((n - GAMEPAD_MATI) / (0.95 - GAMEPAD_MATI), 1.0)

func _process(delta: float) -> void:
	if _kendali == null:
		return
	if mulai and not hp_terbuka:
		match alat:
			"sentuh":
				_kendali.arah = _sentuh.arah
				_kendali.lihat += _sentuh.ambil_lihat()
				_kendali.lari = _sentuh.lari
				_kendali.gas = 1.0 if _sentuh.gas else 0.0
				_kendali.rem = 1.0 if _sentuh.rem else 0.0
			"papan":
				var maju := _tahan(KEY_W)
				var mundur := _tahan(KEY_S)
				_kendali.arah = Vector2(_tahan(KEY_D) - _tahan(KEY_A), maju - mundur).limit_length(1.0)
				_kendali.lari = _tahan(KEY_SHIFT) > 0.0
				_kendali.gas = maju if _motor else 0.0
				_kendali.rem = maxf(mundur, _tahan(KEY_SPACE)) if _motor else 0.0
				_kendali.lihat += _lihat_tetikus
				_lihat_tetikus = Vector2.ZERO
			"gamepad":
				_kendali.arah = _tuas_pad(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
				if _motor:
					_kendali.arah.y = 0.0
				var l := _tuas_pad(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
				_kendali.lihat += l * l.length() * LAJU_LIHAT_GAMEPAD * pilihan.kepekaan * delta
				_kendali.lari = Input.is_joy_button_pressed(0, JOY_BUTTON_B)
				_kendali.gas = clampf(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT), 0.0, 1.0) if _motor else 0.0
				_kendali.rem = clampf(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT), 0.0, 1.0) if _motor else 0.0
	if _motor:
		var baru := roundi(_permainan.laju_kmj())
		if baru != _laju:
			var tadi := _melaju()
			_laju = baru
			if _melaju() != tadi:
				_sentuh.ubah_melaju(not tadi)
			_papan.queue_redraw()
	elif _laju != 0:
		_laju = 0
		_sentuh.ubah_melaju(false)
	if hp_terbuka:
		_hp.perbarui()
	_jeda_detik -= delta
	if _jeda_detik <= 0.0:
		_jeda_detik = 1.0
		_tiap_detik()

func _tiap_detik() -> void:
	var f := roundi(Engine.get_frames_per_second())
	if pilihan.fps and f != _fps_tampil:
		_fps_tampil = f
		var mutu := pilihan.mutu.capitalize()
		if _mutu_aktif != "" and _mutu_aktif != pilihan.mutu:
			mutu += " (%s)" % _mutu_aktif
		_fps.text = "%d fps  ·  %s  ·  %s" % [f, _gpu.left(28), mutu]
		_fps.reset_size()
	# Memutar HP 180 derajat memindah lubang kamera tanpa mengubah ukuran layar.
	if OS.has_feature("mobile"):
		var a := _aman_px(Vector2(DisplayServer.window_get_size()))
		if a != _aman_lalu:
			_aman_lalu = a
			_tata()

# ---------- laju, ucapan, petunjuk ----------

func _lukis_papan() -> void:
	var tengah := _layar.x / 2.0
	var bawah := _aman.end.y
	var tulisan: Array = []   # digambar setelah semua bentuk
	var muat := _aman.size.x
	var tegak := _layar.x < _layar.y
	if alat == "sentuh":
		if tegak:
			# Tegak: di atas tuas dan semua tombol.
			bawah = _sentuh.puncak() - 12.0
		else:
			# Pusatkan di ruang kosong antara tuas dan tombol.
			var ki := _sentuh.batas_kiri() + 12.0
			var ka := _sentuh.batas_kanan() - 12.0
			if _motor or _ajakan == "":
				muat = 2.0 * minf(tengah - ki, ka - tengah)
			else:
				muat = 2.0 * minf(tengah - ki, _sentuh.rect_tombol("aksi").position.x - 12.0 - tengah)
			muat = maxf(muat, 240.0)
	if _motor:
		var r := Rect2(tengah - 52.0, bawah - 36.0, 104, 36)
		LembarIkon.kapsul(_papan, r, Gaya.KACA)
		tulisan.append([Gaya.tebal, "%d km/jam" % _laju, r.get_center(), 15, Gaya.GADING])
		bawah = r.position.y - 12.0
	if alat != "sentuh":
		if _ajakan != "":
			var tombol := "E" if alat == "papan" else "A"
			var lt := Gaya.tebal.get_string_size(_ajakan, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			var r := Rect2(tengah - (lt + 60.0) / 2.0, bawah - 44.0, lt + 60.0, 44)
			LembarIkon.kapsul(_papan, r, Gaya.KACA)
			var c := Vector2(r.position.x + 23.0, r.get_center().y)
			LembarIkon.kotak(_papan, Rect2(c - Vector2(14, 14), Vector2(28, 28)), 8.0, Gaya.JINGGA)
			tulisan.append([Gaya.tebal, tombol, c, 15, Gaya.TINTA])
			tulisan.append([Gaya.tebal, _ajakan, Vector2(r.position.x + 44.0 + lt / 2.0, c.y), 16, Gaya.GADING])
			bawah = r.position.y - 12.0
		if not _melaju():
			var t := "Tab" if alat == "papan" else "Start"
			var lt := Gaya.tebal.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var r := Rect2(_aman.end.x - lt - 52.0, _aman.position.y, lt + 52.0, 40)
			LembarIkon.kapsul(_papan, r, Gaya.KACA)
			LembarIkon.ikon(_papan, "hp", Vector2(r.position.x + 21.0, r.get_center().y), Gaya.GADING, 24.0)
			tulisan.append([Gaya.tebal, t, Vector2(r.position.x + 38.0 + lt / 2.0, r.get_center().y), 14, Gaya.GADING])
	if _ucapan != "":
		var u := roundi((17 if alat == "sentuh" else 19) * pilihan.teks)
		var un := roundi(u * 0.82)
		var lebar := minf(muat, (434.0 if alat == "sentuh" else 560.0) * minf(pilihan.teks, 1.4))
		var isi := Gaya.sedang.get_multiline_string_size(_ucapan, HORIZONTAL_ALIGNMENT_LEFT, lebar - 36.0, u)
		var ln := Gaya.tebal.get_string_size(_nama, HORIZONTAL_ALIGNMENT_LEFT, -1, un).x
		lebar = clampf(maxf(isi.x, ln) + 38.0, 200.0, lebar)
		var tn := Gaya.tebal.get_height(un)
		var r := Rect2(tengah - lebar / 2.0, 0, lebar, tn + isi.y + 24.0)
		r.position.y = bawah - r.size.y
		LembarIkon.kotak(_papan, r, 18.0, Color(Gaya.TINTA, 0.84))
		_papan.draw_string(Gaya.tebal, r.position + Vector2(18, 11 + Gaya.tebal.get_ascent(un)), _nama, HORIZONTAL_ALIGNMENT_LEFT, -1, un, Color("ff7a5c"))
		_papan.draw_multiline_string(Gaya.sedang, r.position + Vector2(18, 13 + tn + Gaya.sedang.get_ascent(u)), _ucapan, HORIZONTAL_ALIGNMENT_LEFT, lebar - 36.0, u, -1, Gaya.GADING)
	for t: Array in tulisan:
		Gaya.tulis(_papan, t[0], t[1], t[2], t[3], t[4])
