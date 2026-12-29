# Menyiapkan tekstur: unduh CC0 dari Poly Haven, satukan relief ke warna, gambar atlas daun dan papan nama.
import json, os, sys, math, random, urllib.request, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); AS = R + '/aset'; TX = AS + '/tekstur'; OUT = R + '/game/tekstur'
UA = {'User-Agent': 'generic-client'}
def ambil(u): return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=90).read()
sumber = json.load(open(AS + '/SUMBER.json')); ada = {s['id'] for s in sumber}
for t in ('worn_mossy_plasterwall', 'painted_metal_shutter', 'grass_path_2', 'square_brick_paving'):
    d = f'{TX}/{t}'
    if os.path.exists(d + '/nor_gl.jpg'): continue
    try: f = json.loads(ambil(f'https://api.polyhaven.com/files/{t}')); inf = json.loads(ambil(f'https://api.polyhaven.com/info/{t}'))
    except Exception as e: print('lewat', t, e); continue
    os.makedirs(d, exist_ok=True); n = 0
    for k, nm in (('Diffuse', 'Diffuse'), ('arm', 'arm'), ('nor_gl', 'nor_gl')):
        if k in f: b = ambil(f[k]['1k']['jpg']['url']); open(f'{d}/{nm}.jpg', 'wb').write(b); n += len(b)
    if t not in ada: sumber.append(dict(id=t, nama=inf['name'], pembuat=', '.join(inf['authors']), lisensi='CC0-1.0', sumber=f'https://polyhaven.com/a/{t}', dim_mm=inf.get('dimensions'), byte=n))
    print('unduh', t, n)
json.dump(sumber, open(AS + '/SUMBER.json', 'w'), indent=1, ensure_ascii=False)
def lin(a): return np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
def srgb(a): a = np.clip(a, 0, 1); return np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)
def baca(p, n): return np.asarray(Image.open(p).convert('RGB').resize((n, n), Image.LANCZOS), np.float32) / 255
def relief(t, nama, n=1024, kuat=.9, abu=0., terang=None):
    d = lin(baca(f'{TX}/{t}/Diffuse.jpg', n)); nr = baca(f'{TX}/{t}/nor_gl.jpg', n) * 2 - 1; ao = baca(f'{TX}/{t}/arm.jpg', n)[..., :1] if os.path.exists(f'{TX}/{t}/arm.jpg') else 1
    L = np.array([-.35, .55, .75]); L /= np.linalg.norm(L); s = np.clip((nr * L).sum(-1, keepdims=True), 0, None) / L[2]; s = 1 + (s - s.mean()) * kuat
    d = d * np.clip(s, .25, 1.9) * (ao if np.isscalar(ao) else ao / max(ao.mean(), .3))
    if abu: g = (d * [.2126, .7152, .0722]).sum(-1, keepdims=True); d = d * (1 - abu) + g * abu
    if terang: d *= terang / d.mean()
    Image.fromarray((srgb(d) * 255 + .5).astype(np.uint8)).save(f'{OUT}/{nama}.png'); print(nama, 'rata', [round(float(x), 3) for x in d.mean((0, 1))])
for a in (('plastered_wall', 'plester', 1024, .9, .9, .42), ('worn_mossy_plasterwall', 'lumut', 1024, .8, .15, None), ('concrete_floor_worn_001', 'beton', 1024, .8, .3, .27), ('red_brick_plaster_patch_02', 'bata'), ('worn_corrugated_iron', 'seng'), ('asbestos_sheet', 'asbes', 1024, .8, 0, .32), ('clay_roof_tiles_02', 'genteng', 1024, 1.), ('blue_painted_planks', 'papan_kayu', 1024, .9, 1., .33), ('asphalt_04', 'aspal', 1024, .9, .3, .10), ('hexagonal_concrete_paving', 'paving', 1024, 1.), ('brown_mud_leaves_01', 'tanah'), ('grass_path_2', 'rumput'), ('painted_metal_shutter', 'rolling', 1024, .9, 1., .36), ('square_brick_paving', 'trotoar', 1024, .9, .5, .25)):
    if os.path.exists(f'{TX}/{a[0]}/Diffuse.jpg'): relief(*a)
