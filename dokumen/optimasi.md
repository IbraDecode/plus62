# Optimisasi: Godot 4.8 Compatibility di OPPO A60 (Adreno 610)

Sasaran: 30 fps stabil, 33,3 ms per bingkai. Diperiksa 29 Desember 2026.

**Belum ada satu pun angka fps di sini.** Riset ini dikerjakan tanpa GPU dan tanpa HP. Yang diukur hanya ukuran tekstur, mutu kompresi, jumlah segitiga, dan jumlah perintah gambar.

Tanda: **[terbukti sumber]** = tertulis di dokumentasi atau kode sumber 4.8-stable. **[terukur]** = diuji di proyek ini tanpa HP. **[dugaan]** = masuk akal, harus diuji di A60.

## 1. Tabel keputusan, dari dampak terbesar

| # | Keputusan | Keadaan sekarang | Tanda |
|---|---|---|---|
| 1 | Tetap Compatibility, jangan Vulkan Mobile | sudah | [terbukti sumber] untuk daftar kerusakannya |
| 2 | Ringankan warna akhir: tabel 3D dibaca di setiap piksel | belum | biaya tekstur 3D [terbukti sumber], besarnya [dugaan] |
| 3 | `render_priority = 1` pada bahan daun | belum | [terbukti sumber] |
| 4 | `Engine.max_fps = 30` di mutu ringan, sekaligus ubah syarat naik resolusi | belum | [terbukti sumber] |
| 5 | MSAA 2x di mutu ringan, bukan mati; jangan 4x di A60 | mati | [terbukti sumber], hasil akhirnya [dugaan] |
| 6 | Batasi tingkat mipmap peta cahaya di shader | setelan `mipmaps/limit=2` tidak berpengaruh | [terukur] |
| 7 | Peta cahaya ASTC 4x4 | ETC2 | [terukur] |
| 8 | Gabungkan potongan kecil dan pasang penghalang pandang | puncak 189 perintah, batas 150 | [terukur] |
| 9 | Muat wilayah di latar belakang dan pasang bertahap | dimuat sekaligus | [terbukti sumber] |
| 10 | Turunkan beban saat HP panas | belum | [terbukti sumber], sambungan ke Godot [dugaan] |

Sudah benar, jangan diubah: kompresi VRAM dan mipmap, tanpa lampu dan bayangan langsung, tanpa glow, tanpa stencil, `far = 260`, animasi dimajukan sendiri, pemanasan bahan di balik tirai, serta impor jala tanpa tangen dan jala bayangan.

## 2. Anggaran 33,3 ms

Ini pembagian sasaran, **bukan hasil ukur** [dugaan]. CPU dan GPU bekerja bersamaan, jadi keduanya masing-masing harus di bawah 33 ms, bukan jumlahnya.

| CPU (utas utama) | ms | GPU | ms |
|---|---:|---|---:|
| Skrip permainan | 4 | Titik dan pembagian ubin | 4 |
| Fisika | 2 | Tanah dan genangan | 7 |
| Animasi 6 tokoh | 3 | Bangunan dan langit | 7 |
| Pemilahan dan 150 perintah gambar | 9 | Daun | 3 |
| Antarmuka dan suara | 2 | Salin ke layar dan antarmuka | 3 |
| Cadangan (panas, sistem) | 13 | Cadangan | 9 |

Layar penuh 720x1604 = 1,15 juta piksel. Skala 0,8 = 0,74 juta. Skala 0,62 = 0,44 juta.

## 3. GPU: isi piksel

