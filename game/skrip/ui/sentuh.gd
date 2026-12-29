class_name KendaliSentuh
extends Control
## Tuas mengambang, geser kamera, dan tombol. Tiap jari memegang satu peran sampai diangkat.

signal tekan(peran: String)

const JARI := 56.0            ## jari-jari tuas
const MATI := 0.12
const LARI_MULAI := 1.4
const LARI_USAI := 1.15
const SERET := 1.8            ## lewat dari ini, tuas ikut terseret
const PEKA := 0.0065          ## radian per dp

var area := Rect2()           ## daerah aman, dalam dp
var motor := false
var melaju := false
var ajakan := ""
var arah := Vector2.ZERO
var lihat := Vector2.ZERO
var gas := false
var rem := false
var lari := false
var kepekaan := 1.0

var _jari := {}               ## indeks jari -> peran
var _tombol := {}             ## peran -> Rect2
var _pusat := Vector2.ZERO
var _ujung := Vector2.ZERO
var _tarik_lari := false
var _kunci_lari := false
var _tuas := Control.new()

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_tuas.mouse_filter = MOUSE_FILTER_IGNORE
	_tuas.draw.connect(_lukis_tuas)
	add_child(_tuas)

func tata(layar: Vector2, aman: Rect2) -> void:
	size = layar
	area = aman
	_letak()

func ubah_mode(naik: bool) -> void:
	motor = naik
	_kunci_lari = false
	for i: int in _jari.keys():
		if _jari[i] != "tuas" and _jari[i] != "lihat":
			_jari.erase(i)
	_letak()

func ubah_ajakan(teks: String) -> void:
	ajakan = teks
	_letak()

func ubah_melaju(ya: bool) -> void:
	melaju = ya
	_letak()

func lepas() -> void:
	_jari.clear()
	arah = Vector2.ZERO
	lihat = Vector2.ZERO
	_tarik_lari = false
	_kunci_lari = false
	_hitung()

func rect_tombol(peran: String) -> Rect2:
	return _tombol.get(peran, Rect2())

func tuas_diam() -> Vector2:
	return Vector2(area.position.x + JARI, area.end.y - JARI)

func batas_kiri() -> float:
	return area.position.x + JARI * 2.0

func batas_kanan() -> float:
	return minf(_tombol["rem"].position.x, area.end.x) if motor else _tombol["lari"].position.x

## Tepi atas kelompok tuas dan tombol bawah.
func puncak() -> float:
	var y := area.end.y - JARI * 2.0
	for nama: String in _tombol:
		if nama != "hp":
			y = minf(y, _tombol[nama].position.y)
	return y