# keramik lantai
n = 1024; r = np.random.default_rng(5); a = np.ones((n, n, 3)) * [.60, .55, .45]; q = 256
for i in range(4):
    for j in range(4): a[i*q:(i+1)*q, j*q:(j+1)*q] *= r.uniform(.92, 1.05)
yy, xx = np.mgrid[0:n, 0:n]; f = np.asarray(Image.fromarray((r.random((40, 40)) * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC), float) / 255; a *= (.93 + .14 * f)[..., None]
d = np.minimum(np.minimum(xx % q, q - 1 - xx % q), np.minimum(yy % q, q - 1 - yy % q)); k = np.clip((3.5 - d) / 2, 0, 1)[..., None]; a = a * (1 - k) + np.array([.20, .18, .15]) * k
Image.fromarray((srgb(a) * 255).astype(np.uint8)).save(OUT + '/keramik.png')
# ---------- atlas daun 2048 (4x4 petak 512) ----------
random.seed(62); SS = 2; N = 2048 * SS; at = Image.new('RGBA', (N, N), (60, 84, 34, 0)); C = 512 * SS
def daun(dr, x, y, sud, pj, lb, w, tl=True):
    P = []; c, s = math.cos(sud), math.sin(sud)
    for t in np.linspace(0, 1, 12): P.append((t * pj, lb * math.sin(math.pi * t ** .8) ** .9))
    kiri = [(x + c * a - s * b, y + s * a + c * b) for a, b in P]; kanan = [(x + c * a + s * b, y + s * a - c * b) for a, b in P]; g = tuple(int(v * .84) for v in w)
    dr.polygon(kiri + kanan[::-1], fill=(*w, 255)); dr.polygon(kanan + [(x + c * a, y + s * a) for a, b in P[::-1]], fill=(*g, 255))
    if tl: dr.line([(x, y), (x + c * pj * .95, y + s * pj * .95)], fill=tuple(min(255, int(v * 1.28)) for v in w) + (255,), width=max(1, int(lb * .09)))
def petak(i, j): im = Image.new('RGBA', (C, C), (0, 0, 0, 0)); return im, ImageDraw.Draw(im), lambda: at.paste(im, (i * C, j * C), im)
def rumpun(i, j, wn, jml, pj, lb, bunga=None, sebar=.36):
    im, dr, tempel = petak(i, j)
    for k in range(7): w = 2 * math.pi * k / 7 + random.uniform(-.3, .3); dr.line([(C / 2, C / 2), (C / 2 + math.cos(w) * C * .38, C / 2 + math.sin(w) * C * .38)], fill=(66, 52, 34, 255), width=7 * SS // 2)
    for k in range(jml):
        t = k / jml; q = C * sebar * (1 - t) ** .6 * random.uniform(.55, 1.12); w = random.uniform(0, 6.28); b = random.choice(wn); e = random.uniform(.72, 1.0) * (.62 + .38 * t); x, y = C / 2 + math.cos(w) * q * .82, C / 2 + math.sin(w) * q * .82
        daun(dr, x, y, w + random.uniform(-.7, .7), min(pj * C * random.uniform(.8, 1.2), C * .49 - q * .82 if q * .82 < C * .4 else C * .09), lb * C * random.uniform(.8, 1.2), tuple(int(v * e) for v in b))
    if bunga:
        for k in range(46):
            q = C * .40 * math.sqrt(random.random()); w = random.uniform(0, 6.28); x, y = C / 2 + math.cos(w) * q, C / 2 + math.sin(w) * q; b = random.choice(bunga)
            for m in range(4): daun(dr, x, y, m * 1.57 + w, C * .034, C * .014, b, False)
    tempel()
MG = [(66, 92, 38), (78, 104, 42), (56, 80, 36), (92, 112, 48)]
rumpun(0, 0, MG, 190, .17, .024); rumpun(1, 0, MG + [(120, 112, 58), (124, 78, 50)], 170, .18, .026); rumpun(2, 0, [(74, 108, 42), (90, 124, 50), (60, 92, 40)], 230, .10, .030)
rumpun(3, 0, [(76, 104, 44), (88, 118, 52)], 170, .085, .030, [(196, 44, 92), (210, 62, 108), (176, 34, 80)]); rumpun(2, 1, [(70, 112, 50), (92, 132, 58), (112, 136, 66)], 90, .21, .055, None, .30)
# rumput liar
im, dr, tempel = petak(3, 1)
for k in range(95):
    x = C * random.uniform(.16, .84); h = C * random.uniform(.30, .92) * (1 - abs(x / C - .5) * .9); b = random.uniform(-.22, .22) * C; w = random.choice([(98, 118, 50), (82, 106, 44), (122, 126, 62), (70, 94, 40)]); L = [(x + b * t ** 2, C - 2 - h * t) for t in np.linspace(0, 1, 9)]; lw = 5 * SS
    dr.polygon([(a - lw * (1 - i / 8), c) for i, (a, c) in enumerate(L)] + [(a + lw * (1 - i / 8), c) for i, (a, c) in list(enumerate(L))[::-1]], fill=(*w, 255))
tempel()
# pelepah kelapa: petak (0,1)-(0,2) tegak 512x1024 ; daun pisang: (1,1)-(1,2)
H = 2 * C; im = Image.new('RGBA', (C, H), (0, 0, 0, 0)); dr = ImageDraw.Draw(im)
for s in (-1, 1):
    for k in range(74):
        t = k / 73; y = H * (.985 - .93 * t); p = C * .485 * math.sin(math.pi * min(1, .16 + .80 * t)) ** .6; w = random.choice([(94, 118, 48), (80, 106, 42), (110, 126, 56), (70, 96, 40)]); e = .8 + .3 * random.random(); x1 = C / 2 + s * p; y1 = y - p * (.55 + .35 * t) + random.uniform(-9, 9) * SS; mx, my = (C / 2 + x1) / 2, (y + y1) / 2 - C * .01; lw = 5.4 * SS
        dr.polygon([(C / 2, y - lw), (mx, my - lw), (x1, y1), (mx, my + lw), (C / 2, y + lw)], fill=(*[int(v * e) for v in w], 255))
dr.polygon([(C / 2 - 9 * SS, H), (C / 2 - 2 * SS, 0), (C / 2 + 2 * SS, 0), (C / 2 + 9 * SS, H)], fill=(150, 140, 74, 255)); at.paste(im, (0, C), im)
v, u = np.mgrid[0:H, 0:C].astype(np.float32); u = u / C * 2 - 1; t = 1 - v / H; lb = np.sin(np.pi * np.clip(t * .93 + .06, 0, 1)) ** .55 * .97; urat = .5 + .5 * np.sin((t * 60 + np.abs(u) * 5) * 2 * np.pi)
g = np.stack([92 + 22 * t, 122 + 14 * t, 44 + 0 * t], -1) * (.88 + .12 * urat[..., None]); m = np.exp(-(u / .035) ** 2)[..., None]; g = g * (1 - m) + np.array([170, 176, 104]) * m; kr = np.clip((np.abs(u) / np.maximum(lb, .01) - .90) * 9, 0, 1)[..., None]; g = g * (1 - kr) + np.array([128, 98, 52]) * kr
al = np.abs(u) < lb; rb = random.Random(4)
for s in (-1, 1):
    for k in range(15):
        t0 = rb.uniform(.08, .95); d0 = rb.uniform(.1, .6); al &= ~((np.sign(u) == s) & (np.abs(u) > d0) & (np.abs(t - t0 - np.abs(u) * .06) < .0035 + .010 * (np.abs(u) - d0)))
a = np.dstack([np.clip(g, 0, 255), al * 255.]).astype(np.uint8); at.paste(Image.fromarray(a, 'RGBA'), (C, C), Image.fromarray(a[..., 3]))
# kain: sarung (2,2) dan terpal belang (3,2); bunga aspal (0,3)..; jeruji (2,3)
def isi(i, j, f): yy, xx = np.mgrid[0:C, 0:C] / C; a = f(xx, yy); at.paste(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8), 'RGB').convert('RGBA'), (i * C, j * C))
def sarung(x, y):
    a = np.ones((*x.shape, 3)) * [.52, .20, .24]
    for v in (x, y):
        for c, w, k in ((.10, .09, .55), (.30, .02, .9), (.36, .02, .9), (.62, .13, .35), (.86, .02, .9)): m = ((v > c) & (v < c + w))[..., None] * k * .5; a = a * (1 - m) + np.array([.90, .86, .76]) * m
    return a
