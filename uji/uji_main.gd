extends SceneTree
## Uji permainan tanpa layar. Jalankan: $GODOT --headless --fixed-fps 60 --path game --script uji/uji_main.gd

var g: Node3D
var k: RefCounted
var d: Node3D
var salah := 0
var jumlah := 0
var ucap: Array = []
var ajak := ""
var mode_masuk: Array = []
var bentur: Array = []
var pijak := 0

func _initialize() -> void:
	_mulai.call_deferred()

func cek(nama: String, ya: bool, rinci: Variant = "") -> void:
	jumlah += 1
	if not ya:
		salah += 1
	print("%s  %s  %s" % ["LULUS" if ya else "GAGAL", nama, rinci])

func tunggu(detik: float) -> void:
	for i in roundi(detik * 60.0):
		await physics_frame

func netral() -> void:
	k.arah = Vector2.ZERO
	k.gas = 0.0
	k.rem = 0.0
	k.lari = false

func taruh(p: Vector3, hadap: float) -> void:
	netral()
	g._ke_jalan()
	g._pemain.letakkan(p, hadap)
	g._kam.langsung(p, hadap + PI, false)

func tunggang(p: Vector3, arah: float) -> void:
	netral()
	g.muat({"versi": 1, "mode": "motor", "pemain": [p.x, p.y, p.z], "arah": arah, "motor": [p.x, p.y, p.z], "arah_motor": arah})

func _mulai() -> void:
	d = load(get_script().resource_path.get_base_dir() + "/uji_main_dunia.gd").new()
	root.add_child(d)
	k = load("res://skrip/kendali.gd").new()
	g = load("res://skrip/main/permainan.gd").new()
	root.add_child(g)
	g.ucapan.connect(func(n: String, t: String) -> void: ucap.append([n, t]))
	g.ajakan_berubah.connect(func(t: String) -> void: ajak = t)
	g.mode_berubah.connect(func(m: String) -> void: mode_masuk.append(m))
	g.benturan.connect(func(x: float) -> void: bentur.append(x))
	g.langkah.connect(func(_l: bool) -> void: pijak += 1)
	var t0 := Time.get_ticks_msec()
	g.siapkan(d, k)
	print("memuat %d ms" % (Time.get_ticks_msec() - t0))
	cek("bahan dan bayangan dipasang", d.bahan == 9 and d.bayangan == 9, [d.bahan, d.bayangan])
	await tunggu(0.5)
	await _jalan()
	await _undakan()
	await _dinding()
	await _kamera()
	await _obrolan()
	await _warga()
	await _naik_turun()
	await _setir()
	await _tabrak()
	await _simpan()
	await _acak()
	print("HASIL %d/%d lulus" % [jumlah - salah, jumlah])
	quit(1 if salah > 0 else 0)

