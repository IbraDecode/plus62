# 62 | Interaksi: HP dan komputer

Status: selesai, 29 Desember 2026. Kode S menunjuk tabel sumber, [H] hitungan sendiri, [T] target sendiri yang belum diuji. Ukuran dalam pt, sama dengan px CSS.

## 1. Pedoman Apple

| Hal | Angka |
| --- | --- |
| Tombol sering / jarang dipakai | minimal 44×44 / 28×28 [S1] |
| Teks iPhone / Mac | 17 / 13, minimum 11 / 10 [S2] |
| Jarak tombol berbingkai / polos | sekitar 12 / 24 [S3] |
| Gerak | 30–60 gambar per detik (fps); efek gerak bisa dimatikan [S4] |

Tata letak mengikuti ruang yang tersedia, bukan jenis perangkat [S5]. Warna aksen dan kaca buram (Liquid Glass) dipakai hemat [S6] [S7]. Getaran hanya pelengkap [S8]; Safari iPhone tidak mendukungnya [S9].

**Keputusan:** Pakai ukuran dan perilaku Apple, bukan rupanya. Saat dunia bergerak, panel memakai #101116 72% tanpa buram; buram hanya saat jeda. Alasannya, teks gading tetap terbaca di langit putih (6,9:1 [H]), dan satu situs 3D naik dari 29 ke 61 fps setelah buramnya dilepas [S10]. Batal bila di HP fisik biaya buram di bawah 1 ms per gambar [T].

## 2. Batas hukum gaya iOS

- Huruf San Francisco tidak boleh ditanam di perangkat lunak [S11]; SF Symbols hanya untuk aplikasi di produk Apple [S12].
- App Store melarang emoji Apple dan antarmuka yang mirip membingungkan dengan milik Apple [S13]. Dynamic Island adalah merek dagang [S14].
- Paten desain beranda iPhone tercatat kedaluwarsa [S15], tetapi risiko merek tetap ada. Hukum Indonesia dan lisensi bunyi sistem Apple belum terverifikasi.

Boleh terasa sama: lembar dari bawah, judul besar, sudut membulat, gerak pegas singkat, satu warna aksen. Dilarang: tiruan iPhone [S16], garis beranda, serta ikon, bunyi, dan wallpaper Apple.

**Keputusan:** Inter untuk teks [S17], Plus Jakarta Sans untuk judul [S18], ikon sendiri berbasis Phosphor [S19], bunyi dari Kenney [S20]. Alasannya, lisensi OFL, MIT, dan CC0 mengizinkan penyebaran ulang. Batal hanya bila ahli hukum menyatakan sebaliknya.

## 3. Kontrol

**Jalan kaki:** tuas muncul di tempat jempol kiri mendarat, dorong sampai tepi untuk lari; geser di kanan untuk kamera [S1]. Satu tombol aksi berlabel kata kerja, misalnya "Ngobrol", muncul dalam jarak 1,5 meter [T].

| Setir motor | Kekuatan | Kelemahan | Putusan |
| --- | --- | --- | --- |
| Tuas | Halus; terbaik bagi pemula dalam uji 24 anak [S21] | Menutup sudut kiri | Bawaan |
| Dua tombol | Mudah dijelaskan | Kaku; paling menuntut lirikan [S22] | Cadangan |
| Miring | Lebih jarang memicu mabuk daripada sentuh [S23] | Kurang tepat [S22]; perlu izin [S24] | Pilihan |
| Geser | Layar bersih | Berebut dengan kamera | Ditolak |

- **Gas dan Rem** ditahan jempol kanan; **Klakson** di atas Gas.
- **Mundur:** setelah berhenti, lepas lalu tekan Rem lagi; kaki mendorong, maksimal 5 km/jam [T].
- **Turun** muncul di bawah 3 km/jam [T].
- **Lampu** otomatis, karena lampu utama motor wajib menyala siang hari [S25]; tombol lampu jauh muncul saat gelap.
- **Keseimbangan:** motor tegak sendiri, miring maksimal 25° [T], tidak jatuh karena pelan.

Komputer: WASD bergerak, Shift lari, mouse kamera, E aksi, Spasi rem, H klakson, L lampu, M peta, P HP, Esc jeda.