isi(2, 2, sarung); isi(3, 2, lambda x, y: np.where(((x * 8).astype(int) % 2 == 0)[..., None], [.20, .36, .58], [.80, .78, .72]))
im, dr, tempel = petak(0, 3)  # motif bunga cat di gang
W_ = (222, 214, 196)
for k in range(8): w = k * math.pi / 4; daun(dr, C / 2, C / 2, w, C * .47, C * .085, (W_ if k % 2 == 0 else (196, 104, 70)), False)
dr.ellipse([C * .43, C * .43, C * .57, C * .57], fill=(226, 178, 70, 255)); a = np.asarray(im).copy(); nz = np.asarray(Image.fromarray((r.random((128, 128)) * 255).astype(np.uint8)).resize((C, C), Image.BICUBIC)); a[..., 3] = np.where(nz > 96, a[..., 3], 0); at.paste(Image.fromarray(a), (0, 3 * C))
im, dr, tempel = petak(1, 3)  # tutup lubang / kisi got
dr.rectangle([0, 0, C, C], fill=(52, 48, 44, 255))
for k in range(9): dr.rectangle([C * (.07 + .1 * k), C * .06, C * (.12 + .1 * k), C * .94], fill=(8, 8, 8, 255))
tempel(); im, dr, tempel = petak(2, 3)  # jaring telur / rak jajanan renteng
dr.rectangle([0, 0, C, C], fill=(30, 26, 24, 255)); pl = [(214, 60, 44), (238, 186, 44), (46, 118, 178), (70, 150, 78), (232, 226, 214), (188, 74, 128), (226, 122, 46)]
for i in range(9):
    b = random.choice(pl)
    for k in range(7): x0, y0 = C * (.02 + .108 * i), C * (.02 + .139 * k); dr.rounded_rectangle([x0, y0, x0 + C * .096, y0 + C * .128], 6, fill=(*b, 255)); dr.rectangle([x0 + C * .014, y0 + C * .04, x0 + C * .082, y0 + C * .075], fill=(*random.choice(pl), 255)); dr.rectangle([x0, y0 + C * .118, x0 + C * .096, y0 + C * .128], fill=tuple(int(v * .6) for v in b) + (255,))
