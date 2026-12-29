class_name Gaya
extends RefCounted
## Warna, huruf, dan tema bersama.

const TINTA := Color("101116")
const GADING := Color("f7f5ed")
const JINGGA := Color("ff512b")
const BARIS := Color("1e2027")
const TEKAN := Color("2c2f38")
const REDUP := Color("a9aab0")
const KACA := Color(0.063, 0.067, 0.086, 0.72)

static var sedang: FontFile = preload("res://ui/huruf/PlusJakartaSans-Medium.ttf")
static var tebal: FontFile = preload("res://ui/huruf/PlusJakartaSans-Bold.ttf")

static func kotak(warna: Color, jari: int, tepi := 0) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = warna
	k.set_corner_radius_all(jari)
	k.corner_detail = 6
	k.content_margin_left = tepi
	k.content_margin_right = tepi
	return k

static func garis_fokus(jari: int) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.draw_center = false
	k.border_color = GADING
	k.set_border_width_all(2)
	k.set_corner_radius_all(jari)
	k.set_expand_margin_all(2)
	return k

static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = sedang
	t.default_font_size = 17
	t.set_color("font_color", "Label", GADING)
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(n, "Button", GADING)
	t.set_stylebox("normal", "Button", kotak(BARIS, 14, 14))
	t.set_stylebox("hover", "Button", kotak(BARIS, 14, 14))
	t.set_stylebox("pressed", "Button", kotak(TEKAN, 14, 14))
	t.set_stylebox("focus", "Button", garis_fokus(14))
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	t.set_stylebox("focus", "ScrollContainer", StyleBoxEmpty.new())
	var geser := kotak(Color(GADING, 0.25), 2)
	geser.content_margin_left = 2
	geser.content_margin_right = 2
	for n in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(n, "VScrollBar", geser)
	t.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	return t

## Tulisan rata tengah pada titik `tengah`.
static func tulis(pada: CanvasItem, huruf: Font, teks: String, tengah: Vector2, ukuran: int, warna: Color) -> void:
	var lebar := huruf.get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran).x
	var y := tengah.y + (huruf.get_ascent(ukuran) - huruf.get_descent(ukuran)) / 2.0
	pada.draw_string(huruf, Vector2(tengah.x - lebar / 2.0, y), teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran, warna)
