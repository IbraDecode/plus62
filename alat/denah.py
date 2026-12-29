# ---------- tanah: petak bertumpuk, yang terakhir menang ----------
GX0, GX1, GY0, GY1 = -40., 160., -16., 100.  # daerah peta cahaya tanah
PET = [(GX0, GX1, GY0, GY1, 'rumput', (1, 1, 1))]
def petak(x0, x1, y0, y1, mat, col=(1, 1, 1)): PET.append((x0, x1, y0, y1, mat, col))
KORAL = (1.5, 1.42, 1.22); GG = (1.05, 1.02, .98)
petak(GX0, GX1, 80.4, 83, 'trotoar', (.8, .8, .8)); petak(15.5, 100, 72.4, 74, 'trotoar'); petak(GX0, 12, 72.4, 74, 'trotoar'); petak(102, GX1, 72.4, 74, 'trotoar')
petak(GX0, GX1, 74, 80, 'aspal'); petak(GX0, GX1, 80, 80.4, None)
petak(12, 15.5, 3, 74, 'aspal', (1.2, 1.18, 1.14)); petak(12, 102, 3, 6.5, 'aspal', (1.2, 1.18, 1.14)); petak(11.5, 12, 3, 72.4, None)
petak(99.9, 102.1, 3, 74, 'aspal', GG); petak(15.5, 99.9, 38, 40, 'aspal', GG)
for a in ((99.9, 100.15, 6.5, 74), (101.85, 102.1, 3, 74)): petak(*a, 'beton', KORAL)
for a in ((15.5, 99.9, 38, 38.22), (15.5, 99.9, 39.78, 40)): petak(*a, 'beton', KORAL)
petak(44, 69, 6.5, 13, 'paving'); petak(16.5, 27.5, 65, 72.4, 'beton', (.62, .60, .56)); petak(87, 99.8, 65, 72.4, 'beton', (1.1, 1.08, 1.0)); petak(35.5, 48, 40, 52, 'paving', (.95, .95, .95))
for a in ((28, 37), (51.5, 60.5), (61, 70)): petak(*a, 70.5, 72.4, 'beton')
xs = sorted({v for p in PET for v in p[:2]}); ys = sorted({v for p in PET for v in p[2:4]})
for j in range(len(ys) - 1):
    i = 0
    while i < len(xs) - 1:
        def apa(i): xm, ym = (xs[i] + xs[i + 1]) / 2, (ys[j] + ys[j + 1]) / 2; return next(p for p in PET[::-1] if p[0] < xm < p[1] and p[2] < ym < p[3])
        a = apa(i); k = i
        while k + 1 < len(xs) - 1 and apa(k + 1) is a: k += 1
        if a[4]:
            n = max(1, round((xs[k + 1] - xs[i]) / 25))
            for m in range(n): xa, xb = xs[i] + (xs[k + 1] - xs[i]) * m / n, xs[i] + (xs[k + 1] - xs[i]) * (m + 1) / n; q(a[4], [(xa, ys[j], 0), (xb, ys[j], 0), (xb, ys[j + 1], 0), (xa, ys[j + 1], 0)], a[5], E=TN)
        i = k + 1
def got(x0, x1, y0, y1, sumbu):
    q('beton', [(x0, y0, -.38), (x1, y0, -.38), (x1, y1, -.38), (x0, y1, -.38)], (.20, .20, .17))
    if sumbu == 'x':
        q('lumut', [(x0, y1, -.38), (x1, y1, -.38), (x1, y1, 0), (x0, y1, 0)], (.8, .8, .75)); q('lumut', [(x1, y0, -.38), (x0, y0, -.38), (x0, y0, 0), (x1, y0, 0)], (.8, .8, .75)); u = x0
        while u < x1 - 1:
            if random.random() < .55: kot('beton', (u, y0 - .04, -.02), (u + .95, y1 + .04, .05 + random.uniform(0, .012)), (.95, .94, .9), '')
            u += 1.0
    else:
        q('lumut', [(x0, y0, -.38), (x0, y1, -.38), (x0, y1, 0), (x0, y0, 0)], (.8, .8, .75)); q('lumut', [(x1, y1, -.38), (x1, y0, -.38), (x1, y0, 0), (x1, y1, 0)], (.8, .8, .75)); u = y0
        while u < y1 - 1:
            if random.random() < .5: kot('beton', (x0 - .04, u, -.02), (x1 + .04, u + .95, .05 + random.uniform(0, .012)), (.95, .94, .9), '')
            u += 1.0
got(GX0, GX1, 80, 80.4, 'x'); got(11.5, 12, 3, 72.4, 'y')
Z_ = .012
def cat(x0, y0, x1, y1, col=(1.9, 1.88, 1.8)): q('beton', [(x0, y0, Z_), (x1, y0, Z_), (x1, y1, Z_), (x0, y1, Z_)], tuple(c * 1.6 for c in col))
for k in range(-5, 20): x = k * 8.; cat(x, 76.94, x + 3, 77.06) if not 18 < x < 26 else None
for k in range(9): cat(20.2 + 0, 74.35 + k * .62, 22.7, 74.65 + k * .62)
for y in np.arange(45, 72, 5.2): gbr('daun', [(100.35, y - .65, Z_), (101.65, y - .65, Z_), (101.65, y + .65, Z_), (100.35, y + .65, Z_)], AT(0, 3), (.78, .76, .72))
for x in np.arange(20, 98, 6.4): gbr('daun', [(x - .65, 38.35, Z_), (x + .65, 38.35, Z_), (x + .65, 39.65, Z_), (x - .65, 39.65, Z_)], AT(0, 3), (.78, .76, .72))
# ---------- tembok gang ----------
def tembok(x0, y0, x1, y1, h=1.9, mat='lumut', col=(1.1, 1.08, 1.02)):  # garis lurus
    L = math.hypot(x1 - x0, y1 - y0)
    with di(x0, y0, math.degrees(math.atan2(y1 - y0, x1 - x0))): 
        n = max(1, round(L / 5.5)); c = col
        for i in range(n):
            c = tuple(v * random.uniform(.82, 1.15) for v in (col if random.random() < .7 else random.choice(((.9, 1.25, 1.2), (1.45, 1.35, 1.1), (1.0, 1.15, 1.35))))); a, b = L * i / n, L * (i + 1) / n; kot(mat, (a, -.07, 0), (b, .07, h), c, 'b' + ('i' if i else '') + ('a' if i < n - 1 else ''))
            if i: kot('beton', (a - .13, -.13, 0), (a + .13, .13, h + .1), (.8, .8, .74)); kot('beton', (a - .16, -.16, h + .1), (a + .16, .16, h + .16), (.8, .8, .76))
        kot('beton', (-.02, -.10, h), (L + .02, .10, h + .07), (.8, .8, .76)); kol((0, -.09, 0), (L, .09, h))
