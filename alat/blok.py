# Blok Mataram +62: denah, bangunan, tanaman. X timur, Y utara, Z atas, satuan meter.
# blender -b --factory-startup -P blok.py -- mode=foto|panggang
import bpy, bmesh, math, random, sys, os, time, json, contextlib
import numpy as np
from mathutils import Vector, Matrix
R_ = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); TEK = R_ + '/game/tekstur'; ASET = R_ + '/aset'; OUT = R_ + '/bangun'
ARG = dict(a.split('=') for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
random.seed(62); bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; T0 = time.time()
UK = dict(plester=2., lumut=3.2, beton=2.5, bata=1.6, seng=1.8, asbes=2., genteng=2.5, papan_kayu=1.5, aspal=4., paving=1.6, tanah=2.4, rumput=3., rolling=2., trotoar=2., keramik=1.2, polos=1.)
TM = [Matrix.Identity(4)]
@contextlib.contextmanager
def di(x, y, putar=0, z=0):
    TM.append(TM[-1] @ Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(putar), 4, 'Z')); yield; TM.pop()
class Ember:
    def __init__(s): s.v, s.f, s.uv, s.c, s.m, s.h = [], [], [], [], [], []
ST, TI, TN = Ember(), Ember(), Ember(); KOL, LANTAI = [], []; BENDA = []
def tambah(E, mat, pts, faces, uvs, col, halus=False):
    b = len(E.v); M = TM[-1]; E.v += [tuple(M @ Vector(p)) for p in pts]
    for f, u in zip(faces, uvs): E.f.append(tuple(b + i for i in f)); E.uv.append(u); E.c.append(col); E.m.append(mat); E.h.append(halus)
def q(mat, p, col=(1, 1, 1), uv=None, uk=None, E=None):
    p = [Vector(a) for a in p]
    if uv is None:
        n = (p[1] - p[0]).cross(p[2] - p[0]); k = uk or UK[mat]; ax = max(range(3), key=lambda i: abs(n[i])); w = TM[-1].translation
        if ax == 2: uv = [((a.x + w.x) / k, (a.y + w.y) / k) for a in p]
        elif ax == 1: uv = [((a.x + w.x) / k, a.z / k) for a in p]
        else: uv = [((a.y + w.y) / k, a.z / k) for a in p]
    tambah(E or ST, mat, p, [tuple(range(len(p)))], [uv], col)
def kot(mat, a, b, col=(1, 1, 1), lewat='b', uk=None, E=None):  # sisi: d depan(-y) l belakang(+y) i kiri(-x) a kanan(+x) t atas b bawah
    x0, y0, z0 = a; x1, y1, z1 = b
    F = dict(d=((x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)), l=((x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1)), i=((x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1)), a=((x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)), t=((x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)), b=((x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0)))
    for k, p in F.items():
        if k not in lewat: q(mat, p, col, uk=uk, E=E)
def sil(mat, tt, r, sisi=8, col=(1, 1, 1), E=None, tutup=True, halus=True):
    tt = [Vector(t) for t in tt]; n = len(tt); rs = r if isinstance(r, (list, tuple)) else [r] * n; vs, a = [], None; k0 = UK.get(mat, 1)
    pj = [0.]
    for i in range(1, n): pj.append(pj[-1] + (tt[i] - tt[i - 1]).length)
    for i, t in enumerate(tt):
        d = (tt[min(i + 1, n - 1)] - tt[max(i - 1, 0)]).normalized(); a = d.orthogonal().normalized() if a is None else (a - d * a.dot(d)).normalized(); b = d.cross(a)
        vs += [t + (a * math.cos(2 * math.pi * k / sisi) + b * math.sin(2 * math.pi * k / sisi)) * rs[i] for k in range(sisi)]
    fs, us = [], []; kl = 2 * math.pi * max(rs)
    for i in range(n - 1):
        for k in range(sisi): k2 = (k + 1) % sisi; fs.append((i * sisi + k, i * sisi + k2, (i + 1) * sisi + k2, (i + 1) * sisi + k)); us.append([(kl * (k + o) / sisi / k0, pj[j] / k0) for o, j in ((0, i), (1, i), (1, i + 1), (0, i + 1))])
    tambah(E or ST, mat, vs, fs, us, col, halus)
    if tutup:
        for idx in (list(range(sisi))[::-1], [(n - 1) * sisi + k for k in range(sisi)]): tambah(E or ST, mat, [vs[i] for i in idx], [tuple(range(sisi))], [[(.5 + .1 * math.cos(k), .5 + .1 * math.sin(k)) for k in range(sisi)]], col)
