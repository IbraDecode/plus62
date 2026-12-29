# 62 | Teknologi: engine, performa, streaming

Status: selesai, 29 Desember 2026. Peneliti awalnya terhenti; bagian keputusan disusun ketua tim dari catatan bersumber di bawah dan dari uji alat sendiri. [H] hitungan sendiri, [T] target yang belum diuji, [U] hasil uji alat di mesin ini.

> **Diganti:** setelah uji di OPPO A60 (12 fps) dan permintaan aplikasi native, mesin yang dipakai adalah Godot 4.8. Bagian ini disimpan sebagai catatan riset.

## 1. Engine

| Pilihan | Cocok | Masalah | Putusan |
| --- | --- | --- | --- |
| Three.js, WebGL 2 | MIT; ditulis sebagai teks; jalan di Chromium dan WebKit [U]; kode terkirim 0,26 MB [U] | Banyak bagian harus dibuat sendiri | **Dipakai** |
| Three.js, WebGPU | Efek lebih lengkap | Panduan resminya masih menyebut eksperimental; paling banyak menjangkau 77% HP Indonesia [H]; proses grafis iPhone pernah dimatikan pada sekitar 300 MB | Ditunda |
| PlayCanvas | MIT; penyimpan cahaya bawaan untuk benda bergerak | Unduhan kode lebih besar | Cadangan pertama |
| Babylon.js | Apache-2.0 | Paling besar dari tiga pustaka web | Tidak dipilih |
| Godot 4.8 | MIT | Web hanya mode dasar; 9,6 MB sebelum isi game; iPhone native butuh Mac | Cadangan jalur aplikasi |
| Unity, Unreal | Paling matang | Bukan open source | Gugur oleh syarat proyek |

**Keputusan:** Three.js 0.188 dengan WebGL 2, karena jalur ini sudah terbukti dari Blender sampai peramban. Batal bila uji HP fisik gagal setelah penghematan di bagian 4 diterapkan.

## 2. Cahaya

Matahari dan bayangannya dihitung langsung. Cahaya langit dan pantulan antarpermukaan dipanggang di Blender. Benda bergerak membaca cahaya dari titik ukur di sekitarnya, jadi orang dan motor ikut gelap saat masuk tempat teduh [U].

Siang-malam memakai empat panggangan: sore, hujan, senja, malam. Game mencampur dua yang terdekat. Lampu motor dan warung tetap dihitung langsung. Satu potong gang butuh 6 menit 25 detik per keadaan dan menambah sekitar 0,7 MB atlas [U]; warna cahaya pada tanaman belum termasuk.

**Keputusan:** Panggang ditambah matahari langsung. Sore dibuktikan dulu, tiga lainnya menyusul. Batal bila perpindahan antarkeadaan tampak melompat.

## 3. Fisika

Jolt 1.1.2 (MIT, sekitar 0,6 MB terkompresi) dipilih karena punya pengendali motor dan karakter. Rapier menjadi cadangan. **Keputusan** batal bila motor terasa kaku setelah disetel; gantinya model motor sederhana buatan sendiri di atas pustaka yang sama.

## 4. Anggaran

Angka gang adalah total semua tahap gambar, termasuk bayangan dan pantulan.

| | Gang uji [U] | HP menengah [T] | HP atas [T] | PC [T] |
| --- | --- | --- | --- | --- |
| Segitiga per gambar | 698 ribu | 300 ribu | 600 ribu | 2 juta |
| Perintah gambar | 129 | 150 | 250 | 600 |
| Tekstur di memori | 67 MB | 120 MB | 180 MB | 400 MB |
| Unduhan pertama | 21 MB | 25 MB | 25 MB | 25 MB |
| Resolusi | – | 1,0× | 1,5× | penuh |
| Sasaran | belum diukur | 30 fps | 30–60 fps | 60 fps |

Gang uji melebihi jatah segitiga HP menengah lebih dari dua kali. Urutan penghematan: bayangan benda diam digambar sekali saja, versi ringan untuk tanaman, pantulan hanya dekat genangan, lalu resolusi. Mutu tokoh dan teks tombol diturunkan paling akhir.

Unduhan 21 MB butuh sekitar 2,2 detik pada median seluler Indonesia 77 Mbps [H], belum termasuk penyiapan di HP.

## 5. Dunia bertahap

Petak 30×30 m [T]: petak pemain dan tetangganya rinci, sisanya versi ringan. Urutan muat: tempat berdiri, tokoh, motor, petak tetangga, suara. **Keputusan** batal bila perpindahan petak membuat gambar tersendat lebih dari 50 ms [T].

## 6. Uji di perangkat