tembok(102.3, 2, 102.3, 26, 2.0); tembok(102.3, 26, 102.3, 48, 1.7, 'bata', (1, 1, 1)); tembok(102.3, 48, 102.3, 72.3, 2.1, 'lumut', (1.3, 1.24, 1.05))
tembok(99.7, 6.7, 99.7, 24, 1.8, 'lumut', (1.25, 1.2, 1.0)); tembok(99.7, 24, 99.7, 37.8, 2.0, 'bata', (1, 1, 1)); tembok(99.7, 40.2, 99.7, 64.8, 1.9, 'lumut', (1.0, 1.1, 1.0))
# ---------- utara jalan utama, menghadap selatan ----------
W = list(CAT); x = -38.
for i, (jn, w) in enumerate((('r', 11), ('k', 8), ('r', 12), ('r', 11), ('k', 9), ('r', 12), ('p', 9), ('k', 8), ('r', 13), ('r', 11), ('k', 9), ('s', 9), ('r', 12), ('r', 12), ('k', 8), ('r', 12), ('r', 11), ('r', 12))):
    with di(x, 83):
        if jn == 'r': rumah(w - .6, random.uniform(6, 8), random.uniform(1.6, 2.6), random.choice(W), random.choice(list(KUSEN)), random.choice(('limas', 'pelana')), 3.1, random.uniform(1.2, 1.7), random.choice((0, 1, 1, 2)), True, (.5, .55, .48), 12 < x < 105, toren_=i % 3 == 0, motor=i in (5, 12))
        elif jn == 'p': 
            with di(0, 1.2): ruko(w - .4, 8, (2, 5, 2, 1), 'putih', 1, True)
        else:
            with di(0, 1.2): ruko(w - .4, 8, {1: (2, 2, 1, 1), 4: (0, 3, 2, 1), 7: (3, 4, 1, 1), 10: (0, 5, 2, 1), 14: (2, 1, 2, 1)}.get(i, (0, 2, 2, 1)), random.choice(('putih', 'krem', 'toska', 'abu')), 2 if i % 2 else 1, i in (4, 10))
    x += w
