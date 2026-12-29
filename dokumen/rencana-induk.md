# +62 | Rencana induk

Anomalyid By Ibra Software · Pendiri: Ibra Ramdan

**Status: disetujui, sedang dibangun.** Pemilik meminta aplikasi native yang bisa dipasang di HP dan komputer, jadi mesinnya pindah dari Three.js ke Godot 4.8. Uji web di OPPO A60 hanya 12 fps. Angka bertanda [T] adalah target yang belum diuji.

## Satu menit pertama

Pukul 16.30, hujan baru reda. Kamu keluar dari kamar kos di Mataram, matahari rendah menembus awan, jalan masih basah. Pak Rahmat menggulung terpal warung. Kompresor berbunyi dari bengkel Kadek. Kamu bisa ngobrol, menyusuri gang, atau naik motor ke mana saja. Kalau kamu diam, hidup mereka tetap berjalan.

## Janji kebebasan

Tidak ada tugas wajib, tenggat, hukuman, penanda misi, atau hadiah harian. Pekerjaan muncul hanya bila kamu bertanya, dan boleh ditinggal kapan saja. Motor tetap di tempat kamu parkir.

## Tempat

Satu blok fiktif 120 × 90 m, mengikuti ukuran nyata dari foto Mataram.

```text
     Bengkel ───── Jalan utama ───── Warung
        │                              │
   Jalan lingkungan            Gang (motor boleh, pelan)
        │                              │
     Parkir motor ── Halaman kos ──────┘
```

Tanda pengenalnya: gang aspal berlis koral dengan motif bunga, tembok berlumut, lubang angin di atas pintu, tiang beton berdampingan dengan tiang besi, dan plat DR.

## Keputusan

| Hal | Putusan | Rincian |
| --- | --- | --- |
| Teknologi | Native dengan Godot 4.8 (OpenGL ES 3), fisika Jolt | [Teknologi](62-Teknologi.md) |
| Tampilan | Seluruh cahaya bangunan dipanggang di Blender; hanya bayangan orang dan motor yang dihitung langsung | [Visual](62-Visual.md) |
| Kamera | Orang ketiga, bisa diputar; cakrawala datar, tanpa goyangan | [Interaksi](62-Interaksi.md) |
| Kontrol HP | Tuas kiri; gas, rem, dan aksi di kanan; tegak dan mendatar | [Interaksi](62-Interaksi.md) |
| Gaya iOS | Ukuran, gerak, dan kerapian Apple; huruf dan ikon bebas lisensi | [Interaksi](62-Interaksi.md) |
| Warga pertama | Pak Rahmat (warung) dan Kadek (montir) | [Kehidupan](62-Kehidupan.md) |
| Cerita | "Balik Nama", empat keadaan gang, tanpa tamat | [Kehidupan](62-Kehidupan.md) |
| Aset | CC0, MIT, CC BY, OFL; sisanya buatan sendiri | [Aset](62-Aset.md) |

## Perbedaan pendapat yang sudah diputuskan

1. **Mendung atau matahari rendah?** Matahari rendah sehabis hujan. Bayangannya membuat orang dan motor tampak menapak.
2. **Gang untuk pejalan kaki saja?** Tidak. Di Mataram motor melewati gang sesempit itu.
3. **Hujan, senja, dan malam di blok pertama?** Ya, tetapi setelah versi sore lulus uji di HP.
4. **Panel kaca buram?** Hanya saat jeda. Buram saat bermain memakan tenaga grafis.
5. **Ukuran teks?** 17 sebagai awal, bisa dibesarkan sampai 200%.
6. **Rupa motor?** Marun kusam dengan sisa biru di balik plat, sesuai cerita. Motor hijau di halaman uji hanya model percobaan.
7. **Siapa pemainnya?** Nama dipilih sendiri dan teksnya netral. Tubuh pria dibuat lebih dulu, tubuh wanita menyusul. Papan kos menjadi "Terima Kos", tanpa "Putra".
8. **Isi warung?** Tanpa rokok dan alkohol. Sasaran umur paling tinggi 13+, dan ini belum dinilai resmi.

## Urutan pembangunan

| Tahap | Isi | Syarat lanjut |
| --- | --- | --- |
| 0. Uji HP | Halaman uji web | Selesai: 12 fps di OPPO A60, tidak lolos, mesin diganti |
| 1. Gerak | Denah blok, jalan kaki, motor, kamera, kontrol sentuh | Pemain bisa mengitari blok lewat dua jalur; kamera tidak menembus tembok; naik, turun, mundur, dan parkir berfungsi |
| 2. Rupa | Tokoh, motor marun, kos, warung, bengkel, cahaya sore | Sepuluh butir rubrik Visual lulus; ≥30 fps di HP uji |
| 3. Satu sore | Dua warga, suara, satu obrolan, HP dalam game, hujan, senja, malam | Diam 10 menit tetap menarik; dua warga punya kebiasaan yang terbaca |
| 4. Satu hari | Uang, kos, antar pesanan, bengkel | Bekerja tetap pilihan; warga tidak tersangkut |
| 5. Balik Nama | Cerita dan empat warga baru | Tidak ada jalan buntu; dibaca penutur Sasak dan pemeluk Hindu Bali |
| 6. Biliar, lalu perluasan | Meja biliar, usaha titipan, lalu lintas, blok kedua | Blok pertama tetap lancar |

Tiap tahap mendapat tautan main. Tahap berikutnya dimulai setelah syaratnya lulus.

## Risiko terbesar

1. **Kelancaran di HP.** Uji web hanya 12 fps di OPPO A60. Versi native memanggang cahayanya supaya jauh lebih ringan, tetapi hasilnya belum diukur di HP.
2. **Manusia yang tampak hidup adalah bagian tersulit.** Rambut, wajah, dan gerak naik motor masih jauh dari GTA 6.
3. **Skala GTA 6 tidak dijanjikan.** Yang dikejar adalah satu blok yang padat dan meyakinkan, lalu diperluas.
