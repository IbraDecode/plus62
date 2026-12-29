class_name PetaUI
extends Control
## Denah wilayah dari kotak penghalang dunia. Denah digambar sekali; geser dan perbesar hanya mengubah letaknya.

const BATAS_TINGGI := 8.5     ## penghalang setinggi ini adalah batas dunia, bukan bangunan
const TEMPAT := {"rahmat": "Warung", "kadek": "Bengkel"}

var ringkas := false          ## kartu di layar utama: tanpa geser dan tombol
var pemain := Vector2.ZERO    ## meter, utara ke atas (y negatif)
var hadap := 0.0

var _kotak: Array[Rect2] = []
var _tinggi: PackedFloat32Array = []
var _tanda: Array = []        ## [nama, titik]
var _batas := Rect2()
var _skala := 1.0
var _pusat := Vector2.ZERO
var _denah := Control.new()
var _atas := Control.new()
var _ikut := true

func _init(data: Dictionary, kartu := false) -> void:
	ringkas = kartu
	clip_contents = true
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	mouse_filter = MOUSE_FILTER_IGNORE if kartu else MOUSE_FILTER_STOP
	_baca(data)
	for c: Control in [_denah, _atas]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(c)
	_denah.draw.connect(_lukis_denah)
	_atas.draw.connect(_lukis_atas)
	resized.connect(_tata)

func _baca(data: Dictionary) -> void:
	var kol: Variant = data.get("kol")
	if kol is Array:
		for k: Variant in kol:
			if not (k is Array) or k.size() < 6:
				continue
			var r := Rect2(minf(k[0], k[3]), -maxf(k[1], k[4]), absf(k[3] - k[0]), absf(k[4] - k[1]))
			var tinggi := absf(k[5] - k[2])
			if tinggi >= BATAS_TINGGI or r.get_area() < 0.3:
				continue
			_batas = r if _kotak.is_empty() else _batas.merge(r)
			_kotak.append(r)
			_tinggi.append(tinggi)
	var benda: Variant = data.get("benda")
	if benda is Array:
		for b: Variant in benda:
			if b is Dictionary and b.get("jenis") == "orang" and TEMPAT.has(b.get("siapa")):
				_tanda.append([TEMPAT[b["siapa"]], Vector2(b.get("x", 0.0), -float(b.get("y", 0.0)))])

func kosong() -> bool:
	return _kotak.is_empty()

func perbarui(p: Vector3, arah: float) -> void:
	pemain = Vector2(p.x, p.z)
	hadap = arah
	if _ikut and not ringkas:
		_pusat = pemain
	_letakkan()

func perbesar(kali: float) -> void:
	_skala = clampf(_skala * kali, _skala_pas() * 0.8, 24.0)
	_letakkan()

func ke_pemain() -> void:
	_ikut = true
	_pusat = pemain
	_letakkan()

func _skala_pas() -> float:
	if kosong() or size.x < 1.0:
		return 1.0
	return maxf(minf(size.x / (_batas.size.x + 8.0), size.y / (_batas.size.y + 8.0)), 0.05)

func _tata() -> void:
	_skala = 4.0
	if ringkas:
		_skala = maxf(size.x / (_batas.size.x + 4.0), minf(size.y / (_batas.size.y + 4.0), 3.0)) if not kosong() else 1.0
	_pusat = pemain
	_letakkan()

func _letakkan() -> void:
	var c := _pusat
	if not kosong():
		var setengah := size / 2.0 / _skala
		for i in 2:
			var bawah := _batas.position[i] - 4.0 + setengah[i]
			var atas := _batas.end[i] + 4.0 - setengah[i]
			c[i] = clampf(_pusat[i], bawah, atas) if bawah < atas else (bawah + atas) / 2.0
	_pusat = c
	_denah.scale = Vector2.ONE * _skala
	# Ukuran dan letaknya harus menutup seluruh denah; kalau tidak, Godot melewatkannya saat asalnya di luar layar.
	_denah.size = _batas.size
	_denah.position = size / 2.0 + (_batas.position - c) * _skala
	_atas.size = size
	_atas.queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_ikut = false
		_pusat -= e.relative / _skala
		_letakkan()
		accept_event()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		perbesar(1.25 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8)
		accept_event()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Gaya.BARIS)
	if kosong():
		Gaya.tulis(self, Gaya.sedang, "Peta wilayah ini belum ada.", size / 2.0, 15, Gaya.REDUP)

func _lukis_denah() -> void:
	for i in _kotak.size():
		_denah.draw_rect(Rect2(_kotak[i].position - _batas.position, _kotak[i].size), Color("7d7f86") if _tinggi[i] > 2.5 else Color("4b4e58"))

func _lukis_atas() -> void:
	if kosong():
		return
	var asal := size / 2.0 - _pusat * _skala
	for t: Array in _tanda:
		var p: Vector2 = asal + t[1] * _skala
		LembarIkon.cakram(_atas, p, 14.0, Gaya.TINTA)
		LembarIkon.cakram(_atas, p, 9.0, Gaya.GADING)
		if not ringkas:
			var l := Gaya.tebal.get_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 16.0
			var c := p + Vector2(0, -23.0 if p.y > 40.0 else 23.0)
			if Rect2(Vector2.ZERO, size).has_point(p):
				c.x = clampf(c.x, l / 2.0 + 4.0, size.x - l / 2.0 - 4.0)
			LembarIkon.kapsul(_atas, Rect2(c.x - l / 2.0, c.y - 12.0, l, 24), Gaya.TINTA)
			Gaya.tulis(_atas, Gaya.tebal, t[0], c, 13, Gaya.GADING)
	var q := asal + pemain * _skala
	LembarIkon.cakram(_atas, q, 30.0, Gaya.TINTA)
	_atas.draw_set_transform(q, PI - hadap)
	LembarIkon.ikon(_atas, "panah", Vector2(0, -1), Gaya.JINGGA, 22.0)
	_atas.draw_set_transform(Vector2.ZERO)