**Keputusan:** Bawaan tuas setir; cadangan dua tombol. Alasannya, jempol kiri memakai satu kebiasaan untuk berjalan dan berkendara. Batal bila di HP fisik dua tombol mengurangi tabrakan minimal 20% [T].

## 4. Tata letak

Kontrol berjarak 12 dari area aman (atas 8), minimal 24 dari tepi samping dan 16 dari bawah; di tablet 18% tinggi layar. Tabel berisi jarak tepi samping / bawah [H] dengan area aman iPhone 14 [S26]; area aman tablet belum terverifikasi.

| Elemen (ukuran) | 390×844 | 844×390 | 1180×820 |
| --- | --- | --- | --- |
| Tuas (112), posisi awal | 24 / 46 | 59 / 33 | 24 / 148 |
| Gas (76), Aksi (64) | 24 / 46 | 59 / 33 | 24 / 148 |
| Rem (64) | 112 / 46 | 151 / 33 | 116 / 148 |
| Klakson (48) | 38 / 134 | 73 / 121 | 38 / 236 |
| Turun, lampu jauh (48) | 120 / 122 | 159 / 109 | 124 / 224 |
| Jeda kiri, ikon HP kanan (44) | 24 / atas 55 | 59 / atas 12 | 24 / atas 32 |
| Kecepatan (72×36) | 44 / 170 | tengah / 33 | tengah / 148 |
| Percakapan (lebar) | 342, di atas kontrol | 434 | 760 |

```text
844×390, naik motor                      * saat berhenti
┌──────────────────────────────────────────────────────┐
│   (Jeda)                                      (HP)*  │
│                                                      │
│    ╭──────╮                      (Turun)* (Klakson)  │
│    │ Tuas │     teks percakapan                      │
│    ╰──────╯        24 km/jam        (Rem)  ( GAS )   │
└──────────────────────────────────────────────────────┘
```

Di 1440×900 hanya ada Jeda dan ikon HP di sudut atas, kecepatan di tengah bawah (jarak 24), dan petunjuk "E Naik" di dekat objek.

Selalu tampil: Jeda, dan ikon HP saat tidak melaju. Sisanya muncul bila perlu [S1], tanpa peta mini. Zona jempol: tombol motor 20–37 mm dari sudut kanan bawah [H]. Sasaran yang disarankan, 9,2–9,6 mm [S27], setara 56–58 pt [H].

**Keputusan:** Rancang dulu untuk tinggi 340 mendatar dan 664 tegak, karena hanya itu ruang tab Safari di iPhone 14 [S28]; batas terendah 300. Situs di iPhone tidak bisa layar penuh [S29], kecuali dipasang ke layar utama [S30]. Batal bila game menjadi aplikasi native, bukan situs.

## 5. HP dalam game

- **Bentuk:** perangkat orisinal yang dibuka sebagai lembar. Miniatur utuh di layar mendatar menyusutkan teks 17 menjadi 6,4 [H].
- **Ukuran [T]:** tegak selebar layar, menyisakan 96 di atas untuk dunia; mendatar panel kanan 360; tablet dan komputer 400×680.
- **Layar kunci** hanya muncul bila ada kabar: jam, satu kabar, tombol "Buka", tanpa PIN.
- **Beranda:** Peta, Pesan, Kamera, Dompet, Musik, Pengaturan. Yang belum berfungsi disembunyikan.
- **Alur:** satu ketukan membuka; bilah bawah selalu berisi Kembali, Beranda, Tutup.
- **Kabar:** maksimal satu spanduk per tiga menit [T], tanpa bunyi, angka merah, atau tenggat; tidak muncul saat melaju.

**Keputusan:** Dunia tetap berjalan, karakter berdiri aman, dan HP tidak bisa dibuka saat motor melaju. Alasannya, HP adalah alat pemain, bukan pemberi perintah, dan telepon mengganggu konsentrasi pengemudi [S31]. Pilihan "jeda saat HP terbuka" tersedia, dan menjadi bawaan bila 2 dari 6 pemain uji merasa ketinggalan [T].

## 6. Layar sistem