func _jalan() -> void:
	taruh(Vector3(20, 0, 20), PI)
	k.arah = Vector2(0, 1)
	await tunggu(1.5)
	pijak = 0
	var a: Vector3 = g.posisi_pemain()
	await tunggu(2.0)
	var v: float = a.distance_to(g.posisi_pemain()) / 2.0
	cek("laju jalan 1,5", absf(v - 1.5) < 0.05, v)
	cek("maju menjauhi kamera", g.posisi_pemain().z < a.z - 2.0)
	cek("bunyi langkah saat jalan", pijak >= 3 and pijak <= 6, pijak)
	k.lari = true
	await tunggu(1.5)
	a = g.posisi_pemain()
	pijak = 0
	await tunggu(2.0)
	v = a.distance_to(g.posisi_pemain()) / 2.0
	cek("laju lari 3,6", absf(v - 3.6) < 0.1, v)
	cek("bunyi langkah saat lari", pijak >= 6 and pijak <= 10, pijak)
	cek("laju_kmj", absf(g.laju_kmj() - v * 3.6) < 0.5, g.laju_kmj())
	netral()
	await tunggu(1.0)
	cek("berhenti", g.laju_kmj() < 0.01)
	k.arah = Vector2(1, 0)
	await tunggu(1.0)
	var h: Vector3 = g._pemain.global_basis.z
	cek("kanan tuas = kanan kamera", h.dot(g.kamera.global_basis.x) > 0.9, h)
	netral()
	# Kaki tidak meluncur: telapak yang menapak harus hampir diam terhadap tanah.
	for lari: bool in [false, true]:
		taruh(Vector3(20, 0, 60), PI)
		k.arah = Vector2(0, 1)
		k.lari = lari
		await tunggu(2.0)
		var rangka: Skeleton3D = g._pemain.tokoh.find_children("*", "Skeleton3D", true, false)[0]
		var tulang := rangka.find_bone("ball_l")
		# Diukur sebagai pergeseran bersih per pijakan. Selisih tiap bingkai tidak dipakai, karena
		# animasi maju per gambar dan badan per langkah fisika sehingga getarannya ikut terjumlah.
		var geser := 0.0
		var n := 0
		var awal := Vector3.INF
		var akhir := Vector3.INF
		var lama_pijak := 0
		var pijakan := 0
		for i in 240:
			await physics_frame
			var p: Vector3 = g._pemain.global_transform * rangka.get_bone_global_pose(tulang).origin
			if p.y < 0.03:
				if not awal.is_finite():
					awal = p
					lama_pijak = 0
				akhir = p
				lama_pijak += 1
			elif awal.is_finite():
				if lama_pijak > 4:
					geser += Vector2(akhir.x - awal.x, akhir.z - awal.z).length()
					n += lama_pijak - 1
					pijakan += 1
				awal = Vector3.INF
		var rata := geser * 60.0 / maxf(n, 1)
		cek("telapak tidak meluncur, lari=%s" % lari, pijakan >= 2 and rata < (0.6 if lari else 0.2), "geser %.2f m/s, %.1f cm per pijakan, %d pijakan" % [rata, geser * 100.0 / maxf(pijakan, 1), pijakan])
	netral()

func _undakan() -> void:
	taruh(Vector3(-4, 0, 2), PI)
	k.arah = Vector2(0, 1)
	var loncat := 0.0
	var y := 0.0
	for i in 110:
		await physics_frame
		loncat = maxf(loncat, absf(g.posisi_pemain().y - y))
		y = g.posisi_pemain().y
	cek("naik teras 0,32 m", absf(y - 0.32) < 0.01, y)
	cek("naiknya halus", loncat < 0.09, loncat)
	k.arah = Vector2(0, -1)
	await tunggu(3.0)
	cek("turun teras", absf(g.posisi_pemain().y) < 0.01, g.posisi_pemain())
	netral()

func _dinding() -> void:
	for sudut: float in [0.0, 0.5, -0.9]:
		taruh(Vector3(0, 0, 6), sudut)
		k.arah = Vector2(0, 1)
		k.lari = true
		await tunggu(1.2)
		cek("lari tidak menembus dinding %.1f" % sudut, g.posisi_pemain().z < 7.71, g.posisi_pemain())
	netral()
	taruh(Vector3(3, 0, 6), PI)
	k.arah = Vector2(0, 1)
	await tunggu(2.0)
	cek("benda 0,5 m tidak dinaiki", g.posisi_pemain().y < 0.01 and not (absf(g.posisi_pemain().x - 3.0) < 0.6 and absf(g.posisi_pemain().z - 4.0) < 0.6), g.posisi_pemain())
	taruh(Vector3(0, 0, 7), 0.0)
	k.arah = Vector2(0, 1)
	await tunggu(1.5)
	cek("kaki berhenti saat terhalang", g.laju_kmj() < 1.5, g.laju_kmj())
	netral()

