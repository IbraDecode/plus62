extends SceneTree
## Pemeriksa batas aset. Keluar 0 = lolos, 1 = ada yang melewati batas, 2 = berkas batas rusak, 3 = pemeriksa terhenti.
## $GODOT --headless --path game --script uji/cek_batas.gd [-- batas=/jalur/lain.json]

const MB := 1000000.0
const KEPALA_CTEX := 52

var _gagal: PackedStringArray = []


func _initialize() -> void:
	quit(3)  # diganti di akhir; bila skrip berhenti di tengah, kode ini yang tersisa
	var jalur := ProjectSettings.globalize_path("res://").path_join("../uji/batas.json").simplify_path()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("batas="):
			jalur = a.trim_prefix("batas=")
	var batas: Variant = JSON.parse_string(FileAccess.get_file_as_string(jalur))
	if not (batas is Dictionary and batas.get("model") is Array and batas.get("tekstur") is Dictionary and batas.get("suara") is Dictionary):
		printerr("GAGAL: berkas batas tidak ada atau rusak: ", jalur)
		quit(2)
		return
	print("Batas: ", jalur)
	_cek_model(batas)
	_cek_tekstur(batas.tekstur)
	_cek_suara(batas.suara)
	for g in _gagal:
		printerr("GAGAL: ", g)
	print("HASIL: ", "LOLOS" if _gagal.is_empty() else "%d MELEWATI BATAS" % _gagal.size())
	quit(0 if _gagal.is_empty() else 1)


# ---------- model ----------

func _cek_model(batas: Dictionary) -> void:
	print("\nMODEL                     segitiga   batas  permukaan")
	var ada: PackedStringArray = []
	for berkas in _daftar("res://model", ["glb"]):
		var nama := berkas.get_file().get_basename()
		ada.append(nama)
		var isi := _isi_glb(berkas)
		if isi.is_empty():
			_gagal.append("%s bukan GLB yang utuh" % berkas)
			continue
		for b: Dictionary in batas.model:
			if nama.match(b.pola):
				print("%-24s %9d %7d  %4d/%d" % [nama, isi.segitiga, b.segitiga, isi.permukaan, b.permukaan])
				if isi.segitiga > b.segitiga:
					_gagal.append("%s: %d segitiga, batas %d" % [nama, isi.segitiga, b.segitiga])
				if isi.permukaan > b.permukaan:
					_gagal.append("%s: %d permukaan (perintah gambar), batas %d" % [nama, isi.permukaan, b.permukaan])
				break
	for nama: String in batas.get("model_boleh_belum_ada", []):
		if not ada.has(nama):
			print("%-24s belum ada, dilewati" % nama)
	if ada.is_empty():
		_gagal.append("tidak ada satu pun GLB di res://model")


## Dibaca langsung dari GLB, jadi tidak bergantung pada impor. Hasil kosong = rusak.
func _isi_glb(jalur: String) -> Dictionary:
	var f := FileAccess.open(jalur, FileAccess.READ)
	if f == null or f.get_length() < 20 or f.get_32() != 0x46546C67:
		return {}
	f.get_32()
	if f.get_32() != f.get_length():
		return {}
	var panjang := f.get_32()
	if f.get_32() != 0x4E4F534A or panjang > f.get_length() - 20:
		return {}
	var g: Variant = JSON.parse_string(f.get_buffer(panjang).get_string_from_utf8())
	if not g is Dictionary:
		return {}
	var segitiga := 0
	var permukaan := 0
	var jala: Array = g.get("meshes", [])
	# Jala yang dipakai beberapa simpul digambar sebanyak simpulnya.
	for simpul: Dictionary in g.get("nodes", []):
		if not simpul.has("mesh"):
			continue
		for p: Dictionary in jala[int(simpul.mesh)].primitives:
			var n := int(g.accessors[int(p.get("indices", p.attributes.POSITION))].count)
			match int(p.get("mode", 4)):
				4: segitiga += n / 3
				5, 6: segitiga += maxi(n - 2, 0)
			permukaan += 1
	return {"segitiga": segitiga, "permukaan": permukaan}


# ---------- tekstur ----------

func _cek_tekstur(batas: Dictionary) -> void:
	print("\nTEKSTUR DI MEMORI (varian Android)   MB")
	var total := 0.0
	var baris: Array[Array] = []
	for impor in _daftar("res://", ["import"]):
		var c := ConfigFile.new()
		if c.load(impor) != OK or c.get_value("remap", "importer", "") != "texture":
			continue
		var sumber := impor.trim_suffix(".import")
		var hasil := _memori_tekstur(c, sumber)
		if hasil.is_empty():
			_gagal.append("%s: ukuran gambar tidak terbaca" % sumber)
			continue
		total += hasil.byte
		baris.append([hasil.byte, sumber, hasil.ket])
		if hasil.byte / MB > batas.satu_mb:
			_gagal.append("%s: %.1f MB di memori, batas satu tekstur %.1f MB" % [sumber, hasil.byte / MB, batas.satu_mb])
		if sumber.begins_with(str(batas.folder_wajib_vram) + "/") and not batas.bebas_vram.has(sumber.get_file().get_basename()):
			if int(c.get_value("params", "compress/mode", 0)) != 2:
				_gagal.append("%s: belum memakai kompresi VRAM (compress/mode=2)" % sumber)
			if not c.get_value("params", "mipmaps/generate", false):
				_gagal.append("%s: mipmap belum dibuat" % sumber)
	for gambar in _daftar(batas.folder_wajib_vram, ["png", "jpg", "webp", "exr", "hdr"]):
		if not FileAccess.file_exists(gambar + ".import"):
			_gagal.append("%s: belum punya berkas impor" % gambar)
	# Peta mentah (tabel warna, cahaya sekitar, tinggi) dimuat apa adanya.
	for mentah in _daftar("res://model", ["bin"]):
		var n := float(FileAccess.get_file_as_bytes(mentah).size())
		total += n
		baris.append([n, mentah, "mentah"])
	baris.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for b in baris.slice(0, 12):
		print("%-34s %6.2f  %s" % [str(b[1]).trim_prefix("res://"), b[0] / MB, b[2]])
	if baris.size() > 12:
		print("... dan %d lainnya" % (baris.size() - 12))
	print("%-34s %6.2f  batas %.1f" % ["TOTAL", total / MB, batas.total_mb])
	if total / MB > batas.total_mb:
		_gagal.append("tekstur total %.1f MB, batas %.1f MB" % [total / MB, batas.total_mb])