| Keadaan | Teks | Tombol |
| --- | --- | --- |
| Muat awal | "Menyiapkan halaman kos… {x} dari {y} MB." Lalu: "Sudah bisa main, detail menyusul." | Main |
| Lanjut main | "Terakhir di depan warung, sore hari." | Lanjut · Mulai baru |
| Pengaturan | Kontrol, Kamera, Tampilan, Suara, Teks, Simpanan. "Kurangi gerak: kamera lebih tenang." "Mode ringan: lebih lancar, detail berkurang." | Kembalikan ke awal |
| Jeda | "Dijeda. Dunia menunggu di sini." | Lanjut · Pengaturan · Simpan dan keluar |
| Izin suara | "Main dengan suara? Ada hujan, motor, dan obrolan warga." | Dengan suara · Tanpa suara |
| Putar perangkat | "Naik motor lebih leluasa kalau layar diputar mendatar." | Mengerti |
| Gambar terhenti | "Gambar terhenti sebentar. Posisimu aman." Setelah 5 detik: "Muat ulang untuk lanjut dari titik terakhir." | Muat ulang |
| Tab tertutup sendiri | "Halaman tadi tertutup sendiri. Lanjut dengan mode ringan?" | Mode ringan · Seperti tadi |
| Koneksi putus | "Internet terputus. Kamu tetap bisa main di area ini." | – |
| Panas, baterai | "Gerak mulai tersendat. Pakai mode ringan?" "Baterai tinggal 15%. Permainan sudah disimpan." | Pakai · Nanti |
| Simpan gagal | "Belum tersimpan. Ruang simpan di perangkat ini penuh atau dibatasi browser." | Coba lagi · Unduh salinan |

Suara umumnya baru boleh berbunyi setelah layar disentuh [S32]. Safari tidak memberi data baterai [S9], jadi di iPhone mode ringan ditawarkan saat gambar mulai tersendat.

**Keputusan:** Saat bermain, hanya gambar terhenti yang menghentikan game; pesan lain berupa spanduk kecil yang tidak menyalahkan [S33]. Game berjeda saat ditinggal [S34] dan menyimpan tiap 30 detik [T], karena Safari dilaporkan bisa memuat ulang tab tanpa peringatan [S35] dan menghapus simpanan situs yang lama tidak dibuka [S36]. Teks diganti bila pemain uji salah memahaminya.

## 7. Aksesibilitas wajib versi pertama

1. **Kontras:** teks dan ikon 4,5:1 [S3], mode kontras tinggi 7:1 [S37]. Jingga hanya menjadi bidang bertulisan hitam; tulisan jingga di atas gading memakai #C93510 (4,8:1 [H]).
2. **Ukuran teks:** baku 17, bisa 200%. Minimum Xbox untuk ponsel [S38] setara 27,6 [H], baru tercapai pada sekitar 165%.
3. **Percakapan:** teks menyala sejak awal, dengan nama pembicara dan latar; 17 di HP, 20 di komputer; maksimal 40 huruf dan dua baris [S39] [S40].
4. **Kurangi gerak:** mengikuti setelan perangkat, plus sakelar sendiri.
5. **Kurangi transparansi:** panel pekat penuh, lewat sakelar di game karena Safari belum meneruskan setelannya [S9].
6. **Buta warna:** arti selalu disertai bentuk atau kata [S41].
7. **Satu tangan:** gas otomatis, lalu satu tuas untuk belok dan rem.
8. **Ubah tombol:** keyboard, sisi kontrol, dan ukuran; tidak ada kewajiban menekan dua tombol bersamaan [S42].

Orientasi tidak dikunci [S43], miring punya pengganti [S44], kilatan maksimal tiga per detik [S45].

**Keputusan:** Delapan butir ini syarat rilis, karena semuanya memengaruhi tata letak sejak awal. Sebuah butir hanya diganti bila pemain yang membutuhkannya menunjukkan cara yang lebih baik.

## 8. Kenyamanan kamera

| Layar | Bidang pandang tegak [T] | Mendatar [H] |
| --- | --- | --- |
| HP mendatar | 45° | 84–90° |
| HP tegak | 65° | 33–41° |
| Tablet mendatar | 50° | 68° |
| Komputer | 55° | 80° |

- Mendatar dibatasi 90°, karena sudut sebesar itu dapat melengkungkan gambar dan memicu mabuk [S46]. Bukti [S47] dan pedoman [S48] tidak seragam, jadi penggeser ±10° wajib ada.
- Cakrawala tetap datar walau motor miring [S46]. Goyangan, ayunan langkah, dan buram gerak mati sejak awal [S49] [S50].
- Saat berbelok, kamera mengejar maksimal 45° per detik [T], di bawah 60° yang paling memabukkan dalam uji drum [S51], kecuali arah jalan hampir keluar layar. Setelah digeser pemain, kamera menunggu 1,5 detik [T].