tempel(); im, dr, tempel = petak(3, 3)  # rak botol dan kaleng
dr.rectangle([0, 0, C, C], fill=(62, 48, 36, 255))
for k in range(5):
    y0 = C * (.03 + .194 * k); dr.rectangle([0, y0, C, y0 + C * .17], fill=(26, 21, 18, 255)); x = C * .015
    while x < C * .93:
        b = random.choice(pl); w = C * random.uniform(.045, .085); h = C * random.uniform(.09, .15); m = random.randint(1, 3)
        for _ in range(m):
            if x + w > C * .985: break
            dr.rounded_rectangle([x, y0 + C * .17 - h, x + w * .93, y0 + C * .17], 9, fill=(*b, 255)); dr.rectangle([x, y0 + C * .17 - h * .6, x + w * .93, y0 + C * .17 - h * .3], fill=(236, 230, 216, 255)); x += w
tempel()
# rentangkan warna ke daerah tembus supaya tepi tidak gelap
at = at.resize((2048, 2048), Image.LANCZOS); a = np.asarray(at).astype(np.float32); m = (a[..., 3:] > 40).astype(np.float32); w = a[..., :3] * m
def bl(z, k):
    for ax in (0, 1):
        for _ in range(2): c = np.cumsum(np.concatenate([np.zeros_like(z.take([0], ax)), z], ax), ax, dtype=np.float64); n = z.shape[ax]; hi = np.minimum(np.arange(n) + k + 1, n); lo = np.maximum(np.arange(n) - k, 0); z = ((c.take(hi, ax) - c.take(lo, ax)) / (2 * k + 1)).astype(np.float32)
    return z