for x in (-30, -12, 3, 26, 47, 70, 92, 113, 131, 150): kelapa(x + random.uniform(-2, 2), 95.5 + random.uniform(-1, 3), random.uniform(8, 11))
for x in (-20, 12, 36, 58, 82, 104, 142): pohon(x, 96, random.uniform(6, 8), 3.0, n=44)
# ---------- selatan jalan utama, menghadap utara ----------
def utara(x1, y): return di(x1, y, 180)
with utara(27, 72.4 - 1.4):  # BENGKEL: 10 x 7, sudut jalan
    w, d = 10., 7.; c = CAT['kuning']; muka(0, w, 0, 3.5, 0, [(.4, w - .4, 0, 2.95)], .2, 'plester', (1.5, 1.25, .62)); kol((0, 0, 0), (.4, .4, 3)); kol((w - .4, 0, 0), (w, .4, 3))
    for p, n in ((((0, d, 0), (0, 0, 0), (0, 0, 3.5), (0, d, 3.5)), 0), (((w, 0, 0), (w, d, 0), (w, d, 3.5), (w, 0, 3.5)), 0), (((w, d, 0), (0, d, 0), (0, d, 3.5), (w, d, 3.5)), 0)): q('plester', p, (1.4, 1.2, .7))
    for p in (((.2, 0, 0), (.2, d - .2, 0), (.2, d - .2, 3.4), (.2, 0, 3.4)), ((w - .2, d - .2, 0), (w - .2, 0, 0), (w - .2, 0, 3.4), (w - .2, d - .2, 3.4)), ((.2, d - .2, 0), (w - .2, d - .2, 0), (w - .2, d - .2, 3.4), (.2, d - .2, 3.4))): q('plester', p, (1.25, 1.22, 1.1))
    kol((0, 0, 0), (.25, d, 3)); kol((w - .25, 0, 0), (w, d, 3)); kol((0, d - .25, 0), (w, d, 3)); q('beton', [(.2, 0, .02), (w - .2, 0, .02), (w - .2, d - .2, .02), (.2, d - .2, .02)], (.5, .48, .44)); miring('seng', -.2, w + .2, .1, 3.45, d + .3, 4.3, (1, 1, 1)); miring('seng', -.1, w + .1, -1.6, 2.75, .05, 3.1, (1.05, 1, .95))
    for a in (.1, w / 2, w - .1): sil('polos', [(a, -1.5, 0), (a, -1.5, 2.75)], .03, 6, PIPA); kol((a - .06, -1.56, 0), (a + .06, -1.44, 2.5))
    gbr('papan', [(1.6, -.12, 3.12), (w - 1.6, -.12, 3.12), (w - 1.6, -.12, 4.28), (1.6, -.12, 4.28)], PAPAN(2, 0, 2, 1), (.75, .75, .75)); kot('polos', (1.6, -.11, 3.12), (w - 1.6, -.03, 4.28), (.25, .25, .25), 'd')
    q('papan_kayu', [(1.2, d - .22, 1.15), (4.6, d - .22, 1.15), (4.6, d - .22, 2.45), (1.2, d - .22, 2.45)], (.42, .60, .75))
    for i in range(26): a, b = 1.35 + (i % 13) * .245, 2.25 - (i // 13) * .55; kot('polos', (a, d - .25, b - random.uniform(.15, .38)), (a + random.uniform(.025, .06), d - .225, b), random.choice(((.7, .7, .72), (.5, .5, .52), (.7, .12, .08), (.75, .55, .1))), 'bl')
    kot('papan_kayu', (1.1, d - 1.0, .78), (4.8, d - .25, .85), KAYU, ''); kol((1.1, d - 1.0, 0), (4.8, d - .25, .85))
    for a in (1.15, 4.65): kot('papan_kayu', (a, d - .95, 0), (a + .1, d - .3, .78), KAYU, 'bt')
    for i in range(7): a = 1.4 + i * .48; bubut('polos', (a, d - .6 + random.uniform(-.15, .15), .85), [(.045, 0), (.045, .16), (.018, .2), (.018, .24)], 8, random.choice(((.75, .1, .06), (.1, .25, .6), (.85, .6, .1), (.08, .08, .08))), TI)
    for k in range(6): a = 5.6 + k * .62; ban(a, d - .30, 2.55, .28, .09, True) if False else ban(d and a, d - .32, 2.1 + .2 * (k % 2), .27, .085, False) if False else None
    for i, (a, b, n) in enumerate(((6.0, d - .6, 5), (6.7, d - .6, 4), (9.3, .6, 6), (.65, .55, 3))):
        for k in range(n): ban(a + random.uniform(-.02, .02), b + random.uniform(-.02, .02), .07 + k * .105)
        kol((a - .28, b - .28, 0), (a + .28, b + .28, .1 * n + .1))
    gbr('daun', [(7.4, d - .23, .9), (9.6, d - .23, .9), (9.6, d - .23, 2.7), (7.4, d - .23, 2.7)], AT(3, 3), (.55, .55, .55))
    a, b = 8.7, -.75; sil('polos', [(a - .55, b, .45), (a - .48, b, .45), (a + .48, b, .45), (a + .55, b, .45)], [.14, .2, .2, .14], 12, (.72, .06, .04), TI); kot('polos', (a - .3, b - .14, .64), (a + .1, b + .14, .9), (.18, .18, .19), 'b', E=TI); ban(a + .25, b - .17, .82, .15, .05, False) if False else None
    for dx in (-.38, .38): ban(a + dx, b + .2, .13, .13, .06, False)
    kol((a - .6, b - .3, 0), (a + .6, b + .3, .9)); sil('polos', [(a - .5, b, .3), (a - 1.0, b - .3, .02), (a - 1.9, b + .1, .015), (a - 2.6, b - .4, .015), (a - 3.4, b - .1, .015)], .012, 5, (.75, .3, .05), TI, False)
    lampu(5, 3.2, 2.9, 60, (1, .95, .86)); lampu(5, -.8, 2.55, 14)
    benda('motor', 3.2, 1.9, 78, .02, warna=2); benda('motor', 5.6, 2.2, 100, .02, warna=3); benda('kursi', 7.6, 1.4, 200, .02); benda('orang', 4.4, .7, 0, .02, siapa='kadek'); benda('kursi', 1.0, -.6, 30)
with utara(37, 71.2): ruko(9, 8, (0, 2, 2, 1), 'toska', 2, True)
with utara(50.6, 72.3): rumah(13, 7.5, 2.8, 'krem', 'coklat', 'limas', 3.1, 1.5, 1, toren_=True, motor=True)
with utara(60.4, 71.2): ruko(8.8, 8, (2, 1, 2, 1), 'krem', 2, True)
with utara(70, 71.2): ruko(9, 8, (0, 5, 2, 1), 'merahmuda', 1, True)
with utara(85.5, 72.3): rumah(14.5, 7.5, 3.0, 'hijau', 'putih', 'pelana', 3.1, 1.4, 2, jemur=True)
# WARUNG PAK RAHMAT
with utara(98.6, 70.6):
    w, d = 9., 4.6; hw = 3.0; lt = .15; cw = (1.0, 1.42, 1.40)
    kot('keramik', (0, -.2, 0), (w, d, lt)); kol((0, -.2, 0), (w, d, lt), True)
    muka(0, w, lt, hw, 0, [(.5, 6.1, lt, 2.55), (6.9, 7.8, lt, 2.25)], .15, 'plester', cw); pintu(6.9, 7.8, lt, 2.25, 0, KUSEN['biru'], (.5, .72, .85)); angin(6.9, 7.8, 0, 2.4)
    q('plester', [(0, d, 0), (0, 0, 0), (0, 0, hw), (0, d, hw)], cw); q('plester', [(w, 0, 0), (w, d, 0), (w, d, hw), (w, 0, hw)], cw); q('plester', [(w, d, 0), (0, d, 0), (0, d, hw), (w, d, hw)], cw)
    for p in (((.15, 0, lt), (.15, 3.2, lt), (.15, 3.2, hw), (.15, 0, hw)), ((6.45, 3.2, lt), (6.45, 0, lt), (6.45, 0, hw), (6.45, 3.2, hw)), ((.15, 3.2, lt), (6.45, 3.2, lt), (6.45, 3.2, hw), (.15, 3.2, hw))): q('plester', p, (1.2, 1.5, 1.45))
    q('papan_kayu', [(0, d, hw - .02), (w, d, hw - .02), (w, 0, hw - .02), (0, 0, hw - .02)], (.7, .55, .4)); atap(0, w, 0, d, hw, 1.35, 'pelana', (.9, .9, .9), KUSEN['biru'], .5)
    for x, s_ in ((0, 1), (w, -1)): p = [(x, d, hw), (x, 0, hw), (x, d / 2, hw + 1.05)]; q('plester', p if s_ > 0 else p[::-1], cw)
    kol((0, 0, 0), (.5, .2, 3)); kol((6.1, 0, 0), (w, d, 3)); kol((0, 0, 0), (.2, d, 3)); kol((0, 3.1, 0), (w, d, 3))
    gbr('daun', [(.5, 3.18, .5), (3.3, 3.18, .5), (3.3, 3.18, 2.5), (.5, 3.18, 2.5)], AT(3, 3), (.62, .62, .62)); gbr('daun', [(3.4, 3.18, .5), (6.2, 3.18, .5), (6.2, 3.18, 2.5), (3.4, 3.18, 2.5)], AT(3, 3), (.62, .62, .62))
    with di(0, 0, 0, lt): etalase(.7, .25, 2.0, 1.0); kot('papan_kayu', (2.9, .25, 0), (6.0, .8, .82), KAYU, ''); kol((2.9, .25, 0), (6.0, .8, .9))
    for i in range(6): x = .7 + i * .88; gbr('daun', [(x, .08, 1.62), (x + .55, .08, 1.62), (x + .55, .08, 2.5), (x, .08, 2.5)], (.505 + .11 * (i % 2), .005, .505 + .11 * (i % 2) + .10, .175), (.7, .7, .7))
    for i, c in enumerate(((.7, .1, .06), (.15, .5, .25), (.9, .85, .7), (.8, .55, .1), (.3, .2, .1))): bubut('polos', (3.2 + i * .3, .5, lt + .82), [(.07, 0), (.075, .02), (.075, .19), (.05, .22), (.05, .25)], 9, c, TI)
    bubut('polos', (5.3, .5, lt + .82), [(.10, 0), (.10, .24), (.06, .32), (.035, .36)], 10, (.15, .35, .7), TI); bubut('polos', (5.7, .5, lt + .82), [(.05, 0), (.16, .06), (.17, .07)], 12, (.6, .6, .62), TI)
    q('daun', [(.1, -2.3, 2.18), (6.5, -2.3, 2.18), (6.5, .02, 2.62), (.1, .02, 2.62)], (1, 1, 1), [(.755, .26), (.995, .26), (.995, .49), (.755, .49)]); q('daun', [(.1, .02, 2.61), (6.5, .02, 2.61), (6.5, -2.3, 2.17), (.1, -2.3, 2.17)], (.8, .8, .8), [(.755, .49), (.995, .49), (.995, .26), (.755, .26)])
    for i in range(16): x = .1 + i * .4; q('polos', [(x, -2.3, 1.98), (x + .4, -2.3, 1.98), (x + .4, -2.3, 2.18), (x, -2.3, 2.18)], (.40, .72, 1.1) if i % 2 == 0 else (1.5, 1.46, 1.36)); q('polos', [(x + .4, -2.3, 1.98), (x, -2.3, 1.98), (x, -2.3, 2.18), (x + .4, -2.3, 2.18)], (.34, .6, .95) if i % 2 == 0 else (1.2, 1.18, 1.1))
    for x in (.15, 3.3, 6.45): sil('polos', [(x, -2.25, 0), (x, -2.25, 2.18)], .022, 6, PIPA); kol((x - .05, -2.3, 0), (x + .05, -2.2, 2.2))
    gbr('papan', [(1.0, -.30, 2.72), (6.2, -.30, 2.72), (6.2, -.30, 3.72), (1.0, -.30, 3.72)], PAPAN(0, 0, 2, 1), (.72, .72, .72)); kot('polos', (1.0, -.29, 2.72), (6.2, -.22, 3.72), (.3, .3, .3), 'd')
    for a, b in ((1.0, 3.0), (4.0, 5.9)):
        kot('papan_kayu', (a, -1.35, .70), (b, -.75, .75), (.75, .52, .32), ''); kot('papan_kayu', (a, -1.95, .40), (b, -1.68, .44), (.75, .52, .32), ''); kol((a, -1.35, 0), (b, -.75, .75)); kol((a, -1.95, 0), (b, -1.68, .44))
        for x in (a + .1, b - .16): kot('papan_kayu', (x, -1.3, 0), (x + .06, -.8, .7), (.6, .42, .26), 'bt'); kot('papan_kayu', (x, -1.92, 0), (x + .06, -1.71, .4), (.6, .42, .26), 'bt')
        for i in range(2): bubut('polos', (a + .5 + i * .8, -1.05, .75), [(.032, 0), (.038, .1), (.036, .1)], 8, ((.5, .24, .08), (.9, .85, .8))[i], TI)
    for i in range(3): bubut('polos', (8.15, -.45 - i * .36, 0), [(.13, 0), (.135, .02), (.135, .34), (.05, .42), (.05, .47)], 12, (.55, .95, 1.35), TI)
    for i in range(3): bubut('polos', (8.6, -.45 - i * .33, 0), [(.12, 0), (.13, .03), (.13, .24), (.07, .30), (.08, .31), (.08, .37)], 10, (.35, .80, .20), TI)
    kol((7.95, -1.4, 0), (8.8, -.25, .45)); benda('orang', 3.4, 1.6, 0, lt, siapa='rahmat'); benda('kursi', 6.9, -1.3, 20); benda('motor', 7.2, -3.0, 70, 0, warna=1)
    pot_(6.65, -.4, lt, .9); lampu(3.2, 1.5, 2.75, 46); lampu(3.2, -1.2, 2.2, 9)
# ---------- utara gang tengah (menghadap selatan) ----------
for x, w, k in ((16.2, 12, dict(cat='toska', kc='putih', gaya=1, pot=True)), (28.6, 6.6, dict(cat='krem', kc='hijau', jenis='pelana', gaya=0, d=6)), (49, 12.5, dict(cat='biru', kc='putih', gaya=2, jemur=True, motor=True)), (80.5, 14, dict(cat='putih', kc='biru', gaya=0, toren_=True, jemur=True))):
    with di(x, 40.6): rumah(w, k.pop('d', 7.5), 2.4, **k)
with di(36.5, 42.5):  # MUSALA AL-IKHLAS
    w, d = 10., 8.; c = (1.75, 1.75, 1.62); h_ = (.22, .62, .38); lt = .32; kot('keramik', (0, -1.6, 0), (w, d, lt)); kol((0, -1.6, 0), (w, d, lt), True); kot('keramik', (3.5, -2.0, 0), (6.5, -1.6, .16)); kol((3.5, -2.0, 0), (6.5, -1.6, .16), True)
    J = [(a, a + 1.1, lt + .7, 2.5) for a in (.7, 2.3, 6.6, 8.2)]; P = [(4.2, 5.8, lt, 2.6)]; muka(0, w, lt, 3.6, 0, J + P, .18, 'plester', c); pintu(4.2, 5.0, lt, 2.6, 0, h_, (.8, .55, .35)); pintu(5.0, 5.8, lt, 2.6, 0, h_, (.8, .55, .35))
    for j in J: jendela(*j, 0, h_, True)
    q('plester', [(0, d, 0), (0, 0, 0), (0, 0, 3.6), (0, d, 3.6)], c); q('plester', [(w, 0, 0), (w, d, 0), (w, d, 3.6), (w, 0, 3.6)], c); q('plester', [(w, d, 0), (0, d, 0), (0, d, 3.6), (w, d, 3.6)], c); kol((0, 0, 0), (w, d, 4))
    for i in range(5): x = .15 + i * (w - .3) / 4; kot('plester', (x - .12, -1.5, lt), (x + .12, -1.26, 3.0), c, 'bt'); kol((x - .12, -1.5, 0), (x + .12, -1.26, 3)); kot('plester', (x - .16, -1.54, lt), (x + .16, -1.22, lt + .5), h_, 'b')
    kot('plester', (0, -1.5, 3.0), (w, -1.26, 3.3), c, ''); kot('beton', (-.25, -1.75, 3.6), (w + .25, d + .2, 3.72), (1.4, 1.4, 1.3), ''); kot('plester', (-.25, -1.75, 3.3), (w + .25, -1.6, 3.62), h_, ''); q('plester', [(-.2, 0, 3.32), (w + .2, 0, 3.32), (w + .2, -1.7, 3.32), (-.2, -1.7, 3.32)], (1.5, 1.5, 1.4))
    atap(1.2, w - 1.2, 1, d - 1, 3.72, 1.5, 'limas', (.55, 1.4, 2.2), h_, .3); bubut('polos', (w / 2, d / 2, 5.05), [(.95, 0), (1.0, .1), (1.02, .45), (.86, .85), (.5, 1.2), (.14, 1.42), (.05, 1.6), (.04, 2.1)], 20, (.95, .95, .92))
    gbr('papan', [(3.6, -1.78, 3.05), (6.4, -1.78, 3.05), (6.4, -1.78, 4.0), (3.6, -1.78, 4.0)], PAPAN(0, 4), (.75, .75, .75)); kot('polos', (3.6, -1.77, 3.05), (6.4, -1.7, 4.0), (.2, .4, .3), 'd')
    sil('polos', [(w - .4, .4, 3.7), (w - .4, .4, 8.2)], .05, 6, PIPA)
    for a in (0, 2.1, 4.2): sil('polos', [(w - .4, .4, 7.7), (w - .4 + .5 * math.cos(a), .4 + .5 * math.sin(a), 7.75)], [.05, .22], 8, (.7, .7, .72))
    for i in range(3): pot_(.6 + i * .5, -1.95, 0, 1.)
# ambang pintu belakang, pot, dan barang rumah di sepanjang gang
def pintu_gang(x, y, putar, kc, dc):
    with di(x, y, putar): kot('plester', (-.62, -.16, 0), (.62, .02, 2.42), (1.3, 1.25, 1.1), 'bl'); kusen(-.5, .5, .06, 2.2, -.2, KUSEN[kc], False); q('papan_kayu', [(-.44, -.175, .06), (.44, -.175, .06), (.44, -.175, 2.14), (-.44, -.175, 2.14)], dc); miring('seng', -.8, .8, -.75, 2.32, -.05, 2.62, (1, 1, 1), .03); kot('beton', (-.6, -.5, 0), (.6, -.16, .07), (.9, .9, .86))
for y, kc, dc in ((62, 'hijau', (.7, .8, .5)), (51.5, 'coklat', (.6, .36, .2)), (31, 'biru', (.4, .6, .85)), (18.5, 'putih', (.9, .88, .8))): pintu_gang(102.2, y, -90, kc, dc); [pot_(101.98, y + 1.0 + i * .45, 0, random.uniform(.7, 1.)) for i in range(random.randint(1, 3))]
for y, kc, dc in ((57, 'biru', (.45, .62, .8)), (46, 'hijau', (.7, .5, .3)), (28, 'coklat', (.65, .42, .26)), (13.5, 'hijau', (.6, .75, .5))): pintu_gang(99.8, y, 90, kc, dc); [pot_(100.02, y - 1.0 - i * .45, 0, random.uniform(.7, 1.)) for i in range(random.randint(1, 3))]
# tanah dijual
tembok(62.2, 40.3, 63.5, 40.3, 1.6, 'bata', (1, 1, 1)); tembok(77, 40.3, 79.8, 40.3, 1.6, 'bata', (1, 1, 1)); gbr('papan', [(65, 41.2, .9), (66.6, 41.2, .9), (66.6, 41.2, 1.7), (65, 41.2, 1.7)], PAPAN(2, 4), (.8, .8, .8)); [kot('papan_kayu', (x, 41.21, 0), (x + .05, 41.26, 1.7), KAYU, 'bt') for x in (65.1, 66.45)]
pohon(71, 49, 7.5, 3.4, n=80)
for a in ((64.5, 45), (66, 47.5), (75.5, 44.5), (77.5, 47), (68, 53)): pisang(*a, random.uniform(1.8, 2.7))
for _ in range(26): semak(random.uniform(63, 79), random.uniform(43, 58), random.uniform(.35, .9))
# ---------- selatan gang tengah (menghadap utara) ----------
for x1, w, k in ((29, 12.5, dict(cat='merahmuda', kc='coklat', gaya=2, jemur=True)), (43.5, 13, dict(cat='abu', kc='hijau', jenis='pelana', gaya=1, motor=True)), (60, 13, dict(cat='kuning', kc='hijau', gaya=0, toren_=True)), (77.5, 14, dict(cat='putih', kc='coklat', gaya=1, jemur=True)), (93.5, 14, dict(cat='toska', kc='putih', jenis='pelana', gaya=0, motor=True))):
    with utara(x1, 37.4): rumah(w, 7., 2.3, **k)
# ---------- utara jalan selatan ----------
with di(16.3, 7.0): rumah(13, 8, 3, 'krem', 'hijau', 'limas', 3.1, 1.5, 1, motor=True, jemur=True)
with di(70.3, 7.0): rumah(13, 8, 3, 'hijau', 'putih', 'limas', 3.1, 1.6, 0, toren_=True)
with di(84.3, 7.0): rumah(14.6, 8, 3, 'jingga', 'coklat', 'pelana', 3.1, 1.4, 2, motor=True)
# kebun mangga dan pos ronda
pohon(36, 14.5, 8, 3.8, n=90); pohon(32, 20.5, 6.5, 2.8, n=54); pohon(41, 21, 6, 2.6, n=50)
for a in ((31, 10.5), (32.6, 12.2), (41.2, 12.5), (39.8, 24)): pisang(*a, random.uniform(1.8, 2.6))
for _ in range(16): semak(random.uniform(30.5, 42.5), random.uniform(9.5, 24), random.uniform(.3, .7))
with di(33.6, 7.4):
    lt = .55; kot('papan_kayu', (0, 0, lt - .08), (2.6, 2.2, lt), (.72, .5, .3), ''); kol((0, 0, 0), (2.6, 2.2, lt), False)
    for a in (.06, 2.54):
        for b in (.06, 2.14): kot('papan_kayu', (a - .06, b - .06, 0), (a + .06, b + .06, 2.35), (.55, .38, .24), 'bt'); kol((a - .06, b - .06, 0), (a + .06, b + .06, 2.3))
    kot('papan_kayu', (0, 2.1, lt), (2.6, 2.16, 1.35), (.9, .75, .5), ''); kot('papan_kayu', (0, 0, lt), (.05, 2.1, 1.05), (.9, .75, .5), ''); atap(0, 2.6, 0, 2.2, 2.35, .85, 'limas', (.9, .9, .9), (.12, .3, .5), .4); gbr('papan', [(.5, -.42, 2.02), (2.1, -.42, 2.02), (2.1, -.42, 2.42), (.5, -.42, 2.42)], PAPAN(1, 4), (.8, .8, .8)); sil('papan_kayu', [(2.2, -.1, 1.15), (2.2, -.1, 1.75)], .075, 8, (.45, .3, .18), TI)
# ---------- KOS ----------
with di(45.2, 13.0):
    w, d = 22., 6.; h = 3.1; lt = .18; tr = 1.7; c = CAT['krem']; k = KUSEN['hijau']; pl = (.42, .55, .42); kot('keramik', (0, 0, 0), (w, tr, lt)); kol((0, 0, 0), (w, tr, lt), True); P, J = [], []
    for i in range(6): a = .5 + i * 3.62; P.append((a, a + .9, lt, 2.25)); J.append((a + 1.35, a + 2.65, 1.0, 2.2))
    muka(0, w, .75, h, tr, P + J, .16, 'plester', c); muka(0, w, 0, .75, tr, P, .16, 'plester', pl)
    for i, a in enumerate(P): pintu(*a, tr, k, (.72, .82, .52)); angin(a[0], a[1], tr); [kot('polos', (a[0] + .1 + s_, tr - .5, lt), (a[0] + .19 + s_, tr - .25, lt + .025), random.choice(((.1, .25, .5), (.5, .1, .1), (.1, .1, .1))), 'b', E=TI) for s_ in (0, .13)] if i != 2 else None
    for a in J: jendela(*a, tr, k, True); angin(a[0], a[1], tr)
    y1 = tr + d; q('plester', [(0, y1, 0), (0, tr, 0), (0, tr, h), (0, y1, h)], c); q('plester', [(w, tr, 0), (w, y1, 0), (w, y1, h), (w, tr, h)], c); q('plester', [(w, y1, 0), (0, y1, 0), (0, y1, h), (w, y1, h)], c); atap(0, w, tr, y1, h, 1.9, 'limas', (1, 1, 1), k, .5); kol((0, tr, 0), (w, y1, h))
    for i in range(8): x = .12 + i * (w - .24) / 7; kot('plester', (x - .08, .1, lt), (x + .08, .26, 2.45), c, 'bt'); kot('plester', (x - .11, .07, lt), (x + .11, .29, .5), pl, 'b'); kol((x - .09, .1, 0), (x + .09, .26, 2.4))
    kot('plester', (0, .11, 2.45), (w, .25, 2.62), c, ''); miring('asbes', -.25, w + .25, -.45, 2.50, tr + .02, 2.96, (1, 1, 1), .04, k)
    for x in (3.3, 10.6, 14.2, 17.9, 21.4): pot_(x, .45, lt, random.uniform(.8, 1.15))
    benda('kursi', 5.6, 1.0, 10, lt); benda('kursi', 12.9, 1.05, -15, lt); benda('kursi', 13.7, 1.0, 20, lt); sil('polos', [(8.0, .5, lt), (8.0, .5, lt + .3)], [.12, .16], 14, (.12, .3, .75), TI)
    gbr('papan', [(9.0, tr - .02, 1.35), (9.0 + .55, tr - .02, 1.35), (9.55, tr - .02, 1.72), (9.0, tr - .02, 1.72)], PAPAN(1, 6), (.75, .75, .75))
    jemuran(15.5, -2.0, 21.0, -2.0); pohon(1.8, -3.4, 5.5, 2.3, n=54); benda('mulai', 7.6, -1.6, 180); benda('motor_pemain', 10.2, -2.6, 200)
    miring('seng', 16.6, 21.8, -5.6, 2.1, -3.4, 2.5, (1, 1, 1))
    for x in (16.7, 21.7): [sil('polos', [(x, y, 0), (x, y, z)], .03, 6, PIPA) for y, z in ((-5.5, 2.1), (-3.5, 2.5))]; [kol((x - .06, y - .06, 0), (x + .06, y + .06, 2)) for y in (-5.5, -3.5)]
    benda('motor', 17.8, -4.4, 95, 0, warna=0); benda('motor', 19.0, -4.5, 88, 0, warna=4); benda('motor', 20.4, -4.4, 92, 0, warna=1)
with di(44.2, 6.9): pagar(0, 24.6, 1.55, (9.4, 14.8), 0, (1.35, 1.25, 1.0), True); kot('papan_kayu', (5.6, -.13, .75), (7.8, -.08, 1.42), KAYU); gbr('papan', [(5.62, -.135, .77), (7.78, -.135, .77), (7.78, -.135, 1.40), (5.62, -.135, 1.40)], PAPAN(0, 1), (.8, .8, .8))
tembok(44.2, 7, 44.2, 26, 1.7); tembok(68.8, 7, 68.8, 26, 1.7)
# ---------- selatan dan barat ----------
for x1, w, k in ((26, 13, dict(cat='biru', kc='putih', gaya=1)), (40, 13, dict(cat='krem', kc='coklat', gaya=0, jenis='pelana')), (55, 14, dict(cat='putih', kc='hijau', gaya=2, toren_=True)), (70, 14, dict(cat='toska', kc='coklat', gaya=0)), (85, 14, dict(cat='merahmuda', kc='putih', gaya=1, jenis='pelana')), (99.5, 13.5, dict(cat='abu', kc='biru', gaya=0))):
    with utara(x1, 2.5): rumah(w, 7, 2.2, rinci=False, **k)
tembok(3, 2.5, 13, 2.5); tembok(99.5, 2.5, 102.3, 2.5)
for y0, w, k in ((3.4, 13, dict(cat='jingga', kc='putih', gaya=0)), (17, 13, dict(cat='hijau', kc='coklat', gaya=2, jenis='pelana')), (31, 14, dict(cat='putih', kc='biru', gaya=1, jemur=True)), (46, 12.5, dict(cat='krem', kc='hijau', gaya=0, toren_=True)), (59, 13, dict(cat='toska', kc='putih', gaya=1, jenis='pelana'))):
    with di(11.1, y0, 90): rumah(w, 7, 2.2, rinci=False, **k)
with di(16.1, 27.3, -90): pagar(0, 4.5, 1.6, None, 0)
with di(16.0, 64.5, -90): pagar(0, 24, 1.8, (15, 18), 0, (1.2, 1.15, 1.0))
with di(16.0, 37.4, -90): pagar(0, 13.6, 1.7, None, 2)
for y1, w, k in ((22, 13, dict(cat='kuning', kc='coklat', rinci=False)), (44, 14, dict(cat='biru', kc='putih', jenis='pelana', rinci=False)), (68, 14, dict(cat='krem', kc='hijau', rinci=False))):
    with di(103.6, y1, -90): rumah(w, 7, 1.6, hp=0, teras=False, **k)
# gapura gang dan hajatan di dua ujung jalan utama
for x in (99.75, 102.25): kot('plester', (x - .18, 73.6, 0), (x + .18, 73.96, 3.3), (1.0, 1.4, 1.0), 'b'); kol((x - .18, 73.6, 0), (x + .18, 73.96, 3.3))
kot('plester', (99.4, 73.58, 3.0), (102.6, 73.98, 3.35), (1.7, 1.6, 1.3), ''); gbr('papan', [(102.1, 74.0, 2.62), (99.9, 74.0, 2.62), (99.9, 74.0, 3.5), (102.1, 74.0, 3.5)], PAPAN(1, 1), (.8, .8, .8)); kot('polos', (99.9, 73.98, 2.62), (102.1, 73.99, 3.5), (.1, .3, .2), 'l')
for x0, arah in ((-21, 1), (124, -1)):
    for k in range(4):
        a = x0 - arah * (k * 4 + 4); x_, X_ = min(a, a + 4 * arah), max(a, a + 4 * arah)
        for s_ in range(8): xa, xb = x_ + (X_ - x_) * s_ / 8, x_ + (X_ - x_) * (s_ + 1) / 8; za, zb = 3.0 + .5 * math.sin(math.pi * s_ / 8), 3.0 + .5 * math.sin(math.pi * (s_ + 1) / 8); c = ((1.3, .35, .25), (1.6, 1.5, 1.3), (.3, .5, 1.1), (1.5, 1.1, .3))[s_ % 4]; q('polos', [(xa, 73.8, za), (xb, 73.8, zb), (xb, 80.2, zb), (xa, 80.2, za)], c); q('polos', [(xa, 80.2, za - .01), (xb, 80.2, zb - .01), (xb, 73.8, zb - .01), (xa, 73.8, za - .01)], c)
        for y in (73.9, 80.1): sil('polos', [(a, y, 0), (a, y, 3.0)], .03, 5, PIPA)
    xk = x0 - arah * .6; p = [(xk, 74.2, .3), (xk, 79.8, .3), (xk, 79.8, 1.5), (xk, 74.2, 1.5)]
    gbr('papan', p if arah > 0 else [p[1], p[0], p[3], p[2]], PAPAN(2, 3, 2, 1), (.8, .8, .8)); kot('polos', (min(xk - .02 * arah, xk - .06 * arah), 74.2, .3), (max(xk - .02 * arah, xk - .06 * arah), 79.8, 1.5), (.4, .35, .3), 'a' if arah > 0 else 'i'); kol((min(xk, xk - arah), 72, 0), (max(xk, xk - arah), 84, 4))
    for i in range(6): benda('kursi', x0 - arah * (3 + 1.6 * (i // 2)), 75.4 + 1.3 * (i % 2), 90 * arah)
# lingkaran luar: pepohonan jauh menutup cakrawala
for i in range(230):
    t = random.random(); x, y = (random.uniform(-40, 160), random.choice((random.uniform(-15.5, -10.5), random.uniform(97.5, 99.8)))) if t < .72 else (random.choice((random.uniform(-39, -8), random.uniform(119, 158))), random.uniform(-10, 70))
    r = random.uniform(1.6, 2.7); rimbun((x, y, r * random.uniform(.8, 1.7)), r, 7, (DM, DP, DL), r * 1.5, (1.15, 1.15, 1.15))
for i in range(16): x = random.choice((random.uniform(-36, -10), random.uniform(120, 156))); kelapa(x, random.uniform(0, 68), random.uniform(7, 11))
# batas tak terlihat di sekeliling yang belum dibuka
for a in ((-45, -20, 0, -8, 100, 9), (GX0, -20, 0, GX1, -9, 9), (GX0, 96, 0, GX1, 99, 9), (118, -20, 0, 121, 72, 9), (-45, 71, 0, 4, 72, 9), (104, 71.5, 0, 121, 72, 9)): KOL.append(list(a))
# ---------- tiang, kabel, tanaman tepi ----------
TU = [(x, 73.2) for x in (-34, 6, 40.5, 71.0, 98.95, 130)]; TB = [(16.0, 66), (16.0, 41), (16.0, 25.5), (16.0, 7.2)]; TG = [(43.6, 7.4), (69.4, 7.4), (99.4, 38.0), (99.5, 7.6)]
for i, (x, y) in enumerate(TU): tiang(x, y, 8, True, (0, 1.6))
for i, (x, y) in enumerate(TB + TG): tiang(x, y, 7.2, i % 2 == 0, (-1.2, 0) if i < 4 and i % 2 == 0 else (0, -1.2) if i in (4, 5) else None)
for L_, z in ((TU, 7.75), (TB, 6.95)):
    for a, b in zip(L_, L_[1:]): [kabel((a[0] + o * (y_ := (0 if L_ is TB else 0)) + (o if L_ is TB else 0), a[1] + (0 if L_ is TB else o), z), (b[0] + (o if L_ is TB else 0), b[1] + (0 if L_ is TB else o), z), .5) for o in (-.55, 0, .55)]; kabel((a[0], a[1], z - 1.0), (b[0], b[1], z - 1.0), .6, .022); kabel((a[0] + .2, a[1], z - 1.3), (b[0] + .2, b[1], z - 1.3), .75, .016)
for a, b, l in ((TB[3], TG[0], .5), (TG[0], TG[1], .5), (TG[1], TG[3], .6), (TB[0], TU[2], .5), (TG[2], TU[4], .7), (TG[3], TG[2], .6)): kabel((*a, 6.6), (*b, 6.6), l, .018); kabel((*a, 6.2), (*b, 6.2), l * 1.2)
for a, b in (((40.5, 73.2, 6.6), (44, 67, 3.4)), ((71, 73.2, 6.6), (78, 67, 3.5)), ((98.95, 73.2, 6.6), (95, 70, 3.2)), ((40.5, 73.2, 6.6), (42, 85, 3.6)), ((71, 73.2, 6.6), (66, 85, 5)), ((43.6, 7.4, 6), (46, 15, 3.2)), ((69.4, 7.4, 6), (66, 15, 3.2)), ((16, 25.5, 6), (9, 24, 3.2)), ((16, 41, 6), (20, 44, 3.2)), ((99.4, 38, 6), (92, 35, 3.2))): kabel(a, b, .35, .009)
for a in ((104, 25), (105, 47), (3.5, 16.6), (8, 30.3), (8, 45.4), (30.6, 26.2), (46, 27), (62, 28), (79, 28), (81, 57), (23, 54), (57, 55), (96.5, 58), (47.6, 48.5)): pisang(a[0], a[1], random.uniform(1.9, 2.8))
for a in ((108, 24, 7), (109, 46, 7.5), (4, 44.8, 6.5), (30, 56, 7), (54, 58, 7.5), (92, 55, 7), (80, 26.5, 6.5), (46.5, 30, 6), (22, 22, 6), (92, 24, 6.5), (20, -9, 7), (48, -9.5, 7), (78, -9, 7)): pohon(*a, 2.9, n=52)
for a in ((40, 58), (66, 60), (110, 60), (-2, 32), (112, 34), (62, -11), (34, 29.5), (88, 60), (5, -8)): kelapa(*a, random.uniform(8, 11.5))
for _ in range(60): semak(random.choice((random.uniform(18, 98),)), random.choice((random.uniform(26, 29), random.uniform(54, 62), random.uniform(23.5, 26))), random.uniform(.4, 1.0), (DS, DL, DM))
for x, y, z in ((102.75, 12, 2.0), (102.75, 33, 1.7), (102.8, 56, 2.0), (102.75, 63, 2.1), (99.2, 20, 1.8), (99.2, 50, 1.9), (44.0, 18, 1.7), (68.95, 12, 1.7), (15.95, 60, 1.8), (15.9, 32, 1.7)): [semak(x + random.uniform(-.1, .1), y + i * .7, random.uniform(.5, .8), (DB, DB, DS), z - .35) for i in range(4)]
for _ in range(900):
    s_ = random.random(); x, y = (random.uniform(-20, 124), random.choice((72.45, 80.45, 82.9))) if s_ < .22 else (random.choice((15.55, 11.4)), random.uniform(7, 72)) if s_ < .42 else (random.choice((99.85, 102.15)), random.uniform(7, 72)) if s_ < .62 else (random.uniform(17, 99), random.choice((37.95, 40.05))) if s_ < .8 else (random.uniform(16, 99), random.choice((2.9, 6.6))) if s_ < .92 else (random.uniform(63, 79), random.uniform(41, 60))
    if (52 < x < 60 and 6 < y < 8) or (17 < x < 28 and y > 70) or (88 < x < 98 and y > 70): continue
    rumput(x + random.uniform(-.06, .06), y + random.uniform(-.06, .06), random.uniform(.12, .34))
for x, y in ((29.8, 71.0), (51.2, 71.6), (70.6, 71.8), (86.2, 71.9), (87.2, 66), (38.2, 83.2), (61, 83.3)): pot_(x, y, 0, random.uniform(1.2, 1.7))
# orang lewat: jalur bolak-balik
JALUR = [dict(siapa='warga1', titik=[[101.0, 70], [101.0, 8], [72, 5.6], [57, 5.4]]), dict(siapa='warga2', titik=[[22, 39.3], [97, 39.2]]), dict(siapa='warga3', titik=[[29, 73.3], [97, 73.2]])]
