class_name LembarIkon
extends RefCounted
## Satu lembar gambar berisi semua bentuk dan ikon kendali, digambar ulang tepat sesuai kepadatan layar.
## Karena satu tekstur, semua tombol sentuh jadi satu perintah gambar.

const LEBAR := 256
const TINGGI := 256

## Letak tiap bentuk pada lembar, dalam dp.
const LETAK := {
	"d112": Rect2(1, 1, 112, 112), "cincin": Rect2(115, 1, 112, 112),
	"d76": Rect2(1, 115, 76, 76), "d64": Rect2(79, 115, 64, 64), "d48": Rect2(145, 115, 48, 48),
	"d28": Rect2(195, 115, 28, 28), "rata": Rect2(230, 120, 8, 8), "kotak": Rect2(195, 145, 40, 40),
	"lari": Rect2(1, 194, 28, 28), "klakson": Rect2(31, 194, 28, 28), "hp": Rect2(61, 194, 28, 28),
	"peta": Rect2(91, 194, 28, 28), "setelan": Rect2(121, 194, 28, 28), "tentang": Rect2(151, 194, 28, 28),
	"kembali": Rect2(181, 194, 28, 28), "tutup": Rect2(211, 194, 28, 28),
	"tambah": Rect2(1, 224, 28, 28), "kurang": Rect2(31, 224, 28, 28), "pusat": Rect2(61, 224, 28, 28),
	"panah": Rect2(91, 224, 28, 28), "lanjut": Rect2(121, 224, 28, 28),
}

## Ikon buatan sendiri di kisi 28.
const GAMBAR := {
	"lari": "<circle cx='17.5' cy='5' r='2.6' fill='#fff' stroke='none'/><path d='M8 11.5 12.5 9 16.5 11 14 17 18 20 17 25M14 17 11.5 21H6.5M16.5 11 19 14H22.5'/>",
	"klakson": "<path d='M5 11.5H9.5L17 6.5V21.5L9.5 16.5H5ZM20.8 10.8A5 5 0 0 1 20.8 17.2M23.4 8A9 9 0 0 1 23.4 20'/>",
	"hp": "<rect x='8' y='3.5' width='12' height='21' rx='3'/><path d='M12.5 20.5H15.5'/>",
	"peta": "<path d='M4 8 10.5 5 17.5 8 24 5V20L17.5 23 10.5 20 4 23ZM10.5 5V20M17.5 8V23'/>",
	"setelan": "<path d='M4 9H13M19 9H24M4 19H9M15 19H24'/><circle cx='16' cy='9' r='3'/><circle cx='12' cy='19' r='3'/>",
	"tentang": "<circle cx='14' cy='14' r='10'/><path d='M14 13V19.5'/><circle cx='14' cy='9' r='1.4' fill='#fff' stroke='none'/>",
	"kembali": "<path d='M17 6 9 14 17 22'/>",
	"lanjut": "<path d='M11 6 19 14 11 22'/>",
	"tutup": "<path d='M7.5 7.5 20.5 20.5M20.5 7.5 7.5 20.5'/>",
	"tambah": "<path d='M14 6V22M6 14H22'/>",
	"kurang": "<path d='M6 14H22'/>",
	"pusat": "<circle cx='14' cy='14' r='6'/><path d='M14 3.5V8M14 20V24.5M3.5 14H8M20 14H24.5'/>",
	"panah": "<path d='M14 3 22.5 24 14 19.5 5.5 24Z' fill='#fff' stroke='none'/>",
}

static var tekstur: ImageTexture
static var skala := 0.0