wb, mb = bl(w, 9), bl(m, 9); isi_ = np.where(m > 0, a[..., :3], wb / np.maximum(mb, 1e-3)); isi_ = np.where((m > 0) | (mb > .002), isi_, [66, 88, 38])
Image.fromarray(np.dstack([np.clip(isi_, 0, 255), a[..., 3]]).astype(np.uint8), 'RGBA').save(OUT + '/daun.png')
# ---------- atlas papan nama 2048 (4 kolom x 8 baris, 512x256) ----------
F = lambda n, s: ImageFont.truetype(AS + ('/huruf/Kalam-Bold.ttf' if n == 'k' else '/huruf/Oswald[wght].ttf'), s); P = Image.new('RGB', (2048, 2048), (90, 86, 80)); PD = ImageDraw.Draw(P)
def papan(i, j, w, h, latar, baris, garis=None):
    x, y, W, H_ = i * 512, j * 256, w * 512, h * 256; PD.rectangle([x, y, x + W - 1, y + H_ - 1], fill=latar)
    if garis: PD.rectangle([x + 8, y + 8, x + W - 9, y + H_ - 9], outline=garis, width=7)
    for t, f, s, wn, yy in baris:
        fo = F(f, s)
        while PD.textlength(t, font=fo) > W - 44: s -= 2; fo = F(f, s)
        PD.text((x + W / 2, y + yy * H_), t, font=fo, fill=wn, anchor='mm')