**Keputusan:** Kamera datar, tenang, dan milik pemain. Alasannya, 42–56% peserta satu uji game konsol mengalami mabuk [S52], sedangkan pengemudi lebih jarang mabuk daripada penonton [S53]. Angka diganti bila uji mabuk di bagian 9 gagal.

## 9. Matriks uji

Ambang tanpa sumber adalah [T].

| Emulasi Chromium [S54] | Lulus bila |
| --- | --- |
| 320×454, 360×560, 390×664, 390×844, 640×300, 844×340, 844×390, 820×1180, 1180×820, 1440×900; teks 100% dan 200% | Tidak ada yang tumpang tindih, terpotong, atau keluar area aman |
| Tiga jari, sentuhan batal, keyboard, mouse | Gas berhenti saat jari terangkat; menu bisa dipakai tanpa mouse |
| Putar layar saat melaju, pindah tab | Posisi tetap; game berjeda |
| Konteks grafis hilang [S55], tab mati, penyimpanan penuh, internet putus | Teks bagian 6 muncul; pulih ≤5 detik; kemajuan hilang ≤30 detik |
| Kontras, buta warna, kurangi gerak | Sesuai bagian 7; goyangan nol |

| Wajib di perangkat fisik | Lulus bila |
| --- | --- |
| 10 menit di iPhone, Android, tablet, termasuk telepon masuk | Tidak memuat ulang sendiri; suara kembali |
| Kelancaran dan panas | 95% gambar ≤33,3 ms di HP, ≤16,7 ms di PC; dua menit terakhir ≤15% lebih lambat |
| 100 tekanan tombol motor | ≥95 tepat |
| Rekaman 240 fps | Layar bereaksi ≤100 ms [S56] |
| 6 pemain baru tanpa penjelasan | 5 bisa naik, belok, mundur, parkir dalam 2 menit |
| Skala mabuk 0–20 tiap menit [S57] | Tidak ada nilai ≥7 dalam 10 menit |

**Keputusan:** Tautan baru dibagikan setelah uji emulasi lulus, ditambah uji fisik di satu iPhone dan satu Android. Alasannya, emulasi tidak meniru prosesor HP [S58] dan VM tanpa GPU tidak bisa mengukur kelancaran. Bila pengujinya hanya pemilik, dua baris terakhir dicatat sebagai pendapat satu orang. Ambang berubah bila HP sasaran berubah.

## Sumber

Semua tautan dibuka 29 Desember 2026. Halaman pedoman Apple dibaca lewat data JSON resminya. "Abstrak" berarti hanya ringkasan makalah yang terbaca; abstrak PubMed dibaca lewat layanan data NCBI.