def bubut(mat, pusat, prof, sisi, col, E=None): sil(mat, [(pusat[0], pusat[1], pusat[2] + z) for r, z in prof], [max(r, .002) for r, z in prof], sisi, col, E, True)
def kol(a, b, lantai=False):  # penghalang kotak
    p = [TM[-1] @ Vector((x, y, 0)) for x in (a[0], b[0]) for y in (a[1], b[1])]; e = [round(v, 3) for v in (min(v.x for v in p), min(v.y for v in p), a[2], max(v.x for v in p), max(v.y for v in p), b[2])]; (LANTAI if lantai else KOL).append(e)
def benda(jenis, x, y, putar=0, z=0, **k): p = TM[-1] @ Vector((x, y, z)); h = math.degrees(TM[-1].to_euler().z) + putar; BENDA.append(dict(jenis=jenis, x=round(p.x, 3), y=round(p.y, 3), z=round(p.z, 3), h=round(h, 1), **k))
AT = lambda i, j, w=1, h=1, n=4, m=4: (i / n, 1 - (j + h) / m, (i + w) / n, 1 - j / m)
KACA, TERAS, JALAN = [], [], []; MALAM = ARG.get('waktu') == 'malam'  # muka jendela, lampu teras, lampu jalan (dipakai cahaya malam)
def gbr(mat, p, kotak, col=(1, 1, 1), E=None):
    u0, v0, u1, v1 = kotak
    if mat == 'papan' and .5 < u0 < .56 and v0 == .003: KACA.append(len(ST.f))
    q(mat, p, col, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], E=E)
PAPAN = lambda i, j, w=1, h=1: AT(i, j, w, h, 4, 8)
# ---------- warna ----------
KAYU = (.62, .40, .24); GELAP = (.05, .05, .05); PIPA = (.62, .63, .62); HITAM = (.06, .06, .065)
CAT = dict(krem=(1.62, 1.42, 1.02), putih=(1.72, 1.68, 1.55), hijau=(1.02, 1.46, 1.02), toska=(.70, 1.30, 1.34), biru=(.86, 1.12, 1.50), merahmuda=(1.66, 1.18, 1.06), kuning=(1.66, 1.38, .72), abu=(1.12, 1.12, 1.08), jingga=(1.58, 1.02, .62))
KUSEN = dict(hijau=(.10, .34, .20), coklat=(.36, .20, .11), putih=(1.45, 1.45, 1.38), biru=(.12, .28, .52), abu=(.42, .42, .42))
# ---------- bagian rumah ----------
def muka(x0, x1, z0, z1, y, lub, t, mat, col):
    xs = sorted({x0, x1, *[v for l in lub for v in l[:2]]}); zs = sorted({z0, z1, *[min(z1, max(z0, v)) for l in lub for v in l[2:4]]})
    isi = lambda i, k: not any(a < (xs[i] + xs[i + 1]) / 2 < b and c < (zs[k] + zs[k + 1]) / 2 < d for a, b, c, d in [l[:4] for l in lub])
    for i in range(len(xs) - 1):
        k = 0
        while k < len(zs) - 1:
            if not isi(i, k): k += 1; continue
            j = k
            while j + 1 < len(zs) - 1 and isi(i, j + 1): j += 1
            q(mat, ((xs[i], y, zs[k]), (xs[i + 1], y, zs[k]), (xs[i + 1], y, zs[j + 1]), (xs[i], y, zs[j + 1])), col); k = j + 1
    for a, b, c, d in [l[:4] for l in lub]:
        c, d = max(c, z0), min(d, z1)
        if d <= c: continue
        q(mat, ((a, y, c), (a, y + t, c), (a, y + t, d), (a, y, d)), col); q(mat, ((b, y + t, c), (b, y, c), (b, y, d), (b, y + t, d)), col); q(mat, ((a, y + t, d), (b, y + t, d), (b, y, d), (a, y, d)), col)
        if c > z0 + .01: q(mat, ((a, y, c), (b, y, c), (b, y + t, c), (a, y + t, c)), col)
def kusen(a, b, c, d, y, kc, ambang):
    t, m = .06, .05; lw = 'bl'
    kot('polos', (a, y - .015, c), (a + t, y + m, d), kc, lw); kot('polos', (b - t, y - .015, c), (b, y + m, d), kc, lw); kot('polos', (a + t, y - .015, d - t), (b - t, y + m, d), kc, 'l')
    if ambang: kot('polos', (a - .04, y - .05, c - .03), (b + .04, y + m, c + t), kc, 'l')
def jendela(a, b, c, d, y, kc, teralis=False):
    kusen(a, b, c, d, y + .03, kc, True); gbr('papan', ((a, y + .09, c), (b, y + .09, c), (b, y + .09, d), (a, y + .09, d)), (.502 + random.random() * .05, .003, .56 + random.random() * .18, .247), (.62, .62, .62)); m = (a + b) / 2
    if b - a > .95: kot('polos', (m - .03, y + .02, c + .05), (m + .03, y + .08, d - .05), kc, 'bltt')
    if teralis:
        for k in range(1, 7): x = a + (b - a) * k / 7; kot('polos', (x - .007, y - .005, c + .05), (x + .007, y + .009, d - .05), HITAM, 'blt')
