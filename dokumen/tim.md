# Tim dan aturan kerja

| Peran | Memegang | Tugas |
| --- | --- | --- |
| Ketua | semua, penggabungan | Keputusan dan pemeriksaan akhir |
| Dunia | `alat/blok.py`, `alat/denah.py`, `alat/panggang.py`, `alat/bakar.py`, `game/bahan/`, `game/skrip/dunia/` | Blok, tanaman, cahaya, tampilan |
| Karakter dan motor | `alat/orang.py`, `alat/gerak.py`, `alat/tokoh.py`, `alat/motor*.py` | Warga, animasi, kendaraan |
| Gameplay | `game/skrip/main/` | Gerak, kamera, kontrol, interaksi |
| UI dan audio | `game/skrip/ui/`, `game/ui/`, `game/suara/` | Tampilan, HP dalam game, suara |
| Infrastruktur | `.github/`, `awan/`, `alat/bangun.sh` | Build, rilis, Cloudflare |
| Penguji | `uji/` | Mencari bug dan mengukur; tidak ikut membuat |

## Aturan

1. Paling banyak tiga agen jalan bersamaan. Hasil disimpan bertahap.
2. Tiap peran hanya mengubah berkasnya sendiri. Perubahan di luar itu diminta lewat ketua.
3. Setiap perubahan yang lolos uji langsung di-commit dan di-push. `main` selalu bisa dijalankan; pekerjaan besar lewat cabang.
4. Force push hanya sekali, untuk mengganti versi 0.1.
5. Kunci, kata sandi, dan data pribadi tidak pernah masuk repo.
6. Setiap aset baru dicatat sumber, pembuat, dan lisensinya di `aset/SUMBER.json`. Hanya CC0, MIT, CC BY, dan OFL.
7. Laporan menyebut apa yang diuji dan apa yang belum.