func _memori_tekstur(c: ConfigFile, sumber: String) -> Dictionary:
	var mode := int(c.get_value("params", "compress/mode", 0))
	for kunci in ["path.astc", "path.etc2", "path"]:
		var jalur := str(c.get_value("remap", kunci, ""))
		var f := FileAccess.open(jalur, FileAccess.READ) if jalur != "" else null
		if f == null or f.get_length() <= KEPALA_CTEX or f.get_buffer(4).get_string_from_ascii() != "GST2":
			continue
		f.seek(36)
		var data := f.get_32()  # 0 = isi siap pakai GPU; selain itu PNG, WebP, atau Basis
		var lebar := f.get_16()
		var tinggi := f.get_16()
		var mip := f.get_32()
		if data == 0:
			return {"byte": float(f.get_length() - KEPALA_CTEX), "ket": "%dx%d %s" % [lebar, tinggi, kunci.trim_prefix("path.")]}
		return {"byte": _tanpa_kompresi(lebar, tinggi, mip > 0), "ket": "%dx%d tanpa kompresi" % [lebar, tinggi]}
	# Belum diimpor: perkirakan dari gambar sumber dan setelannya.
	var gambar := Image.new()
	if sumber.get_extension() == "svg" or gambar.load(ProjectSettings.globalize_path(sumber)) != OK:
		return {"byte": 0.0, "ket": "SVG belum diimpor"} if sumber.get_extension() == "svg" else {}
	var w := gambar.get_width()
	var h := gambar.get_height()
	var batas_sisi := int(c.get_value("params", "process/size_limit", 0))
	if batas_sisi > 0 and maxi(w, h) > batas_sisi:
		var s := float(batas_sisi) / maxi(w, h)
		w = int(w * s)
		h = int(h * s)
	var pakai_mip: bool = c.get_value("params", "mipmaps/generate", false)
	if mode != 2:
		return {"byte": _tanpa_kompresi(w, h, pakai_mip), "ket": "%dx%d perkiraan, tanpa kompresi" % [w, h]}
	var bit := 8.0 if gambar.detect_alpha() != Image.ALPHA_NONE else 4.0
	if c.get_value("params", "compress/high_quality", false):
		bit = [8.0, 8.0, 128.0 / 36.0, 2.0][clampi(int(c.get_value("params", "compress/high_quality_mode", 0)), 0, 3)]
	return {"byte": w * h * bit / 8.0 * (4.0 / 3.0 if pakai_mip else 1.0), "ket": "%dx%d perkiraan" % [w, h]}


## Dihitung 4 byte per piksel: RGB8 umumnya disimpan GPU sebagai 4 byte.
func _tanpa_kompresi(w: int, h: int, mip: bool) -> float:
	return w * h * 4.0 * (4.0 / 3.0 if mip else 1.0)


# ---------- suara ----------

func _cek_suara(batas: Dictionary) -> void:
	var total := 0.0
	var daftar := _daftar("res://suara", ["wav", "ogg", "mp3"])
	print("\nSUARA: %d berkas" % daftar.size())
	for s in daftar:
		var f := FileAccess.open(s, FileAccess.READ)
		if f == null:
			_gagal.append("%s tidak bisa dibuka" % s)
			continue
		var n := float(f.get_length())
		total += n
		if n / MB > batas.satu_mb:
			_gagal.append("%s: %.2f MB, batas satu suara %.2f MB" % [s, n / MB, batas.satu_mb])
	print("%-34s %6.2f  batas %.1f" % ["TOTAL", total / MB, batas.total_mb])
	if total / MB > batas.total_mb:
		_gagal.append("suara total %.2f MB, batas %.2f MB" % [total / MB, batas.total_mb])


func _daftar(folder: String, akhiran: Array) -> PackedStringArray:
	var hasil: PackedStringArray = []
	var d := DirAccess.open(folder)
	if d == null or (folder != "res://" and FileAccess.file_exists(folder.path_join(".gdignore"))):
		return hasil
	for f in d.get_files():
		if akhiran.has(f.get_extension().to_lower()):
			hasil.append(folder.path_join(f))
	for anak in d.get_directories():
		if not anak.begins_with("."):
			hasil.append_array(_daftar(folder.path_join(anak), akhiran))
	return hasil