def pintu(a, b, c, d, y, kc, dc):
    kusen(a, b, c, d, y + .03, kc, False); q('papan_kayu', ((a, y + .08, c), (b, y + .08, c), (b, y + .08, d), (a, y + .08, d)), dc); kot('polos', (b - .17, y + .03, c + .95), (b - .13, y + .08, c + 1.09), PIPA, 'l')
def angin(a, b, y, z=2.36):
    n = 3
    for k in range(n): c = a + (b - a) * (k + .5) / n; q('polos', ((c - .09, y - .004, z), (c + .09, y - .004, z), (c + .09, y - .004, z + .2), (c - .09, y - .004, z + .2)), (.03, .03, .03)); kot('polos', (c - .11, y - .03, z + .2), (c + .11, y, z + .225), (.9, .88, .8), 'l')
LAMPU = []
def lampu(x, y, z, w=26, col=(1, .86, .66)): p = TM[-1] @ Vector((x, y, z)); LAMPU.append((tuple(p), w, col)); sil('polos', [(x - .6, y, z + .12), (x + .6, y, z + .12)], .022, 6, (3., 2.9, 2.7))
def atap(x0, x1, y0, y1, z, naik, jenis, col=(1, 1, 1), lis=(.4, .3, .22), t=.55):
    col = (col[0] * .80, col[1] * .92, col[2] * 1.05) if col[2] < 1.5 else col
    x0 -= t; x1 += t; y0 -= t; y1 += t; ym = (y0 + y1) / 2; zp = z + naik; z -= .02; L = math.hypot(ym - y0, zp - z); U = UK['genteng']
    d = (y1 - y0) / 2 if jenis == 'limas' else 0; d = min(d, (x1 - x0) / 2 - .4); a, b = x0 + d, x1 - d; bw = (.45, .36, .28)
    dep = [(x0, y0, z), (x1, y0, z), (b, ym, zp), (a, ym, zp)]; bel = [(x1, y1, z), (x0, y1, z), (a, ym, zp), (b, ym, zp)]
    q('genteng', dep, col, [(x0 / U, 0), (x1 / U, 0), (b / U, L / U), (a / U, L / U)]); q('genteng', bel, col, [(-x1 / U, 0), (-x0 / U, 0), (-a / U, L / U), (-b / U, L / U)])
    if d:
        Ls = math.hypot(d, zp - z); q('genteng', [(x1, y0, z), (x1, y1, z), (b, ym, zp)], col, [(y0 / U, 0), (y1 / U, 0), (ym / U, Ls / U)]); q('genteng', [(x0, y1, z), (x0, y0, z), (a, ym, zp)], col, [(-y1 / U, 0), (-y0 / U, 0), (-ym / U, Ls / U)])
        for p0, p1 in (((x0, y0), a), ((x0, y1), a), ((x1, y0), b), ((x1, y1), b)): sil('genteng', [(p0[0], p0[1], z + .03), (p1, ym, zp + .03)], .10, 5, col, None, False)
    sil('genteng', [(a, ym, zp + .02), (b, ym, zp + .02)], .12, 6, col)
    q('papan_kayu', [(x0, y1, z - .04), (x1, y1, z - .04), (x1, y0, z - .04), (x0, y0, z - .04)], bw)
    for p0, p1 in (((x0, y0), (x1, y0)), ((x1, y1), (x0, y1))) + ((((x1, y0), (x1, y1)), ((x0, y1), (x0, y0))) if d else ()): q('polos', [(*p0, z - .16), (*p1, z - .16), (*p1, z + .015), (*p0, z + .015)], lis)
    return a, b, ym, zp
def miring(mat, x0, x1, y0, z0, y1, z1, col=(1, 1, 1), t=.05, lis=(.35, .3, .26)):  # atap satu arah: (y0,z0) tepi rendah depan
    U = UK[mat]; L = math.hypot(y1 - y0, z1 - z0); ax = 1
    q(mat, [(x0, y0, z0), (x1, y0, z0), (x1, y1, z1), (x0, y1, z1)], col, [(x0 / U, 0), (x1 / U, 0), (x1 / U, L / U), (x0 / U, L / U)]); q(mat, [(x0, y1, z1 - t), (x1, y1, z1 - t), (x1, y0, z0 - t), (x0, y0, z0 - t)], tuple(c * .8 for c in col), [(x0 / U, L / U), (x1 / U, L / U), (x1 / U, 0), (x0 / U, 0)])
    q('polos', [(x0, y0 - .001, z0 - t - .08), (x1, y0 - .001, z0 - t - .08), (x1, y0 - .001, z0 + .01), (x0, y0 - .001, z0 + .01)], lis)
    for x in (x0, x1): p = [(x, y0, z0 - t), (x, y1, z1 - t), (x, y1, z1), (x, y0, z0)]; q('polos', p if x == x1 else p[::-1], lis)
