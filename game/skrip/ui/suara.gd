class_name Suara
extends Node3D
## Suasana sore, mesin motor, dan bunyi kejadian. Mesin memakai tiga rekaman putaran yang disilangkan menurut laju dan gas.

const DIAM := -60.0
## Letupan per detik pada tiap rekaman mesin; angkanya harus sama dengan suara/olah.py.
const MESIN := {"mesin_rendah": 15.0, "mesin_sedang": 32.0, "mesin_tinggi": 58.0}
const LANGSAM := 14.0
const JARAK_DENGAR := 32.0
## Bunyi yang menempel pada tokoh: nama rekaman, desibel, lama menyala, lama jeda (0 = terus).
const TEMPAT := {"kadek": ["kompresor", -9.0, 13.0, 24.0], "rahmat": ["wajan", -8.0, 0.0, 0.0]}

var _permainan: Node
var _kendali: Kendali
var _mesin: Array[AudioStreamPlayer] = []
var _dasar: PackedFloat32Array = []
var _letup := LANGSAM
var _keras := 0.0
var _langkah: AudioStreamPlayer
var _benturan: AudioStreamPlayer
var _klakson: AudioStreamPlayer
var _tempat: Array[Dictionary] = []
var _jeda := 0.0

func siapkan(permainan: Node, dunia: Node, kendali: Kendali) -> void:
	_permainan = permainan
	_kendali = kendali
	_pemutar("burung", -10.0, true).play()
	_pemutar("jalan", -14.0, true).play()
	for nama: String in MESIN:
		var m := _pemutar(nama, DIAM, true)
		_mesin.append(m)
		_dasar.append(MESIN[nama])
	_klakson = _pemutar("klakson", -7.0, false)
	_benturan = _pemutar("benturan", -4.0, false)
	_langkah = _pemutar("langkah1", -13.0, false)
	var acak := AudioStreamRandomizer.new()
	acak.random_pitch = 1.08
	acak.random_volume_offset_db = 1.5
	for i in 5:
		acak.add_stream(i, load("res://suara/langkah%d.ogg" % (i + 1)))
	_langkah.stream = acak
	kendali.klakson.connect(_klakson.play)
	permainan.langkah.connect(_saat_langkah)
	permainan.benturan.connect(_saat_benturan)
	permainan.mode_berubah.connect(_saat_mode)
	_pasang_tempat(dunia.get("data") if dunia != null else null)
	_saat_mode(str(permainan.get("mode")))

func atur_volume(nilai: float) -> void:
	AudioServer.set_bus_volume_linear(0, clampf(nilai, 0.0, 1.0))

func _alir(nama: String, putar: bool) -> AudioStreamOggVorbis:
	var a: AudioStreamOggVorbis = load("res://suara/%s.ogg" % nama)
	a.loop = putar
	return a

func _pemutar(nama: String, desibel: float, putar: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _alir(nama, putar)
	p.volume_db = desibel
	add_child(p)
	return p

func _pasang_tempat(data: Variant) -> void:
	if not (data is Dictionary) or not (data.get("benda") is Array):
		return
	for b: Variant in data["benda"]:
		if not (b is Dictionary) or b.get("jenis") != "orang" or not TEMPAT.has(b.get("siapa")):
			continue
		var isi: Array = TEMPAT[b["siapa"]]
		var p := AudioStreamPlayer3D.new()
		p.stream = _alir(isi[0], true)
		p.volume_db = isi[1]
		p.unit_size = 3.0
		p.max_distance = JARAK_DENGAR
		p.attenuation_filter_cutoff_hz = 20500.0
		add_child(p)
		p.position = Vector3(b.get("x", 0.0), 1.0, -float(b.get("y", 0.0)))
		_tempat.append({"p": p, "nyala": isi[2], "jeda": isi[3], "waktu": 0.0})

func _saat_langkah(lari: bool) -> void:
	_langkah.volume_db = -9.0 if lari else -13.0
	_langkah.play()

func _saat_benturan(kuat: float) -> void:
	var k := clampf(kuat, 0.0, 1.0)
	_benturan.volume_db = lerpf(-20.0, -2.0, k)
	_benturan.pitch_scale = lerpf(1.25, 0.95, k)
	_benturan.play()

func _saat_mode(mode: String) -> void:
	if mode == "motor":
		_letup = LANGSAM * 0.6
		for m in _mesin:
			if not m.playing:
				m.play()

func _process(delta: float) -> void:
	if _permainan == null:
		return
	_atur_mesin(delta)
	_jeda -= delta
	if _jeda <= 0.0:
		_jeda = 0.5
		_atur_tempat(0.5)

func _atur_mesin(delta: float) -> void:
	var nyala: bool = _permainan.mode == "motor"
	if not nyala and _keras <= 0.0:
		return
	_keras = move_toward(_keras, 1.0 if nyala else 0.0, delta * 2.5)
	if _keras <= 0.0:
		for m in _mesin:
			m.stop()
		return
	# Skutik matik: gas menaikkan putaran dulu, laju menyusul.
	var gas := _kendali.gas if nyala else 0.0
	var laju := clampf(_permainan.laju_kmj() / 60.0, 0.0, 1.2) if nyala else 0.0
	var tuju := LANGSAM + 30.0 * laju + gas * (16.0 + 6.0 * laju)
	_letup = lerpf(_letup, tuju, 1.0 - exp(-delta * (5.0 if tuju > _letup else 2.6)))
	var tenaga := lerpf(0.42, 1.0, clampf(gas * 0.6 + laju * 0.5, 0.0, 1.0)) * _keras
	for i in _mesin.size():
		_mesin[i].pitch_scale = clampf(_letup / _dasar[i], 0.5, 2.0)
		_mesin[i].volume_db = maxf(linear_to_db(maxf(_bobot(i) * tenaga, 0.001)) - 7.0, DIAM)

## Bagian tiap rekaman pada putaran sekarang; jumlah kuadratnya selalu satu.
func _bobot(i: int) -> float:
	if i > 0 and _letup < _dasar[i]:
		return sin(clampf(inverse_lerp(_dasar[i - 1], _dasar[i], _letup), 0.0, 1.0) * PI / 2.0)
	if i < _dasar.size() - 1 and _letup > _dasar[i]:
		return cos(clampf(inverse_lerp(_dasar[i], _dasar[i + 1], _letup), 0.0, 1.0) * PI / 2.0)
	return 1.0

## Yang jauh dihentikan supaya tidak ikut diurai prosesor.
func _atur_tempat(lewat: float) -> void:
	var pemain: Vector3 = _permainan.posisi_pemain()
	for t in _tempat:
		var p: AudioStreamPlayer3D = t["p"]
		t["waktu"] = fmod(t["waktu"] + lewat, maxf(t["nyala"] + t["jeda"], 1.0))
		var bunyi: bool = p.position.distance_to(pemain) < JARAK_DENGAR and (t["jeda"] == 0.0 or t["waktu"] < t["nyala"])
		if bunyi != p.playing:
			if bunyi:
				p.play()
			else:
				p.stop()