func _letak() -> void:
	_tombol.clear()
	var ka := area.end
	var besar := 64.0
	if motor:
		var g := Rect2(ka - Vector2(76, 76), Vector2(76, 76))
		_tombol["gas"] = g
		_tombol["rem"] = Rect2(g.position.x - 12 - 64, ka.y - 64, 64, 64)
		_tombol["klakson"] = Rect2(g.get_center().x - 26, g.position.y - 12 - 52, 52, 52)
	else:
		_tombol["lari"] = Rect2(ka - Vector2(besar, besar), Vector2(besar, besar))
	if ajakan != "":
		var tinggi := 52.0 if motor else 60.0
		var teks_l := Gaya.tebal.get_string_size(ajakan, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var l := clampf(teks_l + 44.0, 96.0, area.size.x)
		if motor:
			var k: Rect2 = _tombol["klakson"]
			_tombol["aksi"] = Rect2(k.position.x - 12 - l, k.position.y, l, tinggi)
			if k.position.x - 12 - l < batas_kiri() + 8.0:
				_tombol["aksi"] = Rect2(ka.x - l, k.position.y - 12 - tinggi, l, tinggi)
		else:
			var sela := besar if ka.x - l > batas_kiri() + 8.0 else JARI * 2.0
			_tombol["aksi"] = Rect2(ka.x - l, ka.y - sela - 14 - tinggi, l, tinggi)
	if not (motor and melaju):
		_tombol["hp"] = Rect2(ka.x - 48, area.position.y, 48, 48)
	queue_redraw()
	_tuas.queue_redraw()

func _peran_di(p: Vector2) -> String:
	var hasil := ""
	var dekat := INF
	for nama: String in _tombol:
		var r: Rect2 = _tombol[nama]
		var jarak := p.distance_to(p.clamp(r.position, r.end))
		if jarak <= 6.0 and jarak < dekat:
			dekat = jarak
			hasil = nama
	return hasil

func _dipakai(peran: String) -> bool:
	return peran in _jari.values()

## `p` dan `geser` dalam dp.
func sentuh(indeks: int, p: Vector2, turun: bool) -> void:
	if turun:
		var peran := _peran_di(p)
		if peran == "":
			peran = "tuas" if p.x < size.x * 0.45 else "lihat"
			if _dipakai(peran):
				return
			if peran == "tuas":
				var m := Vector2(JARI, JARI)
				_pusat = p.clamp(area.position + m, area.end - m)
				_ujung = p
				_hitung_tuas()
		_jari[indeks] = peran
		if peran == "lari":
			_kunci_lari = not _kunci_lari
		elif peran in ["aksi", "klakson"]:
			tekan.emit(peran)
	elif _jari.has(indeks):
		var peran: String = _jari[indeks]
		_jari.erase(indeks)
		if peran == "tuas":
			arah = Vector2.ZERO
			_tarik_lari = false
			_kunci_lari = false
		elif peran == "hp" and _peran_di(p) == "hp":
			tekan.emit("hp")
	_hitung()

func seret(indeks: int, p: Vector2, geser: Vector2) -> void:
	match _jari.get(indeks, ""):
		"tuas":
			_ujung = p
			_hitung_tuas()
			_hitung()
		"lihat":
			lihat += Vector2(geser.x, -geser.y) * PEKA * kepekaan
		"gas", "rem":
			var baru := _peran_di(p)
			if (baru == "gas" or baru == "rem") and baru != _jari[indeks]:
				_jari[indeks] = baru
				_hitung()

func ambil_lihat() -> Vector2:
	var l := lihat
	lihat = Vector2.ZERO
	return l

func _hitung_tuas() -> void:
	var v := (_ujung - _pusat) / JARI
	var n := v.length()
	if n > SERET:
		_pusat = _ujung - v / n * SERET * JARI
		v = v / n * SERET
		n = SERET
	arah = Vector2.ZERO if n < MATI else Vector2(v.x, -v.y) / n * minf((n - MATI) / (1.0 - MATI), 1.0)
	if motor and absf(arah.y) < absf(arah.x):
		arah.y = 0.0  # sedang membelok; jangan sampai terbaca gas atau rem
	_tarik_lari = not motor and n > (LARI_USAI if _tarik_lari else LARI_MULAI)

func _hitung() -> void:
	gas = _dipakai("gas")
	rem = _dipakai("rem")
	lari = not motor and (_kunci_lari or _tarik_lari)
	queue_redraw()
	_tuas.queue_redraw()

func _draw() -> void:
	# Semua bentuk dulu, lalu semua tulisan, supaya cukup dua perintah gambar.
	for nama: String in _tombol:
		var r: Rect2 = _tombol[nama]
		var c := r.get_center()
		var ditekan := _dipakai(nama)
		match nama:
			"gas":
				LembarIkon.cakram(self, c, 72.0 if ditekan else 76.0, Gaya.GADING if ditekan else Color(Gaya.GADING, 0.88))
			"rem":
				LembarIkon.cakram(self, c, 60.0 if ditekan else 64.0, Gaya.TEKAN if ditekan else Gaya.KACA)
			"aksi":
				LembarIkon.kapsul(self, r.grow(-2.0) if ditekan else r, Gaya.JINGGA)
			"lari":
				LembarIkon.cakram(self, c, 64.0, Gaya.GADING if lari else Gaya.KACA)
				LembarIkon.ikon(self, "lari", c, Gaya.TINTA if lari else Gaya.GADING, 32.0)
			"klakson", "hp":
				LembarIkon.cakram(self, c, r.size.x - (4.0 if ditekan else 0.0), Gaya.TEKAN if ditekan else Gaya.KACA)
				LembarIkon.ikon(self, nama, c, Gaya.GADING)
	if motor:
		Gaya.tulis(self, Gaya.tebal, "Gas", _tombol["gas"].get_center(), 17, Gaya.TINTA)
		Gaya.tulis(self, Gaya.tebal, "Rem", _tombol["rem"].get_center(), 15, Gaya.GADING)
	if ajakan != "":
		Gaya.tulis(self, Gaya.tebal, ajakan, _tombol["aksi"].get_center(), 17, Gaya.TINTA)

func _lukis_tuas() -> void:
	var pakai := _dipakai("tuas")
	var pusat := _pusat if pakai else tuas_diam()
	LembarIkon.cakram(_tuas, pusat, 112.0, Color(Gaya.TINTA, 0.42 if pakai else 0.28))
	LembarIkon.lukis(_tuas, "cincin", Rect2(pusat - Vector2(56, 56), Vector2(112, 112)), Color(Gaya.GADING, 0.95 if lari else 0.5 if pakai else 0.35))
	var geser := ((_ujung - _pusat) / JARI).limit_length(1.0) * 34.0 if pakai else Vector2.ZERO
	LembarIkon.cakram(_tuas, pusat + geser, 48.0, Color(Gaya.GADING, 0.95 if pakai else 0.6))