func _kamera() -> void:
	# Pemain membelakangi tembok selatan dari dekat; kamera ada di sisi yang sama dengan pemain.
	taruh(Vector3(0, 0, 7.4), PI)
	var tembus := 0
	var datar := true
	for i in 360:
		k.lihat = Vector2(TAU / 240.0, 0.01 * sin(i * 0.1))
		await process_frame
		var p: Vector3 = g.kamera.global_position
		if p.z > 7.85 and absf(p.x) < 5.0 and p.y < 2.0:
			tembus += 1
		datar = datar and absf(g.kamera.global_basis.x.y) < 0.0001
	cek("kamera tidak menembus dinding", tembus == 0, tembus)
	cek("cakrawala datar", datar)
	taruh(Vector3(20, 0, 20), 0.0)
	await tunggu(2.0)
	var a: float = g._kam.putar
	k.lihat = Vector2(0.5, 0)
	await tunggu(0.1)
	cek("geser kanan memutar ke kanan", absf(angle_difference(a, g._kam.putar) + 0.5) < 0.01)
	for r: Array in [[2.23, 45.0], [1.33, 50.0], [1.78, 55.0], [0.45, 65.0]]:
		g._kam.atur_layar(r[0], false)
		cek("bidang pandang rasio %.2f" % r[0], g.kamera.fov == r[1], g.kamera.fov)
	g._kam.atur_layar(1.78, false)

func _obrolan() -> void:
	taruh(Vector3(-5, 0.32, -0.2), PI)
	await tunggu(0.3)
	cek("ajakan ngobrol", ajak == "Ngobrol dengan Pak Rahmat", ajak)
	ucap.clear()
	k.aksi.emit()
	await tunggu(0.2)
	cek("ucapan muncul", ucap.size() == 1 and ucap[0][0] == "Pak Rahmat" and ucap[0][1] != "", ucap)
	k.aksi.emit()
	await tunggu(0.2)
	cek("kalimat berganti", ucap.size() == 2 and ucap[1][1] != ucap[0][1])
	await tunggu(15.0)
	cek("ucapan tertutup sendiri", ucap.back() == ["", ""], ucap.back())
	var dulu: String = ucap[0][1]
	ucap.clear()
	k.aksi.emit()
	await tunggu(0.2)
	cek("obrolan berikutnya berbeda", ucap[0][1] != dulu, ucap[0][1])
	k.arah = Vector2(0, -1)
	k.lari = true
	await tunggu(2.0)
	cek("ditinggal pergi menutup ucapan", ucap.back() == ["", ""])
	netral()
	await tunggu(0.3)
	cek("ajakan hilang saat jauh", ajak == "", ajak)
	var isi: Dictionary = load("res://skrip/main/obrolan.gd").ISI
	var terpanjang := 0
	var larangan := false
	for siapa: String in isi:
		for obrolan: Array in isi[siapa]:
			for kalimat: String in obrolan:
				terpanjang = maxi(terpanjang, kalimat.length())
				for kata: String in ["harus", "segera", "misi", "gagal"]:
					larangan = larangan or kalimat.to_lower().contains(kata)
	cek("kalimat paling panjang 80 huruf, tanpa kata larangan", terpanjang <= 80 and not larangan, terpanjang)

func _warga() -> void:
	var w: Node3D = g._warga.filter(func(x: Node) -> bool: return x.siapa == "warga1")[0]
	taruh(Vector3(20, 0, 20), 0.0)
	await tunggu(1.0)
	var a := w.position
	await tunggu(2.0)
	cek("warga berjalan", w.position.distance_to(a) > 1.0, w.position.distance_to(a))
	# Berdiri di depannya.
	var maju := Vector3(sin(w.rotation.y), 0, cos(w.rotation.y))
	taruh(w.position + maju * 2.0, 0.0)
	await tunggu(2.5)
	a = w.position
	await tunggu(1.0)
	cek("warga berhenti bila dihalangi", w.position.distance_to(a) < 0.01 and a.distance_to(g.posisi_pemain()) > 0.5, a.distance_to(g.posisi_pemain()))
	taruh(Vector3(20, 0, 20), 0.0)
	var terjauh := 0.0
	var arah_z := false
	for i in 40 * 60:
		await physics_frame
		terjauh = maxf(terjauh, w.position.x)
		arah_z = arah_z or w.position.z > 13.5
	cek("warga menempuh jalur dan berbalik", terjauh > -4.4 and arah_z and w.position.is_finite(), w.position)

	var tiang: Node3D = g._warga.filter(func(x: Node) -> bool: return x.siapa == "warga2")[0]
	var jarak := INF
	for i in 25 * 60:
		await physics_frame
		jarak = minf(jarak, Vector2(tiang.position.x - 30, tiang.position.z - 10).length())
	cek("warga memutari tiang di jalurnya", jarak > 0.35 and jarak < 1.5, jarak)