### 3.1 Tabel warna 3D
Qualcomm menyarankan menghindari tekstur 3D [terbukti sumber: [Qualcomm](https://docs.qualcomm.com/doc/80-78185-2/topic/mobile_best_practices.html)]. `akhir()` di `umum.gdshaderinc` membacanya untuk setiap piksel dunia.

Langkah, dari yang termurah:
1. **Kecilkan 33³ menjadi 17³.** Data turun dari 144 KB menjadi 20 KB sehingga lebih ramah tembolok [dugaan]. Tetapan `32.0 / 33.0` dan `0.5 / 33.0` ikut menjadi `16.0 / 17.0` dan `0.5 / 17.0`. Bandingkan foto sebelum dan sesudah.
2. **Ganti dengan rumus.** Matriks 3x3, polinom derajat 6, lalu matriks 3x3 sudah dicoba terhadap tabel kita: galat rata-rata 1,8%, 5% terburuk di atas 4,8%, maksimum 17% [terukur]. Itu belum cukup setia untuk langsung dipakai. Ambil hanya bila uji di HP membuktikan tabel 3D memang mahal.

Cara membuktikannya: di A60, bandingkan waktu bingkai dengan `akhir()` asli dan dengan `return sqrt(warna);`. Selisihnya adalah biaya tertinggi yang bisa dihemat.

### 3.2 Daun digambar terakhir
`discard` membuat piksel daun tidak bisa mengisi LRZ dan mematikan uji kedalaman awal untuk gambar itu [terbukti sumber: Qualcomm di atas, [Mesa LRZ](https://docs.mesa3d.org/drivers/freedreno/hw/lrz.html)]. Bila digambar setelah dinding, daun yang tertutup dinding ditolak lebih awal. Godot mengurutkan benda opak menurut prioritas, lalu 16 lapis jarak, lalu shader dan bahan [terbukti sumber: [rasterizer_scene_gles3.cpp L1356](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/rasterizer_scene_gles3.cpp#L1356)].

```gdscript
# dunia.gd, _ambil()
"daun":
	bahan.render_priority = 1
```

- Jangan ganti daun menjadi campuran transparan penuh. Qualcomm memang menyebut campuran lebih baik daripada `discard`, tetapi daun bertumpuk akan salah urut dan dilukis berkali-kali [dugaan].
- Kecilkan daerah kosong di kartu daun: potong jala mengikuti bentuk daun [dugaan].
- `far = 260` memberi lapis sekitar 16 m. Jangan kembali ke bawaan 4000: semuanya akan masuk satu lapis.

### 3.3 Resolusi dan MSAA
- MSAA di Adreno dikerjakan di memori ubin lewat `GL_EXT_multisampled_render_to_texture` [terbukti sumber: [config.cpp L162](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/storage/config.cpp#L162)]. Menurut Qualcomm 2x hampir gratis, di atasnya mahal.
- Usul mutu ringan: `{"skala": 0.62, "msaa": Viewport.MSAA_2X}`. Tepi gerigi paling terlihat justru pada skala rendah.
- Skala selain 1 memakai penyangga antara dan satu salinan ke layar [terbukti sumber: [render_scene_buffers_gles3.cpp L196](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/storage/render_scene_buffers_gles3.cpp#L196)]. Skala 0,95 karena itu bisa lebih mahal daripada 1,0 [dugaan]. Lompat langsung dari 0,85 ke 1,0.
- FSR tidak tersedia di Compatibility; pilihan itu jatuh ke bilinear [terbukti sumber: berkas yang sama, L166-168].
- Setiap perubahan skala membuat ulang penyangga. Ubah jarang, seperti aturan dua detik sekarang.

### 3.4 Depth prepass, stencil, dan efek layar
- Depth prepass sudah dimatikan mesin untuk Adreno [terbukti sumber: [rendering_server.cpp L3738](https://github.com/godotengine/godot/blob/4.8-stable/servers/rendering/rendering_server.cpp#L3738)].
- Satu bahan opak yang menulis stencil menyalakannya lagi untuk seluruh adegan [terbukti sumber: [L2789](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/rasterizer_scene_gles3.cpp#L2789)]. Jangan pakai stencil.
- Glow, SSAO, dan `adjustment_enabled` memaksa lintasan layar penuh. `SCREEN_TEXTURE` dan `DEPTH_TEXTURE` memaksa penyalinan penyangga. Semuanya dilarang di mutu ringan dan sedang [terbukti sumber: L2477 berkas yang sama].

### 3.5 Isi shader
- `mediump` bisa dua kali lebih cepat daripada `highp` [terbukti sumber: Qualcomm]. Pakai `mediump` untuk warna, dan `highp` untuk posisi, UV peta 4096, dan `log2`.
- Tanah membaca peta tinggi 9 kali (4 kali di mutu ringan), tetapi hanya di piksel basah. Pertahankan percabangan `b > 0.04`, dan jaga luas genangan.
- Anisotropik 2x cukup dan hanya untuk tekstur tanah [dugaan]. Uji `rendering/textures/default_filters/use_nearest_mipmap_filter=true`: menghemat pembacaan, tetapi batas mipmap bisa terlihat.

## 4. Tekstur

Ukuran termasuk mipmap; mutu dibandingkan dengan PNG asli [terukur].

| Peta | Format | MB | PSNR | Galat di bagian gelap |
|---|---|---:|---:|---:|
| `cahaya` 4096² | RGB8 mentah | 67 | - | - |
| | **ASTC 4x4** | 22,4 | 51,5 dB | 2,2% |
| | ASTC 8x8 | 5,6 | 40,0 dB | 7,7% |
| | ETC2 (sekarang) | 11,2 | 39,4 dB | 8,5% |
| | ASTC 6x6 | 10,0 | 33,6 dB | 11,6% |
| | 2048², format apa pun | 2,5-5,6 | 27-30 dB | 22-32% |
| `cahaya_tanah` 4096x2376 | **ASTC 4x4** | 13,0 | 53,0 dB | 1,4% |
| | ASTC 6x6 | 5,8 | 42,5 dB | 3,5% |
| | 2048, ASTC 4x4 | 3,2 | 37,4 dB | 5,4% |

- **Pilih ASTC 4x4 untuk kedua peta cahaya** bila kotak-kotak terlihat. Total tekstur naik dari 61,9 MB menjadi sekitar 80 MB, masih di bawah 120 MB. Setelan impor: `compress/mode=2`, `compress/high_quality=true`, `compress/high_quality_mode=1`.
- Lebih besar berarti lebih banyak data dibaca GPU. Bila uji di HP lebih lambat, pakai ASTC 8x8 (`high_quality_mode=3`): setara ETC2 dengan separuh memori.
- **Jangan ASTC 6x6 pada 4096.** Sisinya tidak habis dibagi 6, lalu Godot memperbesar gambar dengan piksel terdekat ke 4098 dan merusaknya [terbukti sumber: [image_compress_astcenc.cpp L109](https://github.com/godotengine/godot/blob/4.8-stable/modules/astcenc/image_compress_astcenc.cpp#L109)]. Pakai 6x6 hanya bila atlas berukuran 4092.
- Jangan turunkan `cahaya` ke 2048: pulau cahayanya terlalu rapat.
- **`mipmaps/limit` tidak bekerja di 4.8.** Dengan nilai 2, peta tetap punya 12 tingkat [terukur]; nilainya dibaca lalu tidak dipakai [terbukti sumber: [compressed_texture.cpp L151](https://github.com/godotengine/godot/blob/4.8-stable/scene/resources/compressed_texture.cpp#L151)]. Akibatnya cahaya antarpulau bisa bocor di kejauhan. Batasi di shader:

```glsl
vec2 dx = dFdx(UV2) * 4096.0, dy = dFdy(UV2) * 4096.0;
float lod = clamp(0.5 * log2(max(dot(dx, dx), dot(dy, dy))), 0.0, 2.0);
vec3 c = textureLod(cahaya, UV2, lod).rgb;
```

- `detect_3d` hanya bekerja di editor. Impor tanpa layar tidak akan memperbaiki kompresi sendiri, jadi setelan harus tertulis di berkas `.import` [terbukti sumber: [resource_importer_texture.cpp L126](https://github.com/godotengine/godot/blob/4.8-stable/editor/import/resource_importer_texture.cpp#L126)]. `uji/cek_batas.gd` menjaganya.
- `s3tc_bptc` hanya dipakai di komputer. Menyalakannya tidak menambah memori di Android.

## 5. CPU: perintah gambar

Blok sekarang: 149.310 segitiga, 244 potongan. Dari 150 arah pandang tanpa tokoh dan motor: rata-rata 101 perintah dan 68 ribu segitiga, puncak **189 perintah** dan 122 ribu segitiga [terukur]. Jumlah perintah melewati batas 150 di titik terburuk.

| Cara | Berlaku di Compatibility 4.8? | Keputusan |
|---|---|---|
| Penggabungan otomatis | Tidak. 100 jala sama = 100 perintah [terukur] | Gabungkan di Blender |
| MultiMesh | Ya. 100 benda = 1 perintah [terukur]; dipilah sebagai satu benda | Per potongan, untuk benda berulang |
| Penghalang pandang | Ya, di CPU [terukur] | Uji pada dinding besar |
| Jarak pandang | Ya, tanpa pudar [terukur] | Sudah dipakai; beri margin |
| LOD otomatis | Ya [terukur] | Untuk motor dan benda kecil, bukan potongan 40 m |
| HLOD (`visibility_parent`) | Ya, di CPU [terbukti sumber] | Nanti, untuk wilayah tetangga |

- **Gabungkan potongan kecil.** Belasan bahan hanya berisi beberapa sampai ratusan segitiga per wilayah tetapi memakan 12-16 perintah: `asbes` 104 segitiga dalam 12 potongan, `keramik` 412 dalam 14, `seng` 236 dalam 13, `rumput` 154 dalam 12, `papan` 468 dalam 16. Pakai petak 80 m untuk bahan ini, atau satukan teksturnya menjadi satu atlas. Perkiraan hemat 40-60 perintah untuk seluruh blok [dugaan].
- **Penghalang pandang:** `rendering/occlusion_culling/use_occlusion_culling=true` dan `OccluderInstance3D` berisi `BoxOccluder3D` untuk bangunan besar saja. Ini memakan CPU, jadi nyalakan hanya bila uji di HP lebih cepat. Tidak tersedia di ekspor web bawaan. [Panduan](https://docs.godotengine.org/en/4.8/tutorials/3d/occlusion_culling.html).
- **LOD pada potongan besar sia-sia.** Jarak dihitung ke kotak pembungkus; saat kamera di dalamnya jarak menjadi 0 dan jala penuh dipakai [terbukti sumber: [L1479](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/rasterizer_scene_gles3.cpp#L1479)].
- `b_polos` memegang 79 ribu dan daun 42 ribu dari 149 ribu segitiga. Penghematan segitiga harus mulai dari dua ini.

## 6. Animasi tokoh

Kulit dihitung GPU setiap kali rangka berubah; tulangnya dihitung CPU. Rangka yang diam tidak menghitung kulit ulang [terbukti sumber: [mesh_storage.cpp L1352](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/storage/mesh_storage.cpp#L1352)]. Jadi `maju()` yang dijarangkan menghemat CPU dan GPU sekaligus.

| Jarak ke kamera | Maju setiap |
|---|---|
| < 12 m, dan pemain | 1 bingkai |
| 12-25 m | 2 bingkai |
| > 25 m | 4 bingkai |
| Di luar layar | berhenti; kumpulkan `delta` |

Angka jaraknya [dugaan]. Jumlahkan `delta` yang dilewati, dan geser giliran tiap tokoh supaya tidak jatuh di bingkai yang sama. Untuk tokoh di luar layar pakai `VisibleOnScreenNotifier3D`.

## 7. Irama bingkai dan panas

- **`Engine.max_fps = 30` di mutu ringan.** Layar A60 berjalan 60 atau 90 Hz ([OPPO](https://www.oppo.com/en/smartphones/series-a/a60/specs)); 30 habis membagi keduanya. 30 yang rata lebih enak daripada 34-45 yang naik turun, dan lebih dingin.
- **Ubah `_sesuaikan()` bersamaan.** Dengan batas 30, waktu bingkai tidak pernah di bawah 0,8 x 33,3 ms, sehingga resolusi yang pernah turun tidak akan naik lagi. Hapus pengecualian `_tingkat != "ringan"`:

```gdscript
Engine.max_fps = 30 if _tingkat == "ringan" else 60   # atur_mutu()
elif ms < _sasaran_ms * 1.02:                         # _sesuaikan()
```

  Karena batas 30 menyembunyikan sisa tenaga, resolusi bisa naik lalu turun berulang. Setelah kenaikan yang gagal, tunggu dua menit sebelum mencoba lagi [dugaan].
- Pengatur irama Swappy di Godot 4.8 hanya untuk Vulkan. Di jalur OpenGL iramanya bergantung pada tidur dari `max_fps` dan antrean layar Android, jadi harus dilihat di HP. [Tentang irama bingkai](https://developer.android.com/games/sdk/frame-pacing).
- Jangan pakai `low_processor_mode` (untuk aplikasi, bukan permainan) atau `rendering/driver/threads/thread_model=2` (masih percobaan).
- **Panas:** Android 11 ke atas memberi `getThermalHeadroom()`; nilai 1,0 berarti pembatasan berat ([Android](https://developer.android.com/games/optimize/adpf/thermal)). Baca paling sering tiap 10 detik; di atas 0,85 turunkan skala satu langkah dan larang naik. Kode ini belum diuji di HP [dugaan]:

```gdscript
var a := Engine.get_singleton("AndroidRuntime")
var panas: float = a.getApplicationContext().getSystemService("power").getThermalHeadroom(10)
```

  Hasilnya bisa NaN; perlakukan sebagai "tidak diketahui".
- Uji fps minimal 15 menit. Hasil menit pertama belum menunjukkan keadaan panas.

## 8. Kompilasi shader

Compatibility tidak punya ubershader atau prakompilasi ([dokumentasi](https://docs.godotengine.org/en/4.8/tutorials/performance/pipeline_compilations.html)). Shader dikompilasi saat pertama digambar dan permainan tersendat. Perbaikan mesinnya baru dijadwalkan untuk 4.9 ([PR 124566](https://github.com/godotengine/godot/pull/124566)).

`_panaskan()` sudah tepat. Syarat supaya tetap ampuh:
1. Semua bahan harus masuk pandangan kamera pemanas, termasuk tokoh, motor, kursi MultiMesh, dan bayangan.
2. `tanah` dan `tanah_ringan` adalah dua shader. Mengganti mutu di menu akan tersendat sekali; panaskan ulang di balik tirai.
3. Sedikitkan jenis shader. Bedakan bahan dengan parameter, bukan shader baru.

## 9. Memori, muat, dan ukuran APK

- Tekstur varian Android 61,9 MB, batas 120 MB [terukur].
- Tekstur terkompresi menyumbang sekitar 22 MB setelah dipadatkan, jala terimpor paling banyak 6 MB [terukur]. Sisa terbesar APK adalah mesin Godot. Batas 150 MB aman, tetapi APK jadi belum ditimbang di riset ini.
- Pertahankan arm64 saja. Satu arsitektur tambahan berarti satu salinan mesin lagi.

Muat wilayah tetangga:

```gdscript
ResourceLoader.load_threaded_request(jalur)            # saat mendekati batas
if ResourceLoader.load_threaded_get_status(jalur) == ResourceLoader.THREAD_LOAD_LOADED:
	var adegan: PackedScene = ResourceLoader.load_threaded_get(jalur)
```

- Memanggil `load_threaded_get` sebelum selesai akan membekukan permainan [terbukti sumber: [dokumentasi](https://docs.godotengine.org/en/4.8/tutorials/io/background_loading.html)].
- Pengiriman ke GPU tetap bisa tersendat walau pembacaan berkas di latar belakang [dugaan]. Pasang beberapa potongan per bingkai, dan pecah peta cahaya per wilayah.
- Simpan paling banyak dua wilayah: dua set peta ASTC 4x4 saja sudah sekitar 71 MB.

## 10. Vulkan Mobile atau Compatibility?

Qualcomm menganjurkan Vulkan, tetapi di Godot risikonya nyata pada keluarga GPU ini:

| Laporan | Keadaan saat diperiksa |
|---|---|
| [112160](https://github.com/godotengine/godot/issues/112160): Vulkan mogok di Adreno 6xx, termasuk 610 | ditutup di 4.6 |
| [125683](https://github.com/godotengine/godot/issues/125683): gambar rusak di OPPO Adreno 710 | terbuka |
| [126140](https://github.com/godotengine/godot/issues/126140): tersendat di Adreno 660 | terbuka |
| [111729](https://github.com/godotengine/godot/issues/111729): tidak bisa kembali aman ke OpenGL | tercatat |
| [113465](https://github.com/godotengine/godot/issues/113465): Compatibility mogok di Adreno 610 | ditutup di 4.6 |

Keputusan: tetap Compatibility. Tinjau lagi hanya bila sudah ada angka dari A60 dan CPU terbukti menjadi hambatan.

## 11. Urutan uji di A60

Ubah satu hal setiap kali, di tempat yang sama, skala tetap 0,62, layar 60 Hz:
1. Dasar, catat waktu bingkai CPU dan GPU.
2. `akhir()` diganti `sqrt`: biaya tabel warna.
3. Daun disembunyikan: biaya `discard`.
4. `tanah` diganti `statis`: biaya genangan.
5. MSAA mati, 2x, 4x.
6. Skala 0,5 dan 1,0. Bila waktu hampir sama, hambatannya CPU, bukan piksel.
7. Penghalang pandang menyala dan mati.
8. Lima belas menit terus-menerus untuk panas.

## 12. Pemeriksa batas

```
source alat/lingkungan.sh
$GODOT --headless --path game --script /home/boxd/62/uji/cek_batas.gd
```

Batas ada di `uji/batas.json`. Kode keluar: 0 lolos, 1 melewati batas, 2 berkas batas rusak, 3 pemeriksa terhenti. Yang diperiksa: segitiga dan permukaan tiap GLB, memori tekstur varian Android, kompresi dan mipmap, serta ukuran suara. Perintah gambar per pandangan **tidak** diperiksa karena butuh layar.