papan(0, 0, 2, 1, (178, 38, 30), [('WARUNG PAK RAHMAT', 'o', 112, (250, 236, 190), .36), ('Kopi · Mi Rebus · Es Teh · Gorengan', 'k', 54, (255, 255, 255), .76)], (250, 210, 90))
papan(2, 0, 2, 1, (238, 206, 60), [('BENGKEL KADEK', 'o', 122, (150, 26, 22), .36), ('Servis · Ganti Oli · Tambal Ban', 'k', 58, (20, 40, 96), .77)], (150, 26, 22))
papan(0, 1, 1, 1, (236, 230, 214), [('TERIMA KOS', 'o', 104, (164, 35, 28), .32), ('Hub. Pak Rahmat (warung)', 'k', 42, (30, 34, 44), .74)], (29, 63, 122))
papan(1, 1, 1, 1, (24, 92, 66), [('GANG MELATI', 'o', 96, (250, 246, 230), .38), ('Pelan-pelan, banyak anak kecil', 'k', 36, (250, 226, 130), .76)], (250, 246, 230))
papan(2, 1, 2, 1, (22, 74, 140), [('TOKO SINAR GUMI', 'o', 118, (255, 255, 255), .38), ('Sembako · Alat Tulis · Pulsa', 'k', 52, (255, 226, 110), .78)])
papan(0, 2, 2, 1, (232, 236, 238), [('FOTOKOPI & PRINT "RINDANG"', 'o', 92, (16, 88, 60), .38), ('Jilid · Laminating · Cetak Foto', 'k', 50, (60, 60, 66), .77)], (16, 88, 60))
papan(2, 2, 1, 1, (244, 240, 228), [('JUAL ES BATU', 'o', 92, (20, 84, 158), .5)], (20, 84, 158)); papan(3, 2, 1, 1, (238, 196, 40), [('TAMBAL BAN', 'o', 104, (24, 24, 26), .36), ('24 JAM', 'o', 72, (170, 24, 22), .74)])
papan(0, 3, 2, 1, (250, 122, 40), [('SATE & PLECING BU INAQ SARI', 'o', 88, (255, 250, 236), .38), ('Pedasnya bikin ingat rumah', 'k', 50, (70, 20, 10), .77)]); papan(2, 3, 2, 1, (246, 244, 236), [('ADA HAJATAN', 'o', 116, (172, 30, 28), .36), ('Jalan ditutup, silakan putar balik', 'k', 52, (30, 34, 40), .77)], (172, 30, 28))
papan(0, 4, 1, 1, (26, 96, 60), [('MUSALA', 'o', 70, (248, 236, 190), .30), ('AL-IKHLAS', 'o', 92, (255, 255, 255), .68)], (248, 236, 190)); papan(1, 4, 1, 1, (246, 242, 230), [('POS RONDA', 'o', 98, (22, 60, 120), .38), ('RT 03 Lingkungan Melati', 'k', 40, (160, 34, 30), .75)], (22, 60, 120)); papan(2, 4, 1, 1, (242, 238, 226), [('DIJUAL', 'o', 100, (176, 28, 26), .36), ('Tanah ini, tanpa perantara', 'k', 40, (30, 34, 40), .75)]); papan(3, 4, 1, 1, (40, 44, 52), [('PENJAHIT', 'o', 96, (244, 210, 120), .38), ('Permak jin & levis', 'k', 46, (240, 240, 236), .76)])
papan(0, 5, 2, 1, (196, 30, 46), [('AYAM TALIWANG "LANGIT"', 'o', 104, (255, 240, 200), .38), ('Bakar · Goreng · Nasi Hangat', 'k', 52, (255, 255, 255), .78)]); papan(2, 5, 2, 1, (60, 40, 96), [('PANGKAS RAMBUT PUTRA RINJANI', 'o', 86, (255, 255, 255), .38), ('Dewasa 15 · Anak 12', 'k', 52, (250, 206, 90), .78)])
for i, (w, t, s) in enumerate((((236, 232, 220), 'DILARANG BUANG', 'SAMPAH DI SINI'), ((236, 232, 220), 'JAGA KEBERSIHAN', 'Warga RT 03'))): papan(i, 6, 1, 1, w, [(t, 'o', 78, (168, 28, 26), .34), (s, 'o', 66, (26, 30, 40), .70)])
# pintu, jendela, gorden (baris 6 kolom 2-3 dan baris 7) digambar sebagai panel
PD.rectangle([1024, 1536, 1535, 2047], fill=(150, 170, 178))  # jendela nako + gorden
for k in range(26): x = 1024 + k * 20; PD.rectangle([x, 1536, x + 10, 2047], fill=(196, 180, 150)); PD.rectangle([x + 10, 1536, x + 20, 2047], fill=(158, 142, 114))
for k in range(8): y = 1536 + k * 64; PD.rectangle([1024, y, 1535, y + 5], fill=(214, 222, 222)); PD.rectangle([1024, y + 5, 1535, y + 9], fill=(92, 88, 78))
im = np.asarray(P).astype(np.float32); nz = np.asarray(Image.fromarray((r.random((90, 90)) * 255).astype(np.uint8)).resize((2048, 2048), Image.BICUBIC), np.float32) / 255; nz2 = r.random((2048, 2048)); im *= (.80 + .22 * nz + .05 * nz2)[..., None]; Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).save(OUT + '/papan.png')