func _naik_turun() -> void:
	g._ke_jalan()
	g._motor.letakkan(Vector3(6, 0, 0), PI / 2)
	taruh(Vector3(4.9, 0, -0.4), 0.0)
	await tunggu(0.3)
	cek("ajakan naik motor", ajak == "Naik motor", ajak)
	mode_masuk.clear()
	k.aksi.emit()
	var loncat := 0.0
	var dulu: Vector3 = g._pemain.tokoh.global_position
	for i in 130:
		await physics_frame
		loncat = maxf(loncat, dulu.distance_to(g._pemain.tokoh.global_position))
		dulu = g._pemain.tokoh.global_position
	cek("naik motor", g.mode == "motor" and mode_masuk == ["motor"] and g._tahap == 3, [g.mode, mode_masuk])
	cek("perpindahan naik halus", loncat < 0.06, loncat)
	cek("duduk tepat di akar motor", g._pemain.tokoh.global_position.distance_to(g._motor.global_position) < 0.001)
	var rangka: Skeleton3D = g._pemain.tokoh.find_children("*", "Skeleton3D", true, false)[0]
	await _tangan(rangka, "berhenti")
	cek("standar terlipat", g._motor._standar.rotation.z < -1.3)
	cek("ajakan turun", ajak == "Turun", ajak)
	k.gas = 1.0
	await tunggu(1.0)
	cek("ajakan turun hilang saat melaju", ajak == "", ajak)
	k.aksi.emit()
	await tunggu(0.2)
	cek("tidak turun saat melaju", g.mode == "motor")
	netral()
	k.rem = 1.0
	await tunggu(2.0)
	netral()
	await tunggu(0.2)
	var m: Vector3 = g._motor.global_position
	k.aksi.emit()
	await tunggu(1.5)
	cek("turun dari motor", g.mode == "jalan" and g._tahap == 0, g.mode)
	cek("motor tetap di tempat, standar turun", g._motor.global_position.distance_to(m) < 0.001 and absf(g._motor._standar.rotation.z) < 0.01)
	cek("berdiri di samping motor", g.posisi_pemain().distance_to(m) < 1.2 and g.posisi_pemain().distance_to(m) > 0.5, g.posisi_pemain() - m)
	# Sisi kiri rapat tembok: turun di kanan.
	tunggang(Vector3(0, 0, 7.4), PI)
	await tunggu(0.3)
	k.aksi.emit()
	await tunggu(1.2)
	cek("turun mencari sisi kosong", g.mode == "jalan" and g.posisi_pemain().z < 7.2, g.posisi_pemain())

## Pangkal jari tengah harus berada di gagang yang ikut berputar bersama setang.
func _tangan(rangka: Skeleton3D, saat: String) -> void:
	await process_frame
	var m: Node3D = g._motor.miring
	for sisi: Array in [["l", -0.275], ["r", 0.275]]:
		var jari: Vector3 = m.global_transform.affine_inverse() * (rangka.global_transform * rangka.get_bone_global_pose(rangka.find_bone("middle_01_" + sisi[0])).origin)
		var gagang: Vector3 = g._motor._s.transform * (Vector3(0.81, 0.99, sisi[1]) - Vector3(1.222, 0.25, 0))
		cek("tangan %s di gagang, %s" % [sisi[0], saat], jari.distance_to(gagang) < 0.045, "%.3f m" % jari.distance_to(gagang))

func _tinggi_kaki() -> float:
	var rangka: Skeleton3D = g._pemain.tokoh._rangka()
	return rangka.get_bone_global_pose(rangka.find_bone("foot_l")).origin.y