def pagar(x0, x1, h, gerbang=None, gaya=0, col=(1, 1, 1), buka=False):
    ruas = [(x0, x1)] if not gerbang else [(x0, gerbang[0]), (gerbang[1], x1)]
    for a, b in ruas:
        if b - a < .15: continue
        hb = h if gaya == 0 else .75; mt, c = (('lumut', col) if gaya != 2 else ('bata', (1, 1, 1))); kot(mt, (a, -.07, 0), (b, .07, hb), c, 'bia'); kot('beton', (a, -.10, hb), (b, .10, hb + .06), (.8, .8, .76)); kol((a, -.09, 0), (b, .09, max(h, 1.2)))
        n = max(1, round((b - a) / 3))
        for k in range(n + 1): x = a + (b - a) * k / n; x = min(b - .12, max(a + .12, x)); kot(mt, (x - .12, -.12, 0), (x + .12, .12, h + .12), c); kot('beton', (x - .15, -.15, h + .12), (x + .15, .15, h + .19), (.8, .8, .76))
        if gaya:
            for k in range(1, int((b - a) / .16)): x = a + k * .16; kot('polos', (x - .009, -.009, hb + .05), (x + .009, .009, h), HITAM, 'bt', E=ST)
            for z in (hb + .18, h - .05): kot('polos', (a, -.012, z), (b, .012, z + .03), HITAM)
    if gerbang and not buka:
        a, b = gerbang; kol((a, -.05, 0), (b, .05, h)); c = random.choice((HITAM, (.10, .24, .16), (.30, .30, .31)))
        q('seng', [(a, 0, .1), (b, 0, .1), (b, 0, h * .62), (a, 0, h * .62)], tuple(v * 3 for v in c)); q('seng', [(b, .01, .1), (a, .01, .1), (a, .01, h * .62), (b, .01, h * .62)], tuple(v * 3 for v in c))
        for k in range(int((b - a) / .14)): x = a + .07 + k * .14; kot('polos', (x - .008, -.012, h * .62), (x + .008, .012, h + .02 + .1 * math.sin(math.pi * (x - a) / (b - a))), c, 'bt')
        for z in (.08, h * .62, h - .04): kot('polos', (a, -.02, z), (b, .02, z + .035), c)
def toren(x, y, z, w=(1.5, .62, .16)):
    for dx in (-.45, .45):
        for dy in (-.45, .45): sil('polos', [(x + dx * 1.15, y + dy * 1.15, z), (x + dx, y + dy, z + 1.3)], .03, 4, (.4, .4, .4))
    kot('polos', (x - .55, y - .55, z + 1.3), (x + .55, y + .55, z + 1.36), (.4, .4, .4), ''); bubut('polos', (x, y, z + 1.36), [(.48, 0), (.5, .05), (.5, 1.0), (.46, 1.08), (.2, 1.2), (.16, 1.26)], 14, w)