| Uji | Lulus bila [T] | Bila gagal |
| --- | --- | --- |
| Halaman uji 30 detik, mode Penuh lalu Ringan | HP menengah ≥30 fps pada salah satu mode | Terapkan penghematan bagian 4, ukur lagi |
| 10 menit di iPhone dan Android | Tidak memuat ulang; dua menit terakhir ≤15% lebih lambat | Kurangi tekstur dan resolusi |
| Putar layar, pindah aplikasi, kembali | Lanjut dari titik terakhir | Perbaiki penyimpanan dan pemulihan |

Mesin ini tidak punya GPU. Ia membuktikan gambar, ukuran, dan fungsi, tetapi **tidak** membuktikan fps, panas, batas memori iPhone, atau rasa sentuh.

**Jalur mundur:** web dulu. Bila iPhone tetap gagal, kode yang sama dibungkus Capacitor; itu tetap mesin peramban dan butuh Mac, jadi hanya membantu layar penuh dan penyimpanan. Bila grafisnya sendiri tidak sanggup, pindah ke Godot native.

## 7. Catatan bersumber

### kondisi web, Desember 2026

- WebGPU di Safari iPhone menyala bawaan sejak iOS 26 (wiki gpuweb, suntingan 2 Okt 2026: https://github.com/gpuweb/gpuweb/wiki/Implementation-Status).
- Chrome Android: ARM/Qualcomm/Intel sejak v121 di Android 12+; Imagination sejak v139 di Android 16+; Samsung Xclipse dan lainnya BELUM (sumber sama).
- Mode kompatibilitas WebGPU sejak Chrome 146 lewat OpenGL ES 3.1, harus diminta situs (https://webgputest.com/browser-support, diperiksa situs itu 12 Des 2026).
- Bug WebKit 300782 (reload berulang karena tekanan memori) masih berstatus NEW; pelapor menulis tidak ada webglcontextlost sebelum tab dimatikan (https://bugs.webkit.org/show_bug.cgi?id=300782).
- Bug WebKit 291677: proses dimatikan pada 2025555KB saat kompilasi WASM besar di iOS 18.4; ditandai duplikat 291699 yang disebut sudah diperbaiki (https://bugs.webkit.org/show_bug.cgi?id=291677).
- Bug WebKit 239896: tab membeku bila terlalu banyak draw call WebGL tanpa flush; masih NEW (https://bugs.webkit.org/show_bug.cgi?id=239896).

### engine

- Versi npm 29 Des 2026: three 0.188.0 (MIT, 21 Des 2026), @babylonjs/core 9.40.0 (Apache-2.0), playcanvas 2.25.0 (MIT, 17 Des 2026). Sumber: registry.npmjs.org.
- Three.js r188 WebGPURenderer: WebGPU dulu, mundur otomatis ke WebGL 2; ada CSMShadowNode, GTAONode, SSRNode, TRAANode, TAAUNode, FSR1Node, LightMapper, LightProbeGrid, ImpostorAtlas, LOD transition (https://github.com/mrdoob/three.js/releases/tag/r188). Panduan resmi masih menyebut "experimental state" dan kadang WebGLRenderer lebih cepat (https://github.com/mrdoob/three.js/blob/dev/manual/pages/webgpurenderer.html).
- PlayCanvas 2.25.0: probe volume untuk cahaya tidak langsung (rilis 17 Des 2026); 2.24.0: TAA dengan upscaling, planar reflection.
- Godot 4.8 (10 Des 2026): web hanya WebGL 2 / renderer Compatibility, tanpa WebGPU; di Compatibility tidak ada TAA, SSR, FXAA, warna RGBA8 (https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html). Berkas wasm rilis tanpa thread 32,0 MB mentah, 9,63 MB terkompresi (dibaca dari paket template resmi 4.8).
- Unreal 5.9: target web EKSPERIMENTAL (WebAssembly + WebGPU), minimal iOS 27 dan Chromium 133, tanpa Nanite (https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-5-9-release-notes). Lisensi: kode mesin hanya boleh disebar sebagai kode objek, dilarang dicampur GPL/CC BY-SA (salinan EULA: https://store.steampowered.com/eula/4151420_eula_1). Pixel Streaming butuh GPU server NVENC/AMF/VideoToolbox.
- Unity 6000.7 LTS: WebGPU tidak lagi eksperimental sejak 6000.6, WebGL2 tetap bawaan; runtime hanya boleh disebar menyatu dalam proyek (https://unity.com/legal/editor-terms-of-service/software) -> bukan open source.
- PlayCanvas ProbeVolume (2.25.0): satu volume aktif, menyimpan beberapa pencahayaan (mis. waktu hari berbeda), bisa dipanggang ulang di GPU, memengaruhi objek diam dan bergerak (https://github.com/playcanvas/engine/pull/10079).

### iPhone (Safari 27.3 terbaru, 27.4 beta)

- Layar penuh untuk elemen TIDAK ada di iPhone, hanya iPad (https://caniuse.com/fullscreen; bug 206854 dan duplikatnya https://bugs.webkit.org/show_bug.cgi?id=328773, 24 Okt 2026).
- Kunci orientasi dan navigator.vibrate tidak ada di Safari (data MDN browser-compat-data v8.1.14, https://github.com/mdn/browser-compat-data).
- Wake lock: ada; di web app layar utama sejak iOS 18.4 (sumber sama).
- Sejak iOS 26 situs apa pun yang ditambah ke layar utama terbuka sebagai web app (catatan rilis Safari 26).
- Penyimpanan: dihapus setelah 7 hari tanpa interaksi; web app layar utama dikecualikan (https://webkit.org/tracking-prevention/). persist() dikabulkan secara heuristik (https://webkit.org/blog/14403/updates-to-storage-policy/).
- WASM SIMD Safari 16.4+, threads 15.2+ (butuh COOP/COEP); COEP credentialless tidak ada di Safari (data MDN).
- Safari 27.3 memperbaiki: device hilang saat memakai render bundle WebGPU, salah kompilasi shader pada sebagian perangkat, regresi unggah tekstur WebGL -> wajib uji di perangkat, versi lama masih kena.

### batas memori iPhone (PALING PENTING)

- Proses halaman (WebContent): batas lunak sekitar 1,5 GB menurut insinyur Apple (https://bugs.webkit.org/show_bug.cgi?id=277848). Log perangkat: 1536 MB lunak di iPhone 14, 2048 MB keras di iPhone 18 Pro Max (https://github.com/brycejmurrin/f1-game/issues/3675).
- Proses GPU WebKit terpisah: 300 MB lunak di iPhone 14, 600 MB di 18 Pro Max (sumber sama). Pengembang game Three.js melaporkan proses GPU dibunuh pada 300-305 MB, lalu lolos 5 dari 5 kali di iPhone 13 (iOS 27.0.1) setelah puncak turun dari 469 ke 274 MB (https://andersonmancini.dev/blog/endurance-racing-iphone-gpu-memory).
- Tiap GPUShaderModule sekitar 1,1 MB selama objeknya hidup; Three.js menyimpan semuanya (sumber sama).
- Efek CSS buram/bayangan pada HUD memakai proses GPU yang sama dan pernah ikut menjatuhkan perangkat grafis (sumber sama) -> konflik dengan antarmuka kaca gaya iOS.
- Memori grafis ikut dihitung ke halaman; WebGL endQuery bisa membuat WebKit buntu, jadi jangan pakai occlusion query/GPU timer di WebKit (https://molen.dev/guide/webkit-memory, terukur di iPhone 14 Pro Max iOS 27.2).

### fisika (ukuran diukur sendiri dari jsDelivr, gzip -9 / brotli 11)

| Pustaka | Lisensi | wasm mentah | gzip | brotli | Motor | Karakter |
| --- | --- | --- | --- | --- | --- | --- |
| jolt-physics 1.1.2 | MIT | 2,03 MB | 747 KB (+136 KB js) | 512 KB (+95 KB js) | ADA MotorcycleController | CharacterVirtual |
| @dimforge/rapier3d-simd 0.21.0 | Apache-2.0 | 3,29 MB | 1.147 KB | 836 KB | hanya raycast mobil (turunan btRaycastVehicle) | KinematicCharacterController |
| @babylonjs/havok 1.3.14 | berkas MIT, kode sumber tidak diterbitkan | 2,09 MB | 658 KB | 501 KB | tidak ada bawaan | PhysicsCharacterController (Babylon) |
| box3d.js 0.1.1 | MIT | 0,84 MB | 319 KB | 247 KB | sambungan roda saja | character mover; mesin inti baru v0.1.0 (30 Jun 2026) |

Ukuran engine (berkas min lengkap, gzip): three.webgpu + three.core 237 KB; playcanvas 773 KB; babylon.js UMD 1.977 KB; Godot 4.8 wasm 9.626 KB.

### uji langsung di VM tanpa GPU (Chrome for Testing 161, 844x390, halaman contoh resmi)

- WebGPU perangkat lunak JALAN hanya dengan: --enable-unsafe-webgpu --enable-features=Vulkan --use-vulkan=swiftshader --use-angle=swiftshader --use-webgpu-adapter=swiftshader --disable-vulkan-surface. Tanpa --disable-vulkan-surface perangkat hilang ("A valid external Instance reference no longer exists") sehingga angka 60 fps di sana PALSU (layar kosong).
- PlayCanvas shadow-cascades: WebGPU SwiftShader 9,2 fps; WebGL2 SwiftShader 10,9 fps; WebGL2 lewat lavapipe/llvmpipe 29,4 fps.
- PlayCanvas probe-volume WebGL2 SwiftShader 2,0 fps; three webgpu_instance_mesh WebGPU SwiftShader 0,7 fps; three webgl skinning 37,4 fps.
- Arti: VM cukup untuk uji gambar benar/salah, jumlah draw call, segitiga, ukuran unduhan, kebocoran memori JS. VM TIDAK bisa membuktikan fps ponsel, panas, batas memori iPhone, rasa sentuh.

### WebGL2 atau WebGPU di iPhone (menentukan pilihan engine)

- WebGL: memori tekstur dan buffer dibebankan ke halaman (batas ~1.536 MB di iPhone 14 Pro Max), proses GPU hanya 100-160 MB, puncak 218 MB (https://molen.dev/guide/webkit-memory).
- WebGPU: tekstur dan buffer juga dibebankan ke halaman (setOwnerWithIdentity di https://github.com/WebKit/WebKit/blob/main/Source/WebGPU/WebGPU/Device.mm), tetapi modul shader tidak; proses GPU mencapai 469 MB lalu dibunuh di ~300 MB (Mancini).
- Biaya jalur utama prosesor per gambar (draw call) di Three.js: WebGPU 21 mikrodetik, WebGL 7 mikrodetik; satu bingkai adegan sama 18 ms lawan 8 ms (laptop Windows NVIDIA, 27 Nov 2026, https://molen.dev/guide/rendering-backends). Proyek itu memakai WebGL sebagai bawaan.
- iPhone 14 Pro Max dengan WebGL: 20-40 fps jalan kaki 10 menit; 24-52 fps terbang 9 menit (sumber sama).
- PlayCanvas ProbeVolume (https://developer.playcanvas.com/user-manual/graphics/lighting/probe-volumes/): jalan di WebGL2, menerangi benda diam dan bergerak, tanpa UV lightmap, bisa menyimpan beberapa pencahayaan (siang, senja, malam), hasil panggang di komputer bisa dimuat di perangkat apa pun. L1, satu volume aktif, bawaan RGBA16F.
- Hitungan sendiri: blok 120x90 m, jarak probe 2 m mendatar, 4 lapis = 60x45x4 = 10.800 probe x 24 byte = 259 KB memori GPU.

### Indonesia dan anggaran

- StatCounter November 2026, Indonesia (https://gs.statcounter.com/os-market-share/mobile/indonesia): Android 78,79%, iOS 21,18%. Versi iOS 26 ke atas 66,23% pemakai iOS (https://gs.statcounter.com/ios-version-market-share/mobile-tablet/indonesia); Android 12 ke atas 80,34% (https://gs.statcounter.com/android-version-market-share/mobile-tablet/indonesia). Hitungan sendiri: WebGPU paling banyak menjangkau 0,2118x66,23 + 0,7879x80,34 = 77% HP, sebelum dikurangi GPU yang tidak didukung.
- Ookla November 2026: median seluler Indonesia 77,11 Mbps, internet tetap 56,21 Mbps (https://www.speedtest.net/global-index/indonesia).
- PlayCanvas: 100-200 draw call sasaran kasar HP kelas bawah; PC atas ribuan pada 60 fps (https://developer.playcanvas.com/user-manual/optimization/guidelines/).
- Epic: maks 700 draw call dan 500 ribu segitiga per pandangan untuk 30 fps di iPad 4/iPad Air, aplikasi native (https://dev.epicgames.com/documentation/en-us/unreal-engine/performance-guidelines-for-mobile-devices-in-unreal-engine).
- PlayCanvas shadowBounds: bayangan tajam di kotak kecil sekitar karakter, bagian lain dipanggang (https://developer.playcanvas.com/user-manual/graphics/lighting/shadows/).
- Basis Universal v2.5 (Apache-2.0): satu berkas KTX2 diubah ke ASTC, ETC2, BC7 (https://github.com/BinomialLLC/basis_universal). meshoptimizer v1.3 (25 Sep 2026).
- PlayCanvas WebGL2 menangani webglcontextlost dan webglcontextrestored sendiri (webgl-graphics-device.js v2.25.0).
- AudioContext punya keadaan "interrupted" (https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/state); harus dibuat atau dilanjutkan dari sentuhan (https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API/Best_practices).
- Godot: ekspor iOS wajib dari macOS dengan Xcode (https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html). Capacitor 9.2.1 MIT, butuh Xcode 27+, memakai WKWebView (https://capacitorjs.com/docs/ios).