func _setir() -> void:
	tunggang(Vector3(60, 0, 100), PI / 2)
	k.gas = 1.0
	await tunggu(3.0)
	var v3: float = g.laju_kmj()
	await tunggu(12.0)
	cek("gas halus sampai sekitar 55 km/jam", v3 > 20 and v3 < 40 and g.laju_kmj() > 50 and g.laju_kmj() < 57, [v3, g.laju_kmj()])
	netral()
	k.rem = 1.0
	var a: Vector3 = g.posisi_pemain()
	var t := 0.0
	while g.laju_kmj() > 0.1 and t < 6.0:
		await physics_frame
		t += 1.0 / 60.0
	cek("mengerem", t < 3.5 and t > 1.5, "%.2f s, %.1f m" % [t, a.distance_to(g.posisi_pemain())])
	a = g.posisi_pemain()
	await tunggu(1.0)
	cek("rem ditahan tidak langsung mundur", a.distance_to(g.posisi_pemain()) < 0.02)
	k.rem = 0.0
	await tunggu(0.3)
	k.rem = 1.0
	await tunggu(2.0)
	cek("mundur dengan kaki", g._motor.laju < -1.0 and g._motor.laju > -1.4 and g._pemain.tokoh.kini == "naik_kaki", g._motor.laju)
	netral()
	await tunggu(1.0)
	for belok: float in [1.0, -1.0]:
		tunggang(Vector3(60, 0, 60), PI / 2)
		k.gas = 0.35
		await tunggu(3.0)
		var h: float = g._motor.arah
		k.arah = Vector2(belok, 0)
		await tunggu(0.8)
		var kiri: float = angle_difference(h, g._motor.arah)
		cek("belok %s" % ("kanan" if belok > 0 else "kiri"), signf(kiri) == -belok and absf(kiri) > 0.2, kiri)
		cek("badan miring ke dalam", signf(g._motor.miring.rotation.x) == belok and absf(g._motor.miring.rotation.x) < 0.42, rad_to_deg(g._motor.miring.rotation.x))
		await _tangan(g._pemain.tokoh._rangka(), "belok")
		cek("duduk dengan kaki di dek saat melaju", g._pemain.tokoh.kini == "naik" and _tinggi_kaki() > 0.3, _tinggi_kaki())
		cek("setang ikut", signf(g._motor.setang) == -belok)
	# Setang mengecil saat kencang.
	var pelan: float = absf(g._motor.setang)
	tunggang(Vector3(60, 0, 150), PI / 2)
	k.gas = 1.0
	await tunggu(9.0)
	k.arah = Vector2(1, 0)
	await tunggu(1.0)
	cek("setang mengecil saat kencang", absf(g._motor.setang) < 0.1 and absf(g._motor.setang) < pelan, [pelan, g._motor.setang])
	# Papan ketik: arah.y sebagai gas dan rem; kamera kembali ke belakang.
	tunggang(Vector3(60, 0, 60), PI / 2)
	g._kam.putar += 1.2
	k.arah = Vector2(0, 1)
	await tunggu(5.0)
	cek("arah.y sebagai gas", g.laju_kmj() > 30, g.laju_kmj())
	cek("kamera kembali ke belakang motor", absf(angle_difference(g._kam.putar, g._motor.arah - PI / 2)) < 0.1)
	k.arah = Vector2(0, -1)
	await tunggu(4.0)
	cek("arah.y sebagai rem", g.laju_kmj() < 0.1, g.laju_kmj())
	netral()

func _tabrak() -> void:
	bentur.clear()
	tunggang(Vector3(6, 0, 10), PI / 2)
	g._motor.letakkan(Vector3(6, 0, -10), PI / 2)
	k.gas = 1.0
	await tunggu(9.0)
	var p: Vector3 = g.posisi_pemain()
	cek("tabrakan depan berhenti, tidak tembus", p.is_finite() and p.z > -59.0 and p.z < -55.0 and g.laju_kmj() < 3.0, [p, g.laju_kmj()])
	cek("sinyal benturan", bentur.size() >= 1 and bentur[0] > 0.3 and bentur.size() < 4, bentur)
	netral()
	k.rem = 1.0
	await tunggu(2.5)
	cek("bisa mundur dari dinding", g.posisi_pemain().z > p.z + 1.0, g.posisi_pemain().z - p.z)
	tunggang(Vector3(-6, 0, -56), 0.5)
	k.gas = 0.6
	await tunggu(4.0)
	p = g.posisi_pemain()
	cek("menyerempet: tetap melaju menyusur dinding", p.z > -59.9 and g.laju_kmj() > 5.0 and p.x > 0.0, [p, g.laju_kmj()])
	netral()
	k.gas = 0.4
	k.arah = Vector2(-1, 0)
	await tunggu(3.0)
	cek("belok ke dinding tidak tembus", g._motor.global_position.z > -59.95 and (g._motor.global_transform * Vector3(1.25, 0, 0)).z > -60.0, g.posisi_pemain())
	netral()