def rumah(w, d=7., s=3., cat='krem', kc='coklat', jenis='limas', h=3.0, hp=1.5, gaya=0, teras=True, plint=(.5, .55, .48), rinci=True, jemur=False, pot=True, lt=.16, toren_=False, motor=False, naik=1.9):
    c = CAT[cat]; k = KUSEN[kc]; dc = random.choice(((.55, .34, .20), (.9, .85, .7), (.32, .55, .42), (.70, .42, .24))); tr = 1.6 if teras else .5; yf = s + tr
    if hp: g = random.uniform(1., w - 3.8); pagar(0, w, hp, (g, g + 2.6), gaya, tuple(random.uniform(.85, 1.25) for _ in range(1)) * 3)
    x0, x1 = .5, w - .5; pd = x0 + (x1 - x0) * random.choice((.28, .5, .62)); P = [(pd, pd + .92, lt, 2.22)]; J = []
    for a, b in ((x0 + .5, pd - .4), (pd + 1.3, x1 - .5)):
        if b - a > 1.1: m = (a + b) / 2; lj = min(1.5, b - a); J.append((m - lj / 2, m + lj / 2, .95, 2.2))
        if b - a > 4.2: J[-1] = (a + .1, a + 1.5, .95, 2.2); J.append((b - 1.5, b - .1, .95, 2.2))
    lub = P + J; muka(x0, x1, .72, h, yf, lub, .16, 'plester', c); muka(x0, x1, 0, .72, yf, P, .16, 'plester', plint)
    for a in P: pintu(*a, yf, k, dc); angin(a[0], a[1], yf)
    for a in J: jendela(*a, yf, k, rinci and random.random() < .5); angin(a[0], a[1], yf)
    y1 = yf + d
    for x, nx in ((x0, -1), (x1, 1)):
        p = [(x, y1, 0), (x, yf, 0), (x, yf, h), (x, y1, h)]; q('plester', p if nx < 0 else [p[1], p[0], p[3], p[2]], c)
        if rinci:
            for ym in (yf + d * .3, yf + d * .72): a = [(x + nx * .012, ym + .5, 1.0), (x + nx * .012, ym - .5, 1.0), (x + nx * .012, ym - .5, 2.1), (x + nx * .012, ym + .5, 2.1)]; gbr('papan', a if nx < 0 else [a[1], a[0], a[3], a[2]], (.502, .003, .60, .247), (.55, .55, .55)); kot('polos', (min(x, x + nx * .05), ym - .56, .93), (max(x, x + nx * .05), ym + .56, .99), k); kot('polos', (min(x, x + nx * .03), ym - .56, 2.1), (max(x, x + nx * .03), ym + .56, 2.16), k)
    q('plester', [(x1, y1, 0), (x0, y1, 0), (x0, y1, h), (x1, y1, h)], c); a, b, ym, zp = atap(x0, x1, yf, y1, h, naik, jenis, tuple(random.uniform(.72, 1.08) for _ in range(1)) * 3, k)
    if jenis == 'pelana':
        for x, s_ in ((x0, 1), (x1, -1)): p = [(x, y1, h - .02), (x, yf, h - .02), (x, ym, zp - .28)]; q('plester', p if s_ > 0 else p[::-1], c)
    kol((x0, yf, 0), (x1, y1, h))
    if teras:
        TERAS.append(tuple(TM[-1] @ Vector((pd + .46, yf - .4, 2.42))))
        kot('keramik', (x0, s, 0), (x1, yf, lt)); kol((x0, s, 0), (x1, yf, lt), True); n = max(2, round((x1 - x0) / 3.2))
        for i in range(n + 1): x = x0 + .12 + (x1 - x0 - .24) * i / n; kot('plester', (x - .09, s + .1, lt), (x + .09, s + .28, 2.45), c, 'bt'); kot('plester', (x - .12, s + .07, lt), (x + .12, s + .31, .55), plint, 'b'); kol((x - .1, s + .1, 0), (x + .1, s + .28, 2.4))
        kot('plester', (x0, s + .11, 2.45), (x1, s + .27, 2.62), c, ''); miring(random.choice(('asbes', 'asbes', 'seng')), x0 - .25, x1 + .25, s - .45, 2.50, yf + .02, 2.94, (1, 1, 1), .04, k)
        if pot:
            for i in range(random.randint(2, 4)): pot_(x0 + .4 + random.random() * (x1 - x0 - .8), s + .5 + random.uniform(-.1, .15), lt, random.uniform(.7, 1.1))
        if rinci and random.random() < .7: benda('kursi', x0 + 1 + random.random() * (w - 3), yf - .5, random.uniform(-25, 25), lt)
    if jemur: jemuran(1, s * .5, min(w - 1, 5), s * .5)
    if toren_: toren(x1 - 1.2, y1 + 1.0, .1)
    if motor: benda('motor', w * .5, s * .5 + .2, random.choice((80, 100, 260)), 0, warna=random.randrange(5))
