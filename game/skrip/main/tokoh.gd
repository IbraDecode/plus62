extends Node3D
## Badan tokoh beserta animasinya. Akar menghadap +Z. Animasi dimajukan lewat maju() supaya bisa dijarangkan.

const BAUR := 0.3
const LARI_DARI := 2.2      ## m/s, mulai memakai animasi lari
const LARI_SAMPAI := 1.9    ## m/s, kembali berjalan
const PIJAK_KIRI := 0.08    ## bagian putaran saat telapak kiri mendarat
const PIJAK_KANAN := 0.58
const PUTAR := ["jalan", "jalan_hp", "lari", "tua", "diam", "jongkok"]

signal pijak(lari: bool)

var laju_asli := {"jalan": 0.82, "jalan_hp": 0.89, "lari": 1.42}
var kini := ""

var _gerak: AnimationPlayer
var _panjang := 1.0
var _fase := 0.0
var _setang := 0.5

func siapkan(nama: String) -> void:
	var model: Node3D = (load("res://model/orang_%s.glb" % nama) as PackedScene).instantiate()
	add_child(model)
	_gerak = model.get_node("AnimationPlayer")
	_gerak.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for a: String in PUTAR:
		_gerak.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	mainkan("diam", 0.0)

## Langkah dipanjangkan supaya jalan dan lari cepat tidak tampak seperti dipercepat.
func panjangkan(nama: String, kali: float, angkat := 1.0) -> void:
	_tukar(nama, Langkah.panjangkan(_gerak.get_animation(nama), _rangka(), kali, angkat))
	laju_asli[nama] *= kali

## Menyiapkan pose duduk di motor.
func siapkan_duduk() -> void:
	for nama: String in ["naik", "naik_kaki"]:
		_tukar(nama, Langkah.dudukkan(_gerak.get_animation(nama), _rangka()))

func _rangka() -> Skeleton3D:
	return find_children("*", "Skeleton3D", true, false)[0]

func _tukar(nama: String, baru: Animation) -> void:
	var pustaka: AnimationLibrary = _gerak.get_animation_library("").duplicate()
	pustaka.remove_animation(nama)
	pustaka.add_animation(nama, baru)
	_gerak.remove_animation_library("")
	_gerak.add_animation_library("", pustaka)
	kini = ""
	mainkan("diam", 0.0)

func mainkan(nama: String, baur := BAUR) -> void:
	if kini == nama:
		return
	var sefase := _berlangkah(kini) and _berlangkah(nama)
	kini = nama
	_gerak.speed_scale = 1.0
	_gerak.play(nama, baur)
	_panjang = maxf(_gerak.current_animation_length, 0.01)
	if sefase:
		_gerak.seek(_fase * _panjang)
	elif _berlangkah(nama):
		_fase = 0.0

## Memilih jalan, lari, atau diam menurut laju nyata, dan menyamakan putaran kaki dengannya.
func langkahkan(laju: float, jalan := "jalan") -> void:
	if laju < 0.12:
		mainkan("diam", 0.35)
		return
	if laju > LARI_DARI or (kini == "lari" and laju > LARI_SAMPAI):
		mainkan("lari", 0.25)
	else:
		mainkan(jalan)
	_gerak.speed_scale = maxf(laju / float(laju_asli[kini]), 0.45)

## Duduk di motor; setang dalam derajat, kiri positif.
func kemudikan(setang: float, kaki_turun: bool) -> void:
	mainkan("naik_kaki" if kaki_turun else "naik")
	_setang = clampf((setang + 24.0) / 48.0, 0.0, 1.0)

func maju(delta: float) -> void:
	if kini == "naik" or kini == "naik_kaki":
		# Letak animasi ditentukan setang; dimundurkan sedelta karena advance() memajukannya lagi.
		_gerak.seek(clampf(_setang - delta, 0.0, 0.999 - delta))
	_gerak.advance(delta)
	if not _berlangkah(kini):
		return
	var baru := _gerak.current_animation_position / _panjang
	if _lewat(baru, PIJAK_KIRI) or _lewat(baru, PIJAK_KANAN):
		pijak.emit(kini == "lari")
	_fase = baru

func acak_fase(nilai: float) -> void:
	_gerak.seek(nilai * _panjang)
	_fase = nilai

func _lewat(baru: float, batas: float) -> bool:
	return (_fase < batas and baru >= batas) if baru >= _fase else (_fase < batas or baru >= batas)

func _berlangkah(nama: String) -> bool:
	return laju_asli.has(nama)

const Langkah := preload("res://skrip/main/langkah.gd")
