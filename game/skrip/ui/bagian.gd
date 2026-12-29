class_name BagianUI
extends RefCounted
## Potongan kecil untuk HP: tombol berikon, sakelar, dan penggeser. Semua digambar dari LembarIkon.

class TombolIkon extends Button:
	var ikon := ""
	var warna := Gaya.BARIS
	var warna_ikon := Gaya.GADING
	func _init(nama: String, ukuran := 48.0) -> void:
		ikon = nama
		custom_minimum_size = Vector2(ukuran, ukuran)
		for n in ["normal", "hover", "pressed"]:
			add_theme_stylebox_override(n, StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", Gaya.garis_fokus(24))
	func _draw() -> void:
		LembarIkon.cakram(self, size / 2.0, minf(size.x, size.y) - 8.0, Gaya.TEKAN if button_pressed or is_pressed() else warna)
		LembarIkon.ikon(self, ikon, size / 2.0, warna_ikon, 24.0)

## Aplikasi di layar utama: ubin dan nama di bawahnya.
class Aplikasi extends Button:
	var ikon := ""
	var nama := ""
	var utama := false
	func _init(gambar: String, judul: String, menonjol := false) -> void:
		ikon = gambar
		nama = judul
		utama = menonjol
		custom_minimum_size = Vector2(96, 92)
		size_flags_horizontal = SIZE_EXPAND_FILL
		for n in ["normal", "hover", "pressed"]:
			add_theme_stylebox_override(n, StyleBoxEmpty.new())
	func _draw() -> void:
		var c := Vector2(size.x / 2.0, 32.0)
		var u := 58.0 if is_pressed() else 62.0
		LembarIkon.kotak(self, Rect2(c - Vector2.ONE * u / 2.0, Vector2.ONE * u), 18.0, Gaya.JINGGA if utama else Gaya.TEKAN)
		LembarIkon.ikon(self, ikon, c, Gaya.TINTA if utama else Gaya.GADING, 32.0)
		Gaya.tulis(self, Gaya.sedang, nama, Vector2(size.x / 2.0, 80.0), mini(get_theme_font_size("font_size"), 19), Gaya.GADING)

class Sakelar extends Button:
	func _init(nyala: bool) -> void:
		toggle_mode = true
		button_pressed = nyala
		custom_minimum_size = Vector2(60, 48)
		size_flags_vertical = SIZE_SHRINK_CENTER
		for n in ["normal", "hover", "pressed", "hover_pressed"]:
			add_theme_stylebox_override(n, StyleBoxEmpty.new())
	func _draw() -> void:
		var r := Rect2(4, size.y / 2.0 - 15.0, 52, 30)
		LembarIkon.kapsul(self, r, Gaya.JINGGA if button_pressed else Color("494c56"))
		LembarIkon.cakram(self, Vector2(r.end.x - 15.0 if button_pressed else r.position.x + 15.0, size.y / 2.0), 25.0, Gaya.GADING)

class Penggeser extends HSlider:
	func _init(bawah: float, atas: float, langkah: float, nilai: float) -> void:
		min_value = bawah
		max_value = atas
		step = langkah
		value = nilai
		scrollable = false
		custom_minimum_size = Vector2(120, 48)
		size_flags_horizontal = SIZE_EXPAND_FILL
		var kosong := ImageTexture.create_from_image(Image.create(26, 26, false, Image.FORMAT_LA8))
		for n in ["grabber", "grabber_highlight", "grabber_disabled"]:
			add_theme_icon_override(n, kosong)
		for n in ["slider", "grabber_area", "grabber_area_highlight"]:
			add_theme_stylebox_override(n, StyleBoxEmpty.new())
		value_changed.connect(func(_v: float) -> void: queue_redraw())
	func _draw() -> void:
		var y := size.y / 2.0
		var x := 13.0 + (size.x - 26.0) * float(ratio)
		LembarIkon.kapsul(self, Rect2(0, y - 3, size.x, 6), Color("494c56"))
		LembarIkon.kapsul(self, Rect2(0, y - 3, x, 6), Gaya.JINGGA)
		LembarIkon.cakram(self, Vector2(x, y), 30.0 if has_focus() and not has_focus(true) else 26.0, Gaya.GADING)