def ruko(w, d, papan, cat, lt=2, buka=False, isi=(2, 3)):
    c = CAT[cat]; h = 3.4 * lt + .5; x0, x1 = .1, w - .1; lub = [(x0 + .35, x1 - .35, 0, 2.9)]
    if lt == 2: lub += [(x0 + .8, x0 + 2.4, 4.5, 5.9), (x1 - 2.4, x1 - .8, 4.5, 5.9)]
    muka(x0, x1, 0, h, 0, lub, .2, 'plester', c); q('plester', [(x1, d, 0), (x0, d, 0), (x0, d, h), (x1, d, h)], (.9, .9, .85)); q('plester', [(x0, d, 0), (x0, 0, 0), (x0, 0, h), (x0, d, h)], (.95, .92, .85)); q('plester', [(x1, 0, 0), (x1, d, 0), (x1, d, h), (x1, 0, h)], (.95, .92, .85))
    q('beton', [(x0, 0, h - .35), (x1, 0, h - .35), (x1, d, h - .35), (x0, d, h - .35)], (.7, .7, .66)); kot('beton', (x0 - .05, -.05, h), (x1 + .05, .18, h + .08), (.8, .8, .76), '')
    for l in lub[1:]: jendela(*l, 0, KUSEN['abu'], True)
    kot('beton', (x0 - .05, -1.25, 3.05), (x1 + .05, 0, 3.17), (.9, .9, .86), 'l'); a, b = x0 + .35, x1 - .35
    gbr('papan', [(x0 + .1, -1.28, 3.0), (x1 - .1, -1.28, 3.0), (x1 - .1, -1.28, 3.95), (x0 + .1, -1.28, 3.95)], PAPAN(*papan), (.72, .72, .72)); kot('polos', (x0 + .1, -1.27, 3.0), (x1 - .1, -1.2, 3.95), (.3, .3, .3), 'd')
    if buka:
        kot('polos', (a, .05, 2.6), (b, .35, 2.9), PIPA, ''); y1 = 2.6; q('plester', [(a, y1, 0), (b, y1, 0), (b, y1, 2.9), (a, y1, 2.9)], (1.1, 1.05, .95)); q('plester', [(a, y1, 0), (a, .2, 0), (a, .2, 2.9), (a, y1, 2.9)][::-1], (1.1, 1.05, .95)); q('plester', [(b, .2, 0), (b, y1, 0), (b, y1, 2.9), (b, .2, 2.9)][::-1], (1.1, 1.05, .95)); q('plester', [(a, .2, 2.9), (b, .2, 2.9), (b, y1, 2.9), (a, y1, 2.9)][::-1], (1.3, 1.3, 1.2)); q('keramik', [(a, 0, .05), (b, 0, .05), (b, y1, .05), (a, y1, .05)])
        gbr('daun', [(a + .3, y1 - .02, .5), (b - .3, y1 - .02, .5), (b - .3, y1 - .02, 2.4), (a + .3, y1 - .02, 2.4)], AT(3, 3), (.6, .6, .6)); etalase(a + .5, .5, b - a - 1.8); kol((x0, y1 - .1, 0), (x1, d, h)); kol((x0, 0, 0), (a, y1, 3)); kol((b, 0, 0), (x1, y1, 3))
    if buka: lampu(w / 2, 1.3, 2.7, 34, (1, .95, .85))
    else: q('rolling', [(a, .12, 0), (b, .12, 0), (b, .12, 2.9), (a, .12, 2.9)], random.choice(((1.1, 1.12, 1.15), (.5, .85, 1.1), (.55, 1.0, .72)))); kol((x0, 0, 0), (x1, d, h))
def etalase(x, y, l, tg=1.):
    kot('papan_kayu', (x, y, 0), (x + l, y + .5, .42), KAYU); gbr('daun', [(x, y - .004, .42), (x + l, y - .004, .42), (x + l, y - .004, tg), (x, y - .004, tg)], (.505, .005, .745, .245), (.62, .62, .62)); kot('polos', (x, y, .42), (x + l, y + .5, tg), (.5, .55, .56), 'db')
    for a in (x, x + l - .025): kot('polos', (a, y - .012, 0), (a + .025, y + .012, tg), PIPA, 'bl')
    kot('polos', (x, y - .012, tg - .02), (x + l, y + .012, tg + .01), PIPA); kol((x, y, 0), (x + l, y + .5, tg))
# ---------- tanaman (cahaya per titik) ----------
DM, DP, DS, DB, DL = AT(0, 0), AT(1, 0), AT(2, 0), AT(3, 0), AT(2, 1); RP = AT(3, 1); KL, PS = AT(0, 1, 1, 2), AT(1, 1, 1, 2)
def kartu(p, n, uk, kot4, col, putar=None):
    n = Vector(n).normalized(); a = n.orthogonal().normalized(); a = Matrix.Rotation(random.uniform(0, 6.28) if putar is None else putar, 3, n) @ a; b = n.cross(a); p = Vector(p); e = uk / 2; gbr('daun', [p - a * e - b * e, p + a * e - b * e, p + a * e + b * e, p - a * e + b * e], kot4, col, TI)
def rimbun(p, r, n, jenis, uk, col=(1, 1, 1), rz=.75):
    for i in range(n):
        z = random.uniform(-.55, 1); w = random.uniform(0, 6.28); k = math.sqrt(max(0, 1 - z * z)); d = Vector((k * math.cos(w), k * math.sin(w), z)); t = random.uniform(.55, 1); e = .72 + .42 * (z * .5 + .5) * t; kartu(Vector(p) + Vector((d.x * r * t, d.y * r * t, d.z * r * rz * t)), d + Vector((random.uniform(-.5, .5), random.uniform(-.5, .5), random.uniform(.0, .7))), uk * random.uniform(.8, 1.15), random.choice(jenis), tuple(c * e for c in col))
def pohon(x, y, h=6., r=2.4, jenis=(DM, DM, DP), n=60):
    b = Vector((x, y, 0)); m = Vector((random.uniform(-.3, .3), random.uniform(-.3, .3), h * .5)); sil('papan_kayu', [b - Vector((0, 0, .1)), b + Vector((0, 0, .3)), b + m * .6, b + m], [.26, .19, .15, .12], 7, (.62, .52, .42), TI, False); kol((x - .2, y - .2, 0), (x + .2, y + .2, 3))
    for k in range(4): w = 1.57 * k + random.uniform(-.4, .4); sil('papan_kayu', [b + m * .92, b + m + Vector((math.cos(w) * r * .35, math.sin(w) * r * .35, h * .14)), b + m + Vector((math.cos(w) * r * .72, math.sin(w) * r * .72, h * .24))], [.10, .065, .03], 5, (.62, .52, .42), TI, False)
    rimbun((x + m.x, y + m.y, h * .74), r, int(n * 3.2), jenis, r * .50, (1.45, 1.4, 1.3))