| Kode | Tautan | Isi yang dipakai |
| --- | --- | --- |
| S1 | https://developer.apple.com/design/human-interface-guidelines/game-controls | Ukuran 44×44 dan 28×28, tuas mengambang, geser kamera, menu di atas, tombol disembunyikan bila tidak berguna |
| S2 | https://developer.apple.com/design/human-interface-guidelines/designing-for-games | Tabel ukuran teks dan tombol untuk tiap sistem |
| S3 | https://developer.apple.com/design/human-interface-guidelines/accessibility | Jarak 12 dan 24, kontras, teks bisa dibesarkan 200% |
| S4 | https://developer.apple.com/design/human-interface-guidelines/motion | 30–60 fps yang stabil; gerak bersifat opsional |
| S5 | https://developer.apple.com/design/human-interface-guidelines/layout | Diperbarui 9 September 2026 |
| S6 | https://developer.apple.com/design/human-interface-guidelines/color | Warna dipakai hemat, terutama pada tombol utama |
| S7 | https://developer.apple.com/design/human-interface-guidelines/materials | Liquid Glass untuk lapisan kontrol; varian bening di latar terang perlu peredup 35%. Dengan warna kita, 35% hanya memberi 2,1:1 [H] |
| S8 | https://developer.apple.com/design/human-interface-guidelines/playing-haptics | Getaran opsional |
| S9 | https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/Navigator.json | Data MDN: Safari tanpa getaran dan tanpa data baterai. Setelan transparansi dari https://raw.githubusercontent.com/mdn/browser-compat-data/main/css/at-rules/media.json |
| S10 | https://dimensa.dev/en/backdrop-filter-performance | Pengukuran satu situs, bukan uji umum |
| S11 | https://developer.apple.com/fonts/ | "You may not embed the Apple Font in any software programs or other products" |
| S12 | https://www.apple.com/legal/sla/docs/xcode.pdf | Pasal 2.10: "solely for the purpose of developing Applications for Apple-branded products" |
| S13 | https://developer.apple.com/app-store/review/guidelines/ | Pasal 5.2.5; berlaku bila game masuk App Store |
| S14 | https://www.apple.com/legal/intellectual-property/trademark/appletmlist.html | Daftar merek dagang Apple |
| S15 | https://patents.google.com/patent/USD604305S1/en | Paten desain Amerika Serikat, terbit 17 November 2009 |
| S16 | https://www.apple.com/legal/intellectual-property/guidelinesfor3rdparties.html | Gambar produk Apple harus foto asli, bukan gambar buatan |
| S17 | https://raw.githubusercontent.com/rsms/inter/master/LICENSE.txt | OFL 1.1, tanpa nama huruf yang dilindungi |
| S18 | https://raw.githubusercontent.com/tokotype/PlusJakartaSans/master/OFL.txt | OFL 1.1, tanpa nama huruf yang dilindungi |
| S19 | https://raw.githubusercontent.com/phosphor-icons/core/main/LICENSE | MIT |
| S20 | https://kenney.nl/assets/interface-sounds | CC0, 100 berkas |
| S21 | https://doi.org/10.1145/3341215.3356302 | Abstrak lewat OpenAlex: balap 2D, lima skema kontrol |
| S22 | https://matthiasbaldauf.com/publications/Baldauf15a.pdf | Ponsel dipakai mengendalikan layar lain, jadi konteksnya tidak sama persis |
| S23 | https://pubmed.ncbi.nlm.nih.gov/24504199/ | Abstrak: game di tablet |
| S24 | https://developer.mozilla.org/en-US/docs/Web/API/DeviceOrientationEvent/requestPermission_static | Izin sensor gerak harus dipicu sentuhan pemain |
| S25 | https://jdih.kemenkeu.go.id/api/download/fulltext/2009/22TAHUN2009UU.htm | UU 22/2009 pasal 107 ayat 2 |
| S26 | https://useyourloaf.com/blog/iphone-14-screen-sizes/ | Tegak: atas 47, bawah 34. Mendatar: sisi 47, bawah 21 |
| S27 | https://doi.org/10.1145/1152215.1152260 | Abstrak lewat OpenAlex: uji jempol satu tangan |
| S28 | https://raw.githubusercontent.com/microsoft/playwright/v1.66.1/packages/isomorphic/deviceDescriptorsSource.json | Profil uji, bukan pengukuran saya di perangkat: iPhone 14 390×664 dan 750×340 (lebar tanpa sisi area aman). Pixel 10 mendatar hanya setinggi 308 |
| S29 | https://raw.githubusercontent.com/Fyrd/caniuse/main/features-json/fullscreen.json | Data caniuse: sampai iOS 27.3 hanya iPad |
| S30 | https://webkit.org/blog/17333/webkit-features-in-safari-26-0/ | Sejak iOS 26, situs di layar utama terbuka sebagai aplikasi web |
| S31 | https://jdih.kemenkeu.go.id/api/download/fulltext/2009/22TAHUN2009UUPenjel.htm | Penjelasan pasal 106 ayat 1: telepon termasuk hal yang mengganggu konsentrasi |
| S32 | https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Autoplay | Suara diblokir sebelum ada interaksi, kecuali situs diizinkan khusus |
| S33 | https://developer.apple.com/design/human-interface-guidelines/writing | Pesan galat tidak menyalahkan dan menjelaskan jalan keluar |
| S34 | https://developer.apple.com/design/human-interface-guidelines/going-full-screen | Game berjeda otomatis saat ditinggal |
| S35 | https://bugs.webkit.org/show_bug.cgi?id=300782 | Laporan pengguna, status masih baru |
| S36 | https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/ | Setelah tujuh hari pemakaian Safari tanpa interaksi dengan situs; aplikasi di layar utama dihitung terpisah |
| S37 | https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102 | 4,5:1, 3:1 untuk yang besar, 7:1 untuk kontras tinggi |
| S38 | https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-101-text-display | 18 px pada 100 DPI untuk ponsel |
| S39 | https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-104-subtitles-captions | 40 huruf, dua baris, kadang tiga |
| S40 | https://gameaccessibilityguidelines.com/if-any-subtitles-captions-are-used-present-them-in-a-clear-easy-to-read-way/ | Minimal 46 px pada 1080p, bawaan atau lewat pilihan; setara 38 px di tinggi 900 [H], tercapai dari 20 px dengan pembesaran 200%. Maksimal 40 huruf, dua baris |
| S41 | https://gameaccessibilityguidelines.com/full-list/ | Informasi penting tidak hanya lewat warna |
| S42 | https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107 | Masukan tunggal, tombol bisa dipetakan ulang |
| S43 | https://raw.githubusercontent.com/w3c/wcag/main/guidelines/sc/21/orientation.html | WCAG 1.3.4 |
| S44 | https://raw.githubusercontent.com/w3c/wcag/main/guidelines/sc/21/motion-actuation.html | WCAG 2.5.4 |
| S45 | https://raw.githubusercontent.com/w3c/wcag/main/guidelines/sc/20/three-flashes-or-below-threshold.html | WCAG 2.3.1 |
| S46 | https://media.gdcvault.com/gdc05/slides/GD_Haigh-Hutchinson_FundamentalsReal-TimeCameraDesign2.pdf | Makalah GDC 2005; catatan sudut 90° ditulis untuk kamera orang pertama |
| S47 | https://pubmed.ncbi.nlm.nih.gov/20042182/ | Abstrak: hasil berlawanan dengan dugaan peneliti |
| S48 | https://gameaccessibilityguidelines.com/if-the-game-uses-field-of-view-3d-engine-only-set-an-appropriate-default-for-the-expected-viewing-environment/ | Lazimnya 60° untuk TV dan 90° untuk monitor |
| S49 | https://gameaccessibilityguidelines.com/avoid-or-provide-option-to-disable-any-difference-between-controller-movement-and-camera-movement/ | Kamera yang bergerak di luar kendali pemain memicu mabuk |
| S50 | https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-117-visual-distractions-motion | Goyangan, ayunan, dan buram gerak bisa dimatikan |
| S51 | https://pubmed.ncbi.nlm.nih.gov/2730483/ | Abstrak: 60 peserta; gejala naik sampai 60° per detik dan turun lagi pada 90° |
| S52 | https://pubmed.ncbi.nlm.nih.gov/18516842/ | Abstrak: 40 mahasiswa, sampai 50 menit |
| S53 | https://doi.org/10.1037/a0024097 | Abstrak lewat OpenAlex: kendaraan virtual |
| S54 | https://raw.githubusercontent.com/ChromeDevTools/devtools-protocol/master/json/browser_protocol.json | Perintah meniru area aman, sentuhan, buta warna, kuota, dan jaringan |
| S55 | https://developer.mozilla.org/en-US/docs/Web/API/WEBGL_lose_context/loseContext | Meniru hilangnya konteks grafis |
| S56 | https://web.dev/articles/rail | Respons sampai 100 ms terasa langsung |
| S57 | https://pubmed.ncbi.nlm.nih.gov/21901938/ | Abstrak: skala mabuk cepat, 126 peserta |
| S58 | https://developer.chrome.com/docs/devtools/device-mode | Emulasi hanya perkiraan awal |

