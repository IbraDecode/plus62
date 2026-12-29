# +62

Dunia terbuka Indonesia, dimulai dari satu blok di Mataram, Lombok. Dibuat oleh **Anomalyid By Ibra Software**.

**Status: fondasi versi native.** Aplikasinya sudah terbangun untuk Android, Windows, Linux, macOS, dan web, tetapi isinya baru adegan uji. Blok Mataram, warga, dan motor sedang dipindahkan ke mesin baru. Perkembangannya ada di [dokumen/status.md](dokumen/status.md).

## Menjalankan

Perlu [Godot 4.8](https://godotengine.org/download/archive/4.8-stable/). Buka folder `game/`, lalu tekan F5.

Membangun semua platform:

```bash
./alat/bangun.sh Android Windows Linux macOS Web
```

Untuk Android, siapkan JDK 17, Android SDK 36 dengan build-tools 36.1.0, dan kunci penanda tangan milikmu sendiri lewat variabel `GODOT_ANDROID_KEYSTORE_RELEASE_*`.

## Isi repo

| Folder | Isi |
| --- | --- |
| `game/` | Proyek Godot |
| `alat/` | Skrip Blender dan Python yang membuat blok, warga, motor, dan cahaya |
| `aset/` | Catatan sumber aset; bahan mentahnya diunduh ulang dengan `alat/ambil_aset.py` |
| `awan/` | Situs dan unduhan di Cloudflare |
| `dokumen/` | Rencana induk, riset, aturan tim |

Versi web lama (0.1) sudah diganti seluruhnya.

## Lisensi

Kode dan karya asli: [MIT](LICENSE). Aset pihak ketiga tetap memakai lisensi masing-masing, lihat [LISENSI-ASET.md](LISENSI-ASET.md). Nama dan logo Anomalyid bukan bagian dari lisensi MIT.
