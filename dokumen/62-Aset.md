# 62 | Aset: sumber, lisensi, hasil uji alat

Status: selesai, 29 Desember 2026. [U] diukur sendiri, [T] target.

## 1. Sumber yang boleh dipakai

| Kebutuhan | Sumber | Lisensi | Kewajiban |
| --- | --- | --- | --- |
| Bahan, langit, benda | [Poly Haven](https://polyhaven.com/license), [ambientCG](https://docs.ambientcg.com/license/) | CC0 | Tidak ada; pembuat tetap dicatat |
| Tokoh utama | [MPFB](https://github.com/makehumancommunity/mpfb2/blob/master/LICENSE.md) | Aset inti CC0, alatnya GPLv3 | Periksa tiap paket; sebagian CC BY |
| Orang di kejauhan | [Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox) | MIT | Sertakan lisensi |
| Gerak jalan dan lari | [100STYLE](https://zenodo.org/record/8127870) | CC BY 4.0 | Sebut "The 100STYLE Dataset - Ian Mason" |
| Suara | [Freesound](https://freesound.org/help/faq) | Hanya CC0 dan CC BY | Sebut pembuat untuk CC BY |
| Huruf | Inter, Plus Jakarta Sans, Oswald, Kalam | OFL 1.1 | Sertakan lisensi |

Ditolak: MetaHuman (lisensinya tidak cocok dengan open source penuh), foto KartaView dan Commons sebagai tekstur, serta suara non-komersial.

## 2. Hasil uji alat [U]

| Bagian | Hasil |
| --- | --- |
| Gang | 573 objek, 278 ribu segitiga; 74,8 MB menjadi 16 MB setelah kompresi |
| Cahaya | Panggang 6 menit 25 detik di 8 inti prosesor |
| Warna | Selisih rata-rata tabel warna dari Blender 0,08% |
| Tokoh | 53 tulang, 34 ribu segitiga, 3,2 MB, lima gerakan |
| Gerak | 8–16 KB per gerakan; sambungan putaran jalan 3,8° |
| Motor | Rancangan sendiri, 45 ribu segitiga, 0,28 MB; setang, roda, dan ayunan belakang terpisah |
| Peramban | Tampil benar di Chromium dan WebKit |

## 3. Yang masih kurang

1. Rambut tokoh terlihat seperti topi abu-abu dari belakang. Perlu rambut berlapis.
2. Belum ada pakaian Indonesia: sarung, kopiah, jilbab, helm. Dibuat sendiri.
3. Bagian depan motor dan celah antarpanelnya masih kaku; angka plat rusak saat diringankan.
4. Gerakan "tua" dan "lari" belum mulus di sambungannya (22° dan 24°).
5. Gerak khusus belum ada sumbernya: naik motor, jongkok, menggulung terpal. Dibuat dengan pose dan pengunci tangan-kaki.
6. Kabel tipis tampak putus-putus di pantulan.
7. Rekaman azan Indonesia berlisensi jelas belum ditemukan. Sebaiknya direkam sendiri dengan izin.

## 4. Suara awal

Calon yang ditemukan lewat saringan CC0/CC BY; lisensi tiap berkas diperiksa lagi saat diunduh: motor 125 cc (`3bagbrew/574325`), hujan di atap seng (`VMan533/477336`), menggoreng di wajan (`soundofsong/679946`), kompresor (`Dan_AudioFile/610063`), gamelan Masjid Gedhe Mataram (`jaybaeta/663043`; ini Mataram Yogyakarta, jadi bukan suasana Lombok).

**Keputusan:** Aset bebas untuk bahan dan benda umum, buatan sendiri untuk semua yang membuat tempat ini terbaca Lombok. Tiap aset wajib tercatat sumber, pembuat, dan lisensinya sebelum masuk repo. [CC0 tidak menghapus hak merek dan potret](https://creativecommons.org/publicdomain/zero/1.0/deed.en), jadi merek dan wajah tetap diperiksa.
