class_name HpUI
extends Control
## HP dalam game: layar utama, Peta, Pengaturan, Tentang.

signal minta_tutup
signal pengaturan_berubah(nama: String)

const LEBAR := 360.0
const LEBAR_BESAR := 400.0
const TINGGI_BESAR := 680.0
const NAMA_MUTU: Array[String] = ["Otomatis", "Ringan", "Sedang", "Tinggi"]

var halaman := ""
var data := {}
var posisi: Callable          ## -> Vector3
var arah: Callable            ## -> float
var pilihan: Pengaturan
var pakai_fokus := false

var _tirai := Button.new()
var _panel := PanelContainer.new()
var _judul := Label.new()
var _isi := MarginContainer.new()
var _kembali: Button
var _tutup: Button
var _peta: PetaUI
var _tween: Tween
var _tempat := Rect2()
var _tegak := false

func _init(p: Pengaturan) -> void:
	pilihan = p
	visible = false
	theme = Gaya.tema()
	_tirai.focus_mode = FOCUS_NONE
	for n in ["normal", "hover", "pressed"]:
		_tirai.add_theme_stylebox_override(n, Gaya.kotak(Color(Gaya.TINTA, 0.35), 0))
	_tirai.pressed.connect(minta_tutup.emit)
	add_child(_tirai)
	var latar := Gaya.kotak(Gaya.TINTA, 28)
	latar.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", latar)
	add_child(_panel)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 8)
	_panel.add_child(kolom)
	var kepala := HBoxContainer.new()
	kolom.add_child(kepala)
	_kembali = BagianUI.TombolIkon.new("kembali")
	_kembali.pressed.connect(func() -> void: buka_halaman("utama"))
	kepala.add_child(_kembali)
	_judul.size_flags_horizontal = SIZE_EXPAND_FILL
	_judul.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_judul.add_theme_font_override("font", Gaya.tebal)
	_judul.clip_text = true
	kepala.add_child(_judul)
	_tutup = BagianUI.TombolIkon.new("tutup")
	_tutup.pressed.connect(minta_tutup.emit)
	kepala.add_child(_tutup)
	_isi.size_flags_vertical = SIZE_EXPAND_FILL
	kolom.add_child(_isi)

func tata(layar: Vector2, aman: Rect2) -> void:
	size = layar
	_tirai.size = layar
	_tegak = layar.x < layar.y and layar.x < 600.0
	if _tegak:
		# Lembar dari bawah; sisi bawah melewati layar supaya hanya sudut atas yang membulat.
		_tempat = Rect2(0, maxf(aman.position.y + 40.0, 96.0), layar.x, 0)
		_tempat.size.y = layar.y - _tempat.position.y
	else:
		var besar := layar.y >= 560.0
		var u := Vector2(LEBAR_BESAR if besar else LEBAR, minf(aman.size.y + 8.0, TINGGI_BESAR))
		_tempat = Rect2(Vector2(aman.end.x - u.x, aman.position.y - 4.0 + (aman.size.y + 8.0 - u.y) / 2.0), u)
	_panel.position = _tempat.position
	_panel.size = _tempat.size

func buka(awal := "utama") -> void:
	visible = true
	buka_halaman(awal)
	_luncur(true)

func tutup() -> void:
	_luncur(false)