func _simpan() -> void:
	tunggang(Vector3(30, 0, 30), 0.7)
	await tunggu(0.2)
	var s: Dictionary = JSON.parse_string(JSON.stringify(g.simpan()))
	taruh(Vector3(-20, 0, 20), 1.0)
	await tunggu(0.2)
	g.muat(s)
	await tunggu(0.2)
	cek("muat mode motor", g.mode == "motor" and g.posisi_pemain().distance_to(Vector3(30, 0, 30)) < 0.05 and absf(g._motor.arah - 0.7) < 0.01, g.simpan())
	taruh(Vector3(-5, 0.32, -0.3), 2.0)
	await tunggu(0.2)
	s = JSON.parse_string(JSON.stringify(g.simpan()))
	taruh(Vector3(50, 0, 50), 0.0)
	g.muat(s)
	await tunggu(0.2)
	cek("muat mode jalan di teras", g.mode == "jalan" and g.posisi_pemain().distance_to(Vector3(-5, 0.32, -0.3)) < 0.05 and absf(g.arah_pemain() - 2.0) < 0.01, g.simpan())
	var a: Vector3 = g.posisi_pemain()
	for rusak: Dictionary in [{}, {"versi": "x"}, {"versi": 99, "pemain": [1, 2, 3]}, {"versi": 1}, {"versi": 1, "pemain": "abc", "motor": [1], "mode": 5, "arah": []},
			{"versi": 1, "pemain": [NAN, 0, 0], "motor": [INF, 0, 0], "mode": "motor"}, {"versi": 1, "pemain": [9e9, 0, 0]}, {"versi": 1, "pemain": [0, 0, 8], "arah": NAN}, {"versi": 1, "pemain": [null, {}, "1"]}]:
		g.muat(rusak)
		await tunggu(0.1)
	cek("data rusak diabaikan", g.mode == "jalan" and g.posisi_pemain().distance_to(a) < 0.05 and is_finite(g.arah_pemain()), g.simpan())

## Masukan acak lama: tidak boleh NaN, tembus lantai, atau keluar dari kurungan.
func _acak() -> void:
	seed(62)
	for sisi: Array in [[Vector3(100, 1.5, 88), Vector3(24, 3, 0.2)], [Vector3(100, 1.5, 112), Vector3(24, 3, 0.2)], [Vector3(88, 1.5, 100), Vector3(0.2, 3, 24)], [Vector3(112, 1.5, 100), Vector3(0.2, 3, 24)], [Vector3(104, 0.8, 97), Vector3(3, 1.6, 0.2)]]:
		d.kotak(sisi[0], sisi[1], 1, Color.GRAY)
	tunggang(Vector3(98, 0, 100), 0.3)
	var baik := true
	var kamera_baik := true
	var ganti := mode_masuk.size()
	for i in 90 * 60:
		if i % 25 == 0:
			k.arah = Vector2(randf_range(-1, 1), randf_range(-1, 1))
			k.gas = float(randf() < 0.5)
			k.rem = float(randf() < 0.3)
			k.lari = randf() < 0.5
			k.lihat = Vector2(randf_range(-1, 1), randf_range(-0.5, 0.5))
			if randf() < 0.4:
				k.aksi.emit()
		await physics_frame
		var p: Vector3 = g.posisi_pemain()
		var c: Vector3 = g.kamera.global_position
		if not p.is_finite() or absf(p.x - 100) > 11.9 or absf(p.z - 100) > 11.9 or absf(p.y) > 0.1:
			baik = false
			print("  keluar di ", i, p, g.mode)
			break
		if not c.is_finite() or absf(c.x - 100) > 12.0 or absf(c.z - 100) > 12.0:
			kamera_baik = false
	cek("90 detik masukan acak tetap terkurung", baik, g.simpan())
	cek("kamera acak tetap di dalam", kamera_baik)
	cek("mode sempat berganti-ganti", mode_masuk.size() - ganti > 4, mode_masuk.size() - ganti)
	netral()