def kelapa(x, y, h=9.):
    a, l = random.uniform(0, 6.28), random.uniform(.4, 1.4); tt = [(x + math.cos(a) * l * t * t, y + math.sin(a) * l * t * t, h * t - .1) for t in np.linspace(0, 1, 8)]; sil('papan_kayu', tt, [.22, .15, .135, .125, .12, .11, .11, .13], 7, (.85, .78, .68), TI, False); kol((x - .2, y - .2, 0), (x + .2, y + .2, 3)); p = Vector(tt[-1])
    for k in range(17):
        w = 2.4 * k; mu = k / 16; e0 = 1.25 - 1.45 * mu + random.uniform(-.1, .1); pj = random.uniform(2.9, 3.7); hh = Vector((math.cos(w), math.sin(w), 0)); sm = Vector((-hh.y, hh.x, 0)); L = [p.copy()]
        for i in range(6): s_ = e0 - i * .30; L.append(L[-1] + (hh * math.cos(s_) + Vector((0, 0, math.sin(s_)))) * pj / 6)
        for s_ in (-1, 1):
            for i in range(6):
                u0, v0, u1, v1 = KL; um = (u0 + u1) / 2; ue = u0 if s_ < 0 else u1; va, vb = v0 + (v1 - v0) * i / 6, v0 + (v1 - v0) * (i + 1) / 6; tr = Vector((0, 0, -.30)); W = .62; pts = [L[i], L[i] + sm * s_ * W + tr, L[i + 1] + sm * s_ * W + tr, L[i + 1]]; uv = [(um, va), (ue, va), (ue, vb), (um, vb)]; c = (.78 + .3 * (1 - mu),) * 3
                q('daun', pts if s_ > 0 else pts[::-1], (c[0], c[0] * .95, c[0] * .9), uv if s_ > 0 else uv[::-1], E=TI)
    for k in range(5): w = 1.26 * k; bubut('polos', (p.x + math.cos(w) * .2, p.y + math.sin(w) * .2, p.z - .32), [(.05, 0), (.11, .07), (.11, .16), (.04, .24)], 6, (.34, .40, .12), TI)
def pisang(x, y, h=2.2, n=8):
    m = Vector((random.uniform(-.2, .2), random.uniform(-.2, .2), h)); b = Vector((x, y, 0)); sil('polos', [b, b + m * .5, b + m], [.13, .10, .06], 7, (.40, .40, .18), TI, False); p = b + m; w = random.uniform(0, 6)
    for k in range(n):
        mu = k / (n - 1); w += 2.4; pj = random.uniform(1.7, 2.3); hh = Vector((math.cos(w), math.sin(w), 0)); sm = Vector((-hh.y, hh.x, 0)); e0 = .55 + .8 * mu; L = [p.copy()]
        for i in range(6): s_ = e0 - i * (.42 - .2 * mu); L.append(L[-1] + (hh * math.cos(s_) + Vector((0, 0, math.sin(s_)))) * pj / 6)
        for s_ in (-1, 1):
            for i in range(6):
                u0, v0, u1, v1 = PS; um = (u0 + u1) / 2; ue = u0 if s_ < 0 else u1; va, vb = v0 + (v1 - v0) * i / 6, v0 + (v1 - v0) * (i + 1) / 6; tr = Vector((0, 0, .05 if mu > .6 else -.08)); W = .30; pts = [L[i], L[i] + sm * s_ * W + tr, L[i + 1] + sm * s_ * W + tr, L[i + 1]]; uv = [(um, va), (ue, va), (ue, vb), (um, vb)]; c = random.uniform(.72, .95); q('daun', pts if s_ > 0 else pts[::-1], (c * .92, c * .92, c), uv if s_ > 0 else uv[::-1], E=TI)
def semak(x, y, r=.6, jenis=(DS, DL), z=0): rimbun((x, y, z + r * .5), r * .7, max(10, int(26 * r)), jenis, min(.62, r * .95), (1.35, 1.32, 1.25))
def rumput(x, y, uk=.35):
    for k in range(2): w = random.uniform(0, 3.14); a = Vector((math.cos(w), math.sin(w), 0)) * uk * .5; p = Vector((x, y, -.02)); gbr('daun', [p - a, p + a, p + a + Vector((0, 0, uk)), p - a + Vector((0, 0, uk))], RP, (.8, .82, .8), TI)