func _luncur(masuk: bool) -> void:
	if _tween:
		_tween.kill()
	var jauh := _tempat.position + (Vector2(0, _tempat.size.y) if _tegak else Vector2(size.x - _tempat.position.x, 0))
	_tween = create_tween().set_parallel()
	if masuk:
		_panel.position = jauh
		_tirai.modulate.a = 0.0
		_tween.tween_property(_panel, "position", _tempat.position, 0.38).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		_tween.tween_property(_tirai, "modulate:a", 1.0, 0.2)
	else:
		_tirai.mouse_filter = MOUSE_FILTER_IGNORE
		_tween.tween_property(_panel, "position", jauh, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.tween_property(_tirai, "modulate:a", 0.0, 0.2)
		_tween.chain().tween_callback(_selesai_tutup)
	if masuk:
		_tirai.mouse_filter = MOUSE_FILTER_STOP

func _selesai_tutup() -> void:
	visible = false
	_kosongkan()
	halaman = ""

func _kosongkan() -> void:
	_peta = null
	for a in _isi.get_children():
		_isi.remove_child(a)
		a.queue_free()

func buka_halaman(nama: String) -> void:
	_kosongkan()
	halaman = nama
	_kembali.visible = nama != "utama"
	_judul.add_theme_stylebox_override("normal", Gaya.kotak(Color.TRANSPARENT, 0, 8))
	_judul.text = {"utama": "Mataram", "peta": "Peta", "setelan": "Pengaturan", "tentang": "Tentang"}[nama]
	_judul.add_theme_font_size_override("font_size", roundi((26 if nama == "utama" else 21) * minf(pilihan.teks, 1.3)))
	theme.default_font_size = roundi(17 * pilihan.teks)
	match nama:
		"utama": _utama()
		"peta": _halaman_peta()
		"setelan": _setelan()
		"tentang": _tentang()
	if pakai_fokus:
		fokus_awal()

## Untuk papan ketik dan gamepad: mulai dari kendali pertama di isi.
func fokus_awal() -> void:
	var calon := _isi.find_children("*", "Control", true, false)
	for c: Control in calon:
		if c.focus_mode == FOCUS_ALL and not (c is ScrollContainer):
			c.grab_focus()
			return
	_tutup.grab_focus()

## Dipanggil berkala selama HP terbuka.
func perbarui() -> void:
	if _peta != null and posisi.is_valid():
		_peta.perbarui(posisi.call(), arah.call())

func _utama() -> void:
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 14)
	_isi.add_child(k)
	var kartu := Button.new()
	kartu.size_flags_vertical = SIZE_EXPAND_FILL
	kartu.custom_minimum_size.y = 96
	kartu.clip_children = CLIP_CHILDREN_AND_DRAW
	for n in ["normal", "hover", "pressed"]:
		kartu.add_theme_stylebox_override(n, Gaya.kotak(Gaya.BARIS, 18))
	kartu.pressed.connect(func() -> void: buka_halaman("peta"))
	k.add_child(kartu)
	_peta = PetaUI.new(data, true)
	kartu.add_child(_peta)
	_peta.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var baris := HBoxContainer.new()
	k.add_child(baris)
	for a: Array in [["peta", "Peta", "peta"], ["setelan", "Pengaturan", "setelan"], ["tentang", "Tentang", "tentang"]]:
		var b := BagianUI.Aplikasi.new(a[0], a[1], a[0] == "peta")
		b.pressed.connect(buka_halaman.bind(a[2]))
		baris.add_child(b)
	perbarui()

func _halaman_peta() -> void:
	var bingkai := Panel.new()
	bingkai.clip_children = CLIP_CHILDREN_AND_DRAW
	bingkai.add_theme_stylebox_override("panel", Gaya.kotak(Gaya.BARIS, 18))
	_isi.add_child(bingkai)
	_peta = PetaUI.new(data)
	bingkai.add_child(_peta)
	_peta.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var t := VBoxContainer.new()
	t.size_flags_horizontal = SIZE_SHRINK_END
	t.size_flags_vertical = SIZE_SHRINK_END
	t.add_theme_constant_override("separation", 2)
	_isi.add_child(t)
	for a: Array in [["pusat", _peta.ke_pemain], ["tambah", _peta.perbesar.bind(1.4)], ["kurang", _peta.perbesar.bind(1.0 / 1.4)]]:
		var b := BagianUI.TombolIkon.new(a[0])
		b.warna = Gaya.TINTA
		b.pressed.connect(a[1])
		t.add_child(b)
	t.visible = not _peta.kosong()
	perbarui()

func _gulir() -> VBoxContainer:
	var g := ScrollContainer.new()
	g.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	g.follow_focus = true
	_isi.add_child(g)
	var k := VBoxContainer.new()
	k.size_flags_horizontal = SIZE_EXPAND_FILL
	k.add_theme_constant_override("separation", 10)
	g.add_child(k)
	return k

## Baris berlatar dengan nama di kiri dan nilai di kanan; mengembalikan [isi, label nilai].
func _kelompok(k: Container, nama: String) -> Array:
	var p := PanelContainer.new()
	var gaya := Gaya.kotak(Gaya.BARIS, 16, 14)
	gaya.content_margin_top = 10
	gaya.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", gaya)
	p.mouse_filter = MOUSE_FILTER_PASS
	k.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	var l := Label.new()
	l.text = nama
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	var n := Label.new()
	n.add_theme_color_override("font_color", Gaya.REDUP)
	h.add_child(n)
	return [v, n, h]