static func siapkan(s: float) -> void:
	if tekstur != null and is_equal_approx(s, skala):
		return
	skala = s
	var isi := "<svg xmlns='http://www.w3.org/2000/svg' width='%d' height='%d'>" % [LEBAR, TINGGI]
	for nama: String in LETAK:
		var r: Rect2 = LETAK[nama]
		var c := r.get_center()
		if GAMBAR.has(nama):
			isi += "<g transform='translate(%f %f)' fill='none' stroke='#fff' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'>%s</g>" % [r.position.x, r.position.y, GAMBAR[nama]]
		elif nama == "cincin":
			isi += "<circle cx='%f' cy='%f' r='55' fill='none' stroke='#fff' stroke-width='2'/>" % [c.x, c.y]
		elif nama == "rata":
			isi += "<rect x='%f' y='%f' width='12' height='12' fill='#fff'/>" % [r.position.x - 2, r.position.y - 2]
		elif nama == "kotak":
			isi += "<rect x='%f' y='%f' width='40' height='40' rx='10' fill='#fff'/>" % [r.position.x, r.position.y]
		else:
			isi += "<circle cx='%f' cy='%f' r='%f' fill='#fff'/>" % [c.x, c.y, r.size.x / 2.0]
	var gambar := Image.new()
	if gambar.load_svg_from_string(isi + "</svg>", s) != OK:
		gambar = Image.create(LEBAR, TINGGI, false, Image.FORMAT_RGBA8)
	gambar.fix_alpha_edges()
	if tekstur == null:
		tekstur = ImageTexture.create_from_image(gambar)
	else:
		tekstur.set_image(gambar)

static func _sumber(nama: String) -> Rect2:
	var r: Rect2 = LETAK[nama]
	return Rect2(r.position * skala, r.size * skala)

static func lukis(pada: CanvasItem, nama: String, tujuan: Rect2, warna: Color) -> void:
	pada.draw_texture_rect_region(tekstur, tujuan, _sumber(nama), warna)

static func ikon(pada: CanvasItem, nama: String, tengah: Vector2, warna: Color, ukuran := 28.0) -> void:
	lukis(pada, nama, Rect2(tengah - Vector2.ONE * ukuran / 2.0, Vector2.ONE * ukuran), warna)

static func cakram(pada: CanvasItem, tengah: Vector2, garis_tengah: float, warna: Color) -> void:
	var nama := "d28" if garis_tengah <= 30.0 else "d48" if garis_tengah <= 52.0 else "d64" if garis_tengah <= 68.0 else "d76" if garis_tengah <= 84.0 else "d112"
	lukis(pada, nama, Rect2(tengah - Vector2.ONE * garis_tengah / 2.0, Vector2.ONE * garis_tengah), warna)

## Kapsul dari dua setengah cakram dan satu bidang rata.
static func kapsul(pada: CanvasItem, r: Rect2, warna: Color) -> void:
	_iris(pada, r, warna, "d28" if r.size.y <= 30.0 else "d48" if r.size.y <= 52.0 else "d64", r.size.y / 2.0)

## Kotak bersudut membulat, jari-jari paling besar 20.
static func kotak(pada: CanvasItem, r: Rect2, jari: float, warna: Color) -> void:
	_iris(pada, r, warna, "d48", jari)

static func _iris(pada: CanvasItem, r: Rect2, warna: Color, nama: String, jari: float) -> void:
	var s := _sumber(nama)
	var h := s.size / 2.0
	var j := Vector2(jari, jari)
	var u := r.size - j * 2.0
	for i in 4:
		var sisi := Vector2(i % 2, i >> 1)
		pada.draw_texture_rect_region(tekstur, Rect2(r.position + sisi * (r.size - j), j), Rect2(s.position + sisi * h, h), warna)
	var rata := _sumber("rata")
	if u.x > 0.01:
		pada.draw_texture_rect_region(tekstur, Rect2(r.position.x + jari, r.position.y, u.x, r.size.y), rata, warna)
	if u.y > 0.01:
		pada.draw_texture_rect_region(tekstur, Rect2(r.position.x, r.position.y + jari, jari, u.y), rata, warna)
		pada.draw_texture_rect_region(tekstur, Rect2(r.end.x - jari, r.position.y + jari, jari, u.y), rata, warna)