def pot_(x, y, z=0, sk=1., jenis=None):
    c = random.choice(((.86, .34, .17), (.86, .34, .17), (.10, .10, .10), (1.1, 1.1, 1.05), (.2, .42, .62))); r = .17 * sk; bubut('polos', (x, y, z), [(r * .68, 0), (r * .95, r * 1.5), (r * 1.08, r * 1.5), (r * 1.08, r * 1.75), (r * .9, r * 1.75), (r * .85, r * 1.55)], 10, c, TI); rimbun((x, y, z + r * 3.4), r * 1.7, 11, [jenis] if jenis else [random.choice((DS, DL, DB, DM))], r * 3.0, (1.3, 1.28, 1.2))
def jemuran(x0, y0, x1, y1, z=1.75):
    a, b = Vector((x0, y0, z)), Vector((x1, y1, z)); d = (b - a).normalized(); L = (b - a).length
    for p in (a, b): sil('polos', [(p.x, p.y, 0), (p.x, p.y, z + .05)], .02, 5, PIPA, TI)
    sil('polos', [a, a.lerp(b, .5) - Vector((0, 0, .06)), b], .004, 3, (.1, .2, .5), TI, False); t = .25; n = d.cross(Vector((0, 0, 1)))
    while t < L - .9:
        lb = random.uniform(.5, 1.0); tg = random.uniform(.6, 1.05); srg = random.random() < .35; c = random.choice(((1.2, 1.2, 1.15), (.25, .42, .75), (.75, .16, .14), (.12, .12, .14), (.9, .7, .2), (.2, .5, .42), (1.1, .6, .6))); m = 6
        for i in range(m):
            for j in range(3): f = lambda u, v: a + d * (t + lb * u) + n * (.035 * math.sin(u * 17 + v * 2) * (.3 + v)) - Vector((0, 0, .03 + tg * v)); p = [f(i / m, (j + 1) / 3), f((i + 1) / m, (j + 1) / 3), f((i + 1) / m, j / 3), f(i / m, j / 3)]; uv = (.501 + .248 * i / m, .499 - .248 * (j + 1) / 3, .501 + .248 * (i + 1) / m, .499 - .248 * j / 3); gbr('daun' if srg else 'polos', p, uv, (1, 1, 1) if srg else c, TI); gbr('daun' if srg else 'polos', [p[1], p[0], p[3], p[2]], uv, (.9, .9, .9) if srg else tuple(v * .9 for v in c), TI)
        t += lb + random.uniform(.08, .3)
def ban(x, y, z, r=.27, w=.09, datar=True, E=None):
    n = 14; vs, fs, us = [], [], []; pr = [(r - .07, -w / 2), (r - .015, -w / 2), (r, -w / 4), (r, w / 4), (r - .015, w / 2), (r - .07, w / 2)]
    for i in range(n):
        a = 2 * math.pi * i / n
        for p, h in pr: vs.append((x + p * math.cos(a), y + p * math.sin(a), z + h) if datar else (x + h, y + p * math.cos(a), z + p * math.sin(a)))
    for i in range(n):
        for k in range(6): a, b = i * 6, ((i + 1) % n) * 6; k2 = (k + 1) % 6; f = (a + k, b + k, b + k2, a + k2); fs.append(f if datar else f[::-1]); us.append([(0, 0)] * 4)
    tambah(E or TI, 'polos', vs, fs, us, (.05, .05, .052), True)
def tiang(x, y, h=7.5, besi=True, lampu=None):
    sil('beton', [(x, y, -.1), (x, y, h * .5), (x, y, h)], [.15, .12, .09], 10, (1, 1, .96)); kol((x - .15, y - .15, 0), (x + .15, y + .15, 4))
    if besi: sil('polos', [(x + .28, y + .06, -.1), (x + .28, y + .06, h * .8)], [.055, .045], 7, HITAM)
    kot('polos', (x - .7, y - .04, h - .35), (x + .7, y + .04, h - .27), (.4, .4, .4), '')
    for dx in (-.6, 0, .6): bubut('polos', (x + dx, y, h - .27), [(.03, 0), (.045, .05), (.025, .12)], 6, (.9, .86, .8), TI)
    if lampu: dx, dy = lampu; JALAN.append((x + dx, y + dy, h - .9)); sil('polos', [(x, y, h - 1.2), (x + dx * .5, y + dy * .5, h - .85), (x + dx, y + dy, h - .8)], .028, 5, PIPA, TI, False); kot('polos', (x + dx - .12, y + dy - .12, h - .86), (x + dx + .12, y + dy + .12, h - .76), (.9, .9, .85), '', E=TI)
def kabel(a, b, l, r=.012): a, b = Vector(a), Vector(b); sil('polos', [a.lerp(b, i / 9) - Vector((0, 0, l * 4 * (i / 9) * (1 - i / 9))) for i in range(10)], r, 3, (.03, .03, .03), TI, False, False)
exec(open(R_ + '/alat/denah.py').read())
exec(open(R_ + '/alat/panggang.py').read())
