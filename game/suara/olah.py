"""Mengolah rekaman bebas lisensi menjadi suara game. Pakai: python olah.py <folder rekaman> <folder hasil>
Rekaman bernama <nomor Freesound>.ogg; daftar sumber dan lisensinya di LISENSI-ASET.md. Perlu numpy dan ffmpeg."""
import subprocess, sys
import numpy as np

SR = 32000
MASUK, HASIL = sys.argv[1], sys.argv[2]
acak = np.random.default_rng(62)


def baca(nomor, dari=0.0, lama=None, kanal=1):
    p = ['ffmpeg', '-v', 'error', '-ss', str(dari), '-i', f'{MASUK}/{nomor}.ogg']
    p += (['-t', str(lama)] if lama else []) + ['-ac', str(kanal), '-ar', str(SR), '-f', 'f32le', '-']
    x = np.frombuffer(subprocess.run(p, capture_output=True, check=True).stdout, '<f4').astype(float)
    return x.reshape(-1, kanal)


def saring(x, bawah=0, atas=SR, lereng=2):
    """Saring lulus pita di ranah frekuensi, melingkar, jadi putaran tetap mulus."""
    F = np.fft.rfft(x, axis=0)
    f = np.fft.rfftfreq(len(x), 1 / SR)[:, None]
    g = 1 / np.sqrt(1 + (f / atas) ** (2 * lereng))
    if bawah:
        g = g / np.sqrt(1 + (bawah / np.maximum(f, 1e-3)) ** (2 * lereng))
    return np.fft.irfft(F * g, len(x), axis=0)


def putar(x, lama, silang):
    """Ujung akhir disilangkan ke awal dengan daya tetap."""
    n, s = int(lama * SR), int(silang * SR)
    t = np.linspace(0, np.pi / 2, s)[:, None]
    y = x[:n].copy()
    y[:s] = x[:s] * np.sin(t) + x[n:n + s] * np.cos(t)
    return y


def simpan(nama, x, rms=None, puncak=0.89, mutu=3):
    x = x if x.ndim == 2 else x[:, None]
    if rms:
        x = x * rms / np.sqrt((x ** 2).mean())
    p = np.abs(x).max()
    if p > puncak or not rms:
        x = x * puncak / p
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', str(x.shape[1]), '-i', '-', '-map_metadata', '-1',
                    '-c:a', 'libvorbis', '-q:a', str(mutu), f'{HASIL}/{nama}.ogg'], input=x.astype('<f4').tobytes(), check=True)
    print(f'{nama:12s} {len(x) / SR:6.2f} dtk  rms {np.sqrt((x ** 2).mean()):.3f}  sambungan {np.abs(x[0] - x[-1]).max():.4f}')


def letupan(x, laju):
    """Letak tiap letupan silinder: puncak selubung, berjarak kira-kira satu putaran."""
    e = np.convolve(np.abs(x), np.hanning(160) / 80, 'same')
    jarak, hasil, i = int(SR / laju), [], 0
    i = int(np.argmax(e[:jarak]))
    while i + jarak * 2 < len(e):
        hasil.append(i)
        a = i + int(jarak * .7)
        i = a + int(np.argmax(e[a:i + int(jarak * 1.3)]))
    return hasil


def mesin(nama, laju, lama, ekor):
    """Letupan asli Honda 125 disusun ulang pada putaran lain, jadi warna suaranya tidak ikut melengking."""
    x = saring(baca(574325, 7.0, 3.2), 45, 9000)[:, 0]
    butir = letupan(x, 20)[2:-2]
    n = int(lama * SR)
    jumlah = round(laju * lama)
    depan, belakang = int(.006 * SR), int(ekor * SR)
    jendela = np.r_[np.sin(np.linspace(0, np.pi / 2, depan)) ** 2, np.cos(np.linspace(0, np.pi / 2, belakang)) ** 2]
    y = np.zeros(n)
    urut = acak.permutation(np.resize(butir, jumlah))
    for k in range(jumlah):
        p = int(k * n / jumlah + acak.normal(0, .010) * SR / laju)
        b = urut[k] - depan
        if b < 0 or b + depan + belakang > len(x):
            b = butir[len(butir) // 2] - depan
        y[(np.arange(depan + belakang) + p) % n] += x[b:b + depan + belakang] * jendela * acak.normal(1, .05)
    simpan(nama, saring(y[:, None], 45, 6500), rms=.16)


mesin('mesin_rendah', 15, 4.0, .060)
mesin('mesin_sedang', 32, 3.0, .034)
mesin('mesin_tinggi', 58, 3.0, .022)

simpan('burung', saring(putar(baca(507003, 4, 40, 2), 32, 4), 700, 12000), rms=.05, mutu=2)
simpan('jalan', saring(putar(baca(702719, 60, 34, 2), 26, 5), 60, 700), rms=.08, mutu=1)
simpan('kompresor', saring(putar(baca(847749, 3, 9), 6, 1), 50, 6000), rms=.12)
simpan('wajan', saring(putar(baca(679946, 1, 12), 9, 1.5), 250, 11000), rms=.09)

# Langkah: tiap hentakan sandal dipotong sendiri.
x = saring(baca(119912), 90, 9000)[:, 0]
e = np.convolve(np.abs(x), np.hanning(320) / 160, 'same')
titik = []
while len(titik) < 5:
    i = int(np.argmax(e))
    e[max(0, i - int(.25 * SR)):i + int(.25 * SR)] = 0
    if .05 * SR < i < len(x) - .3 * SR:
        titik.append(i)
for k, i in enumerate(sorted(titik)):
    a = i - int(.035 * SR)
    p = x[a:a + int(.26 * SR)].copy()
    p[:160] *= np.linspace(0, 1, 160)
    p[-3000:] *= np.linspace(1, 0, 3000) ** 2
    simpan(f'langkah{k + 1}', p, puncak=.7)

# Benturan: satu hentakan logam dan plastik, ditambah dentum rendah buatan.
x = baca(592588)[:, 0]
i = int(np.argmax(np.abs(x)))
p = saring(x[i - 200:i - 200 + int(.7 * SR)][:, None], 120, 5000)[:, 0]
t = np.arange(len(p)) / SR
p = p / np.abs(p).max() * .7 + .9 * np.sin(2 * np.pi * (52 * t + 1.6 * (1 - np.exp(-t * 30)))) * np.exp(-t * 16)
p *= np.minimum(1, np.minimum(t * 1000, (t[-1] - t) * 8))
simpan('benturan', p)

# Klakson: cakram getar 410 Hz, sepenuhnya buatan.
t = np.arange(int(.42 * SR)) / SR
nada = 410 * (1 + .012 * np.exp(-t * 40))
fase = 2 * np.pi * np.cumsum(nada) / SR
p = sum(a * np.sin(n * fase + .7 * n * n) for n, a in enumerate([1, .8, .95, .7, .75, .5, .4, .3, .2, .14], 1))
p = np.tanh(p * .8) * np.minimum(1, np.minimum(t / .008, (t[-1] - t) / .05))
simpan('klakson', saring(p[:, None], 300, 6000), puncak=.7)
