# Kontrak antarbagian

Ketua menyusun semuanya di `game/skrip/utama.gd`. Bagian lain tidak saling memanggil di luar daftar ini.

## Sasaran
Android dulu, HP acuan OPPO A60 (Adreno 610, 720x1604), layar mendatar. Minimal 30 fps stabil. Papan ketik dan gamepad tetap didukung untuk uji di komputer. Dilarang: alokasi, pencarian simpul, atau pembuatan bahan tiap bingkai; lampu dan bayangan langsung; efek layar penuh.

Batas per gambar: 150 ribu segitiga, 150 perintah gambar, 120 MB tekstur, 4 ms skrip per bingkai di HP acuan.

## Dunia besar
Wilayah berdiri sendiri (`blok.json` dan `blok.glb` per wilayah). Data simpanan memakai kamus berversi (`versi: 1`) dan terpisah dari simpul adegan, supaya nanti bisa disinkronkan ke awan.

## Koordinat
Blender (x timur, y utara, z atas) menjadi Godot `Vector3(x, z, -y)`. Sudut `h` di `blok.json` (derajat, berlawanan jarum jam dari atas) menjadi `rotation.y = deg_to_rad(h)`. Pada h = 0, motor menghadap +X Godot dan orang menghadap +Z Godot. Satuan meter.

## Dunia: `class_name Dunia extends Node3D`, `game/skrip/dunia/dunia.gd`
- `data: Dictionary`: isi `res://model/blok.json`. Yang dipakai bagian lain: `benda` (daftar `{jenis, x, y, z, h, siapa?, warna?}`; jenis `mulai`, `motor_pemain`, `motor`, `orang`, `kursi`) dan `jalur` (daftar `{siapa, titik: [[x, y], ...]}`), semuanya koordinat Blender.
- `static func ke3(x: float, y: float, z := 0.0) -> Vector3`
- `func pasang_bahan(akar: Node3D, jenis: String, kunci := "") -> void`: memberi bahan tokoh (`"orang"`, kunci nama) atau motor (`"motor"`, kunci nomor warna).
- `func daftarkan_bayangan(akar: Node3D, jenis: String) -> void`
- Penghalang: `StaticBody3D` lapis 1 = dinding dan benda, lapis 2 = lantai (y = 0 dan teras). Kamera menabrak lapis 1. Lapis 3 (nilai 4) = pemain, motor, dan warga.

## Permainan: `class_name Permainan extends Node3D`, `game/skrip/main/permainan.gd`
- `func siapkan(dunia: Dunia, kendali: Kendali) -> void`
- `var kamera: Camera3D`, `var mode: String` (`"jalan"` atau `"motor"`), `func posisi_pemain() -> Vector3`, `func arah_pemain() -> float`, `func laju_kmj() -> float`. `arah_pemain()` = 0 berarti menghadap +Z.
- `func simpan() -> Dictionary`, `func muat(data: Dictionary) -> void`; `muat()` dipanggil setelah satu langkah fisika.
- Sinyal: `mode_berubah(mode: String)`, `ajakan_berubah(teks: String)` (kosong = sembunyikan), `ucapan(nama: String, teks: String)` (kosong = tutup), `langkah(lari: bool)`, `benturan(kuat: float)`

## Antarmuka: `class_name Antarmuka extends CanvasLayer`, `game/skrip/ui/antarmuka.gd`
- `func siapkan(kendali: Kendali, permainan: Node, dunia: Node) -> void`: hanya memakai anggota yang disebut di atas.
- Sinyal `mutu_berubah(mutu: String)` (`"otomatis"`, `"ringan"`, `"sedang"`, `"tinggi"`).
- Papan ketik dan gamepad juga diisi di sini ke `Kendali`.

## Suara: `class_name Suara extends Node3D`, `game/skrip/ui/suara.gd`
- `func siapkan(permainan: Node, dunia: Node, kendali: Kendali) -> void`, `func atur_volume(nilai: float) -> void` (0..1)

## Tambahan 0.3
Hasil uji pemilik di OPPO A60 (versi 0.2.1): 60 fps di mutu tinggi. Sasaran sekarang 60 fps di sana; batas perintah gambar dan segitiga tetap.
- Waktu: `"sore"` atau `"malam"`, masing-masing cahaya panggang sendiri. Pergantian selalu di balik tirai yang dipegang `utama.gd`, bukan perubahan perlahan.
- `Dunia`: `var waktu: String`, `func atur_waktu(waktu: String) -> void`.
- `Permainan`: `func atur_waktu(waktu: String) -> void` (tempat dan kebiasaan warga, kepadatan jalan, lampu motor), sinyal `istirahat()` (pemain memilih istirahat di depan pintu kamar kosnya, sekitar Blender (52.8, 14.6)), `var uang: int` (rupiah, mulai 50000), sinyal `uang_berubah(uang: int, sebab: String)`, sinyal `kenal(siapa: String, nama: String)` saat pertama kali ngobrol dengan seorang warga. `mode` boleh juga `"duduk"`. Semuanya ikut `simpan()`/`muat()`; simpanan versi 1 tetap terbaca.
- `Antarmuka`: sinyal `istirahat()` dari aplikasi Jam; `func atur_waktu(waktu: String) -> void`; `func simpan() -> Dictionary` dan `func muat(data: Dictionary) -> void` (pesan yang sudah dibaca, kontak).
- `Suara`: `func atur_waktu(waktu: String) -> void`.
- `utama.gd` (ketua): menerima `istirahat`, menutup tirai, menukar waktu, menyimpan. Simpanan menjadi `{versi: 2, waktu, permainan, antarmuka}`.

## Model
`orang_{pemain,rahmat,kadek,warga1,warga2}.glb`: satu jala, 53 tulang, animasi `jalan`, `jalan_hp`, `lari`, `tua`, `diam`, `naik`, `naik_kaki`, `jongkok`, 30 bingkai per detik, gerak di tempat. Laju asli: jalan 0,82 m/s, jalan_hp 0,89 m/s; percepat putarannya sesuai laju. `naik`: posisi akar tokoh = akar motor dan arah diputar supaya searah; bingkai 0–30 berarti setang -24° sampai +24°, tengah = bingkai 15. `naik_kaki`: kaki kiri di tanah.
`motor.glb` dan `motor_jauh.glb`: simpul `badan`, `setang` (anak `roda_depan`), `ayun` (anak `roda_belakang`), `peredam`, `standar`. Akar di tanah tepat di bawah poros belakang; jarak sumbu 1,262 m. Setang berputar pada sumbu lokal `Vector3(-0.446, 0.895, 0).normalized()`, roda pada sumbu Z lokal (jari-jari depan 0,250, belakang 0,259).
