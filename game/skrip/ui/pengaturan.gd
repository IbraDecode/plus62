class_name Pengaturan
extends RefCounted
## Pilihan pemain, disimpan di user://pengaturan.cfg. Isi berkas yang rusak kembali ke bawaan.

const MUTU: Array[String] = ["otomatis", "ringan", "sedang", "tinggi"]

static var berkas := "user://pengaturan.cfg"

var mutu := "otomatis"
var kepekaan := 1.0   ## 0,4..2
var volume := 0.8     ## 0..1
var teks := 1.0       ## 1..2
var fps := true

func muat() -> void:
	var c := ConfigFile.new()
	if c.load(berkas) != OK:
		return
	var m := str(c.get_value("tampilan", "mutu", mutu))
	mutu = m if m in MUTU else "otomatis"
	teks = _angka(c.get_value("tampilan", "teks", teks), teks, 1.0, 2.0)
	fps = c.get_value("tampilan", "fps", fps) == true
	kepekaan = _angka(c.get_value("kamera", "kepekaan", kepekaan), kepekaan, 0.4, 2.0)
	volume = _angka(c.get_value("suara", "volume", volume), volume, 0.0, 1.0)

func simpan() -> void:
	var c := ConfigFile.new()
	c.set_value("umum", "versi", 1)
	c.set_value("tampilan", "mutu", mutu)
	c.set_value("tampilan", "teks", teks)
	c.set_value("tampilan", "fps", fps)
	c.set_value("kamera", "kepekaan", kepekaan)
	c.set_value("suara", "volume", volume)
	if c.save(berkas) != OK:
		push_warning("Pengaturan belum tersimpan.")

func bawaan() -> void:
	mutu = "otomatis"
	kepekaan = 1.0
	volume = 0.8
	teks = 1.0
	fps = true

static func _angka(nilai: Variant, cadangan: float, bawah: float, atas: float) -> float:
	if not (nilai is float or nilai is int) or not is_finite(nilai):
		return cadangan
	return clampf(nilai, bawah, atas)