[S1]: https://developer.apple.com/design/human-interface-guidelines/game-controls
[S2]: https://developer.apple.com/design/human-interface-guidelines/designing-for-games
[S3]: https://developer.apple.com/design/human-interface-guidelines/accessibility
[S4]: https://developer.apple.com/design/human-interface-guidelines/motion
[S5]: https://developer.apple.com/design/human-interface-guidelines/layout
[S6]: https://developer.apple.com/design/human-interface-guidelines/color
[S7]: https://developer.apple.com/design/human-interface-guidelines/materials
[S8]: https://developer.apple.com/design/human-interface-guidelines/playing-haptics
[S9]: https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/Navigator.json
[S10]: https://dimensa.dev/en/backdrop-filter-performance
[S11]: https://developer.apple.com/fonts/
[S12]: https://www.apple.com/legal/sla/docs/xcode.pdf
[S13]: https://developer.apple.com/app-store/review/guidelines/
[S14]: https://www.apple.com/legal/intellectual-property/trademark/appletmlist.html
[S15]: https://patents.google.com/patent/USD604305S1/en
[S16]: https://www.apple.com/legal/intellectual-property/guidelinesfor3rdparties.html
[S17]: https://raw.githubusercontent.com/rsms/inter/master/LICENSE.txt
[S18]: https://raw.githubusercontent.com/tokotype/PlusJakartaSans/master/OFL.txt
[S19]: https://raw.githubusercontent.com/phosphor-icons/core/main/LICENSE
[S20]: https://kenney.nl/assets/interface-sounds
[S21]: https://doi.org/10.1145/3341215.3356302
[S22]: https://matthiasbaldauf.com/publications/Baldauf15a.pdf
[S23]: https://pubmed.ncbi.nlm.nih.gov/24504199/
[S24]: https://developer.mozilla.org/en-US/docs/Web/API/DeviceOrientationEvent/requestPermission_static
[S25]: https://jdih.kemenkeu.go.id/api/download/fulltext/2009/22TAHUN2009UU.htm
[S26]: https://useyourloaf.com/blog/iphone-14-screen-sizes/
[S27]: https://doi.org/10.1145/1152215.1152260
[S28]: https://raw.githubusercontent.com/microsoft/playwright/v1.66.1/packages/isomorphic/deviceDescriptorsSource.json
[S29]: https://raw.githubusercontent.com/Fyrd/caniuse/main/features-json/fullscreen.json
[S30]: https://webkit.org/blog/17333/webkit-features-in-safari-26-0/
[S31]: https://jdih.kemenkeu.go.id/api/download/fulltext/2009/22TAHUN2009UUPenjel.htm
[S32]: https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Autoplay
[S33]: https://developer.apple.com/design/human-interface-guidelines/writing
[S34]: https://developer.apple.com/design/human-interface-guidelines/going-full-screen
[S35]: https://bugs.webkit.org/show_bug.cgi?id=300782
[S36]: https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/
[S37]: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102
[S38]: https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-101-text-display
[S39]: https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-104-subtitles-captions
[S40]: https://gameaccessibilityguidelines.com/if-any-subtitles-captions-are-used-present-them-in-a-clear-easy-to-read-way/
[S41]: https://gameaccessibilityguidelines.com/full-list/
[S42]: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107
[S43]: https://raw.githubusercontent.com/w3c/wcag/main/guidelines/sc/21/orientation.html
[S44]: https://raw.githubusercontent.com/w3c/wcag/main/guidelines/sc/21/motion-actuation.html
[S45]: https://raw.githubusercontent.com/w3c/wcag/main/guidelines/sc/20/three-flashes-or-below-threshold.html
[S46]: https://media.gdcvault.com/gdc05/slides/GD_Haigh-Hutchinson_FundamentalsReal-TimeCameraDesign2.pdf
[S47]: https://pubmed.ncbi.nlm.nih.gov/20042182/
[S48]: https://gameaccessibilityguidelines.com/if-the-game-uses-field-of-view-3d-engine-only-set-an-appropriate-default-for-the-expected-viewing-environment/
[S49]: https://gameaccessibilityguidelines.com/avoid-or-provide-option-to-disable-any-difference-between-controller-movement-and-camera-movement/
[S50]: https://docs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-117-visual-distractions-motion
[S51]: https://pubmed.ncbi.nlm.nih.gov/2730483/
[S52]: https://pubmed.ncbi.nlm.nih.gov/18516842/
[S53]: https://doi.org/10.1037/a0024097
[S54]: https://raw.githubusercontent.com/ChromeDevTools/devtools-protocol/master/json/browser_protocol.json
[S55]: https://developer.mozilla.org/en-US/docs/Web/API/WEBGL_lose_context/loseContext
[S56]: https://web.dev/articles/rail
[S57]: https://pubmed.ncbi.nlm.nih.gov/21901938/
[S58]: https://developer.chrome.com/docs/devtools/device-mode
