class_name Kendali
extends RefCounted
## Jembatan antara tombol (UI, papan ketik, gamepad) dan permainan. UI mengisi, permainan membaca.

signal aksi          ## naik/turun motor, bicara, dan sejenisnya
signal klakson
signal buka_hp

var arah := Vector2.ZERO    ## tuas gerak: x kanan positif, y maju positif, panjang maksimal 1
var lihat := Vector2.ZERO   ## geseran kamera dalam radian sejak dibaca terakhir: x ke kanan, y ke atas
var lari := false
var gas := 0.0              ## 0..1
var rem := 0.0              ## 0..1, juga mundur saat berhenti
var aktif := true           ## false saat menu terbuka

func ambil_lihat() -> Vector2:
	var hasil := lihat
	lihat = Vector2.ZERO
	return hasil