func _setelan() -> void:
	var k := _gulir()
	var m := _kelompok(k, "Mutu gambar")
	var kisi := GridContainer.new()
	kisi.columns = 4 if pilihan.teks < 1.15 else 2
	kisi.add_theme_constant_override("h_separation", 4)
	kisi.add_theme_constant_override("v_separation", 4)
	var jarak := MarginContainer.new()
	jarak.add_theme_constant_override("margin_top", 8)
	jarak.add_theme_constant_override("margin_bottom", 6)
	jarak.add_child(kisi)
	m[0].add_child(jarak)
	var grup := ButtonGroup.new()
	for i in Pengaturan.MUTU.size():
		var b := Button.new()
		b.text = NAMA_MUTU[i]
		b.toggle_mode = true
		b.button_group = grup
		b.button_pressed = pilihan.mutu == Pengaturan.MUTU[i]
		b.custom_minimum_size.y = 48
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.mouse_filter = MOUSE_FILTER_PASS
		b.add_theme_font_size_override("font_size", roundi(14 * pilihan.teks))
		b.add_theme_stylebox_override("normal", Gaya.kotak(Gaya.TEKAN, 12, 4))
		b.add_theme_stylebox_override("hover", Gaya.kotak(Gaya.TEKAN, 12, 4))
		b.add_theme_stylebox_override("pressed", Gaya.kotak(Gaya.GADING, 12, 4))
		b.add_theme_stylebox_override("hover_pressed", Gaya.kotak(Gaya.GADING, 12, 4))
		for n in ["font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(n, Gaya.TINTA)
		b.pressed.connect(func() -> void:
			pilihan.mutu = Pengaturan.MUTU[i]
			_ubah("mutu"))
		kisi.add_child(b)
	_penggeser(k, "Kepekaan kamera", "kepekaan", 0.4, 2.0, 0.1)
	_penggeser(k, "Volume", "volume", 0.0, 1.0, 0.05)
	_penggeser(k, "Ukuran teks", "teks", 1.0, 2.0, 0.1)
	var f := _kelompok(k, "Tampilkan FPS dan GPU")
	var s := BagianUI.Sakelar.new(pilihan.fps)
	s.toggled.connect(func(nyala: bool) -> void:
		pilihan.fps = nyala
		_ubah("fps"))
	f[2].add_child(s)
	var ulang := Button.new()
	ulang.text = "Kembalikan ke awal"
	ulang.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ulang.custom_minimum_size.y = 48
	ulang.mouse_filter = MOUSE_FILTER_PASS
	ulang.pressed.connect(func() -> void:
		pilihan.bawaan()
		_ubah("semua")
		buka_halaman.call_deferred("setelan"))
	k.add_child(ulang)

func _ubah(nama: String) -> void:
	pengaturan_berubah.emit(nama)

func _penggeser(k: Container, nama: String, kunci: String, bawah: float, atas: float, langkah: float) -> void:
	var g := _kelompok(k, nama)
	var s := BagianUI.Penggeser.new(bawah, atas, langkah, pilihan.get(kunci))
	s.name = kunci
	var nilai: Label = g[1]
	nilai.text = "%d%%" % roundi(s.value * 100.0)
	s.value_changed.connect(func(v: float) -> void:
		nilai.text = "%d%%" % roundi(v * 100.0)
		pilihan.set(kunci, v)
		if kunci != "teks":
			_ubah(kunci))
	if kunci == "teks":
		# Tata ulang setelah dilepas, supaya penggeser tidak lari dari bawah jari.
		s.drag_ended.connect(func(_b: bool) -> void: _teks_baru())
		s.gui_input.connect(func(e: InputEvent) -> void:
			if e.is_action_released("ui_left") or e.is_action_released("ui_right"):
				_teks_baru())
	g[0].add_child(s)

func _teks_baru() -> void:
	_ubah("teks")
	_ulang_setelan.call_deferred()

func _ulang_setelan() -> void:
	if halaman != "setelan":
		return
	var g: ScrollContainer = _isi.get_child(0)
	var letak := g.scroll_vertical
	buka_halaman("setelan")
	await get_tree().process_frame
	if halaman == "setelan":
		(_isi.get_child(0) as ScrollContainer).scroll_vertical = letak
		if pakai_fokus:
			(_isi.find_child("teks", true, false) as Control).grab_focus()

func _tentang() -> void:
	var k := _gulir()
	var isi: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://ui/kredit.json"))
	if not (isi is Array):
		isi = []
	k.add_theme_constant_override("separation", 4)
	for b: Dictionary in isi:
		_paragraf(k, b.get("judul", ""), b.get("isi", ""))
	_paragraf(k, "Mesin", "Godot Engine %s\n\n%s" % [Engine.get_version_info()["string"], Engine.get_license_text()])

func _paragraf(k: Container, judul: String, teks: String) -> void:
	if k.get_child_count() > 0:
		var sela := Control.new()
		sela.custom_minimum_size.y = 8
		sela.mouse_filter = MOUSE_FILTER_PASS
		k.add_child(sela)
	for i in 2:
		var l := Label.new()
		l.text = judul if i == 0 else teks
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = MOUSE_FILTER_PASS
		if i == 0:
			l.add_theme_font_override("font", Gaya.tebal)
		else:
			l.add_theme_font_size_override("font_size", roundi(14 * pilihan.teks))
			l.add_theme_color_override("font_color", Color("cfcfd0"))
		k.add_child(l)
