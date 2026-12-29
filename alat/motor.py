# Motor matik rancangan sendiri, dibangun dari skrip. X ke depan, Y ke kiri, Z ke atas, poros roda belakang di x=0. Satuan meter.
import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, bmesh, math, os, sys, numpy as np
from mathutils import Vector, Matrix
A = dict(a.split('=', 1) for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
OUT = (AKAR + '/bangun'); bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
WB, RD, RB = 1.262, .250, .259  # jarak sumbu, jari-jari roda depan dan belakang
KEMUDI = Vector((-.446, 0, .895)); PORO = Vector((1.222, 0, .25))  # arah dan titik sumbu setang
# ---------- bahan ----------
M = {}
def bahan(n, w, kasar=.5, logam=0., lapis=0., tembus=0., pijar=None, normal=None):
    m = bpy.data.materials.new(n); p = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); I = p.inputs; I['Base Color'].default_value = (*w, 1); I['Roughness'].default_value = kasar; I['Metallic'].default_value = logam; I['Coat Weight'].default_value = lapis; I['Coat Roughness'].default_value = .06
    if tembus: I['Transmission Weight'].default_value = tembus
    if pijar: I['Emission Color'].default_value = (*pijar, 1); I['Emission Strength'].default_value = 1
    M[n] = m; return m
bahan('cat', (.150, .014, .018), .34, .25, .9); bahan('cat_gelap', (.018, .020, .022), .38, .1, .7); bahan('plastik', (.022, .023, .024), .62); bahan('plastik_kasar', (.030, .031, .032), .78); bahan('karet', (.020, .020, .021), .85); bahan('jok', (.022, .021, .021), .55)
bahan('velg', (.035, .036, .038), .38, .6, .5); bahan('aluminium', (.52, .53, .54), .38, 1.); bahan('mesin', (.23, .235, .24), .52, .9); bahan('krom', (.80, .81, .82), .09, 1.); bahan('besi', (.12, .12, .125), .5, .9); bahan('cakram', (.55, .55, .56), .25, 1.)
bahan('lampu_kaca', (.92, .94, .95), .03, 0, 0, .94); bahan('reflektor', (.88, .88, .88), .12, 1.); bahan('merah', (.50, .012, .010), .10, 0, .6); bahan('kuning', (.85, .27, .02), .12, 0, .6); bahan('kaca_spion', (.75, .78, .80), .02, 1.); bahan('layar', (.012, .014, .016), .08, 0, 1.); bahan('garis', (.80, .33, .10), .35, .1, .8); bahan('plat', (.86, .86, .84), .4)
BAG = {}  # nama kelompok bergerak -> daftar objek
def ke(o, k): BAG.setdefault(k, []).append(o); return o
def jadikan(n, vs, fs, mat, k, halus=True):
    me = bpy.data.meshes.new(n); me.from_pydata([tuple(v) for v in vs], [], fs); o = bpy.data.objects.new(n, me); S.collection.objects.link(o); me.materials.append(M[mat]); me.polygons.foreach_set('use_smooth', [halus] * len(me.polygons)); me.update(); return ke(o, k)
def luar(o):
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); bm.to_mesh(o.data); bm.free(); return o
# ---------- pembentuk ----------
def cr(P, n):  # kurva Catmull-Rom sepanjang sumbu 0
    P = np.asarray(P, float); k = len(P); Q = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]); t = np.linspace(0, 1, n, endpoint=False).reshape((-1,) + (1,) * (P.ndim - 1)); r = []
    for i in range(k - 1): a, b, c, d = Q[i:i + 4]; r.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.concatenate(r + [P[-1:]])
def patch(n, P, mat, k, tengah=False, nu=5, nv=5, tebal=.0028, tumpul=.0012, cermin=True, arah=-1):
    P = np.asarray(P, float)
    if tengah: q = P[:, 1:][:, ::-1].copy(); q[..., 1] *= -1; P = np.concatenate([q, P], 1)
    G = cr(np.swapaxes(cr(P, nu), 0, 1), nv); G = np.swapaxes(G, 0, 1); h, w = G.shape[:2]; r = []
    for s in ((1,) if tengah or not cermin else (1, -1)):
        V = G.reshape(-1, 3).copy(); V[:, 1] *= s; f = [(j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i) for j in range(h - 1) for i in range(w - 1)]; f = f if s > 0 else [x[::-1] for x in f]
        o = jadikan(n, V, f, mat, k); m = o.modifiers.new('t', 'SOLIDIFY'); m.thickness = tebal; m.offset = arah; m.use_even_offset = True; b = o.modifiers.new('b', 'BEVEL'); b.width = tumpul; b.segments = 2; b.limit_method = 'ANGLE'; b.angle_limit = math.radians(50); o['balik'] = 1; r.append(o)
    return r
def tabung(n, tt, r, mat, k, sisi=12, halus=4, tutup=True, gepeng=None):
    T = cr(tt, halus) if halus > 1 and len(tt) > 2 else np.asarray(tt, float); m = len(T); rs = np.interp(np.linspace(0, 1, m), np.linspace(0, 1, len(r)), r) if isinstance(r, (list, tuple)) else [r] * m; vs, fs = [], []; a = None
    for i in range(m):
        d = Vector(T[min(i + 1, m - 1)] - T[max(i - 1, 0)]).normalized(); a = (a - d * a.dot(d)).normalized() if a else (Vector((0, 1, 0)) if abs(d.y) < .9 else Vector((1, 0, 0))); a = (a - d * a.dot(d)).normalized(); b = d.cross(a)
        for j in range(sisi): w = 2 * math.pi * j / sisi; vs.append(Vector(T[i]) + (a * math.cos(w) * (gepeng or 1) + b * math.sin(w)) * rs[i])
    for i in range(m - 1):
        for j in range(sisi): j2 = (j + 1) % sisi; fs.append((i * sisi + j, i * sisi + j2, (i + 1) * sisi + j2, (i + 1) * sisi + j))
    if tutup: fs += [tuple(range(sisi))[::-1], tuple((m - 1) * sisi + j for j in range(sisi))]
    return luar(jadikan(n, vs, fs, mat, k))
def putar(n, prof, pusat, mat, k, seg=64, tutup=True, a0=0, a1=360):  # profil (r, y) diputar pada sumbu Y
    full = abs(a1 - a0) >= 360; N = seg if full else seg + 1; vs = [(pusat[0] + r * math.cos(math.radians(a0 + (a1 - a0) * i / seg)), pusat[1] + y, pusat[2] + r * math.sin(math.radians(a0 + (a1 - a0) * i / seg))) for i in range(N) for r, y in prof]; m = len(prof); fs = []
    for i in range(seg):
        for j in range(m if tutup else m - 1): a, b = i * m, ((i + 1) % N) * m; j2 = (j + 1) % m; fs.append((a + j, a + j2, b + j2, b + j))
    return luar(jadikan(n, vs, fs, mat, k))
def kotak(n, p, u, mat, k, rot=(0, 0, 0), tumpul=.004, seg=3):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); [setattr(v, 'co', Vector((v.co.x * u[0], v.co.y * u[1], v.co.z * u[2]))) for v in bm.verts]
    if tumpul: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(tumpul, min(u) * .45), segments=seg, profile=.6, affect='EDGES')
    R = Matrix.Translation(p) @ (Matrix.Rotation(math.radians(rot[2]), 4, 'Z') @ Matrix.Rotation(math.radians(rot[1]), 4, 'Y') @ Matrix.Rotation(math.radians(rot[0]), 4, 'X')); bmesh.ops.transform(bm, matrix=R, verts=bm.verts); me = bpy.data.meshes.new(n); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(n, me); S.collection.objects.link(o); me.materials.append(M[mat]); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); return ke(o, k)
def ekstrusi(n, garis, y0, y1, mat, k, tumpul=.006, seg=3, halus=6, cermin=False):  # garis tertutup di bidang XZ
    g = [(p[0], p[1]) for p in garis]; Q = np.array(g + g[:3], float); Q = np.concatenate([np.array(g[-1:], float), Q]); r = []
    for i in range(len(g)):
        a, b, c, d = Q[i:i + 4]; t = np.linspace(0, 1, halus, endpoint=False)[:, None]; r.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    L = np.concatenate(r); N = len(L); bm = bmesh.new(); va = [bm.verts.new((x, y0, z)) for x, z in L]; vb = [bm.verts.new((x, y1, z)) for x, z in L]; fa, fb = bm.faces.new(va), bm.faces.new(vb[::-1]); [bm.faces.new((va[i], vb[i], vb[(i + 1) % N], va[(i + 1) % N])) for i in range(N)]
    if tumpul: bmesh.ops.bevel(bm, geom=list({e for f in (fa, fb) for e in f.edges}), offset=tumpul, segments=seg, profile=.55, affect='EDGES')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); me = bpy.data.meshes.new(n); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(n, me); S.collection.objects.link(o); me.materials.append(M[mat]); me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); return ke(o, k)
def baut(p, r, k, mat='besi', arah='Y'):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=6, radius1=r, radius2=r * .94, depth=r * .9); bmesh.ops.transform(bm, matrix=Matrix.Translation(p) @ Matrix.Rotation(math.pi / 2, 4, 'X' if arah == 'Y' else 'Y' if arah == 'X' else 'Z') if arah != 'Z' else Matrix.Translation(p), verts=bm.verts); me = bpy.data.meshes.new('baut'); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new('baut', me); S.collection.objects.link(o); me.materials.append(M[mat]); return ke(o, k)
# ---------- roda ----------
def roda(cx, R, W, k, cakram):
    r = .1778; c = (cx, 0, R); h = W / 2
    pf = [(r + .001, -h * .72), (r + .012, -h * .86), (r + .030, -h * .99), (R - .030, -h * .98), (R - .016, -h * .86), (R - .006, -h * .60), (R - .0012, -h * .30), (R, 0)]; pf = pf + [(a, -b) for a, b in pf[:-1][::-1]] + [(r + .004, h * .5), (r + .004, -h * .5)]; putar('ban', pf, c, 'karet', k, 96)
    N = 30  # alur ban
    for i in range(N):
        for s in (1, -1):
            a = 2 * math.pi * (i + (.5 if s < 0 else 0)) / N; tt = [(cx + (R + .0004 - d) * math.cos(a + da), s * y, R + (R + .0004 - d) * math.sin(a + da)) for y, d, da in ((.004, 0, 0), (h * .30, .0010, .045), (h * .62, .0062, .085), (h * .86, .0155, .10))]; tabung('alur', tt, .0021, 'cat_gelap', k, 5, 3)
    v = [(r + .010, -.030), (r + .010, -.034), (r - .001, -.036), (r - .010, -.030), (r - .013, -.012), (r - .013, .012), (r - .010, .030), (r - .001, .036), (r + .010, .034), (r + .010, .030), (r + .002, .026), (r + .002, -.026)]; putar('velg', v, c, 'velg', k, 80)
    for i in range(5):
        a = 2 * math.pi * i / 5 + .3
        for s in (1, -1):
            pr = [(.034, s * .10), (.075, s * .115), (.120, s * .15), (r - .008, s * .215)]; C = [(cx + q * math.cos(a + w), 0, R + q * math.sin(a + w)) for q, w in pr]; tabung('jari', C, [.0125, .0095, .0082, .0098], 'velg', k, 10, 4, True, 1.25)
    putar('tromol', [(.0, -.036), (.040, -.036), (.044, -.030), (.044, .030), (.040, .036), (.0, .036)], c, 'velg', k, 32, False); putar('as', [(0, -.075), (.008, -.075), (.008, .075), (0, .075)], c, 'besi', k, 16, False); baut((cx, -.078, R), .011, k, 'krom'); baut((cx, .078, R), .011, k, 'krom')
    if cakram:
        putar('cakram', [(.062, -.0535), (.095, -.0535), (.095, -.0500), (.062, -.0500)], c, 'cakram', k, 72); putar('laba', [(.038, -.053), (.045, -.053), (.045, -.049), (.038, -.049)], c, 'velg', k, 32)
        for i in range(5): a = 2 * math.pi * i / 5; tabung('kaki', [(cx + .040 * math.cos(a), -.051, R + .040 * math.sin(a)), (cx + .066 * math.cos(a + .25), -.051, R + .066 * math.sin(a + .25))], .0042, 'velg', k, 8, 1)
        for i in range(30): a = 2 * math.pi * i / 30; q = .072 + .0075 * (i % 3); putar('lubang', [(0, -.0540), (.0026, -.0540), (.0026, -.0495), (0, -.0495)], (cx + q * math.cos(a), 0, R + q * math.sin(a)), 'cat_gelap', k, 8, False)
roda(WB, RD, .080, 'roda_depan', True); roda(0, RB, .090, 'roda_belakang', False)
# ---------- garpu, rem, spatbor depan (ikut setang) ----------
def garpu(t, y): return Vector((WB, y, RD)) + KEMUDI * t
for s in (1, -1):
    tabung('garpu_bawah', [garpu(-.018, s * .068), garpu(.05, s * .068), garpu(.27, s * .068)], [.017, .019, .0175], 'mesin', 'setang', 16, 1); tabung('garpu_atas', [garpu(.27, s * .068), garpu(.56, s * .068)], .0135, 'krom', 'setang', 16, 1); tabung('debu', [garpu(.262, s * .068), garpu(.292, s * .068)], [.0195, .0165], 'karet', 'setang', 16, 1)
kotak('kaliper', (WB - .078, -.060, RD + .062), (.048, .034, .075), 'mesin', 'setang', (0, 38, 0), .009); tabung('selang_rem', [(WB - .09, -.072, RD + .09), (WB - .14, -.080, RD + .19), (WB - .16, -.075, RD + .32), (WB - .22, -.05, RD + .46)], .0042, 'karet', 'setang', 8, 6)
sud = [6, 24, 46, 70, 95, 120, 143]; P = []
for i, a in enumerate(sud):
    lb = [.012, .040, .056, .063, .064, .060, .048][i]; r0 = [.292, .294, .290, .285, .281, .279, .279][i]; tr = [.006, .024, .040, .058, .078, .056, .034][i]; ar = math.radians(a); P.append([(WB + (r0 - tr * q) * math.cos(ar), lb * w, RD + (r0 - tr * q) * math.sin(ar)) for w, q in ((0, 0), (.45, .04), (.82, .20), (1.0, .55), (1.03, 1.0))])
patch('spatbor_depan', P, 'cat', 'setang', True, 5, 4)
# ---------- tameng depan ----------
hid = [(.945, .948, .925, .052, .905, .072), (.885, 1.012, .985, .070, .945, .100), (.815, 1.078, 1.045, .086, .990, .126), (.745, 1.128, 1.092, .098, 1.022, .143), (.675, 1.150, 1.110, .104, 1.030, .150), (.615, 1.138, 1.098, .098, 1.018, .143), (.572, 1.112, 1.075, .082, 1.005, .122)]
patch('hidung', [[(xc, 0, z), ((xc + xm) / 2 + .008, ym * .55, z), (xm, ym, z), (xe, ye, z - .004)] for z, xc, xm, ym, xe, ye in hid], 'cat', 'badan', True, 6, 5)
patch('sayap', [[(.888, .066, .902), (.892, .100, .888), (.862, .112, .880), (.845, .112, .878)], [(.930, .092, .852), (.930, .138, .838), (.878, .158, .826), (.850, .158, .822)], [(.974, .116, .782), (.970, .168, .765), (.895, .190, .750), (.856, .190, .745)], [(1.004, .132, .707), (.990, .186, .690), (.905, .206, .672), (.862, .205, .668)], [(1.004, .134, .627), (.985, .188, .610), (.905, .206, .592), (.868, .205, .588)], [(.978, .130, .547), (.955, .176, .530), (.895, .194, .512), (.866, .193, .508)], [(.930, .134, .465), (.912, .158, .455), (.878, .174, .440), (.858, .173, .436)], [(.888, .128, .400), (.878, .146, .394), (.860, .156, .385), (.848, .156, .382)]], 'cat', 'badan', False, 5, 5)
# lampu depan menempel pada bentuk hidung: bingkai gelap, dua mata, garis lampu, kaca
from mathutils.bvhtree import BVHTree
def permukaan(nm):
    vs, fs = [], []
    for o in BAG['badan']:
        if o.name.startswith(nm): b = len(vs); vs += [v.co.copy() for v in o.data.vertices]; fs += [tuple(b + i for i in q.vertices) for q in o.data.polygons]
    return BVHTree.FromPolygons(vs, fs)
HB = permukaan('hidung')
def hx(y, z, d=0.):
    h = HB.ray_cast(Vector((2, y, z)), Vector((-1, 0, 0)))
    if not h[0]: h = HB.find_nearest(Vector((1.2, y, z)))
    n = h[1] if h[1].x > 0 else -h[1]; q = h[0] + n * d; return (q.x, q.y, q.z)
def tempel(n, baris, d, mat, tebal, nu=4, nv=5, tumpul=.0008): return patch(n, [[hx(y * f, z + mir * (y * f) ** 2, d + (.0 if 0 < i < len(baris) - 1 and f < 1 else -.0015)) for f in (0, .35, .70, 1)] for i, (z, y, mir) in enumerate(baris)], mat, 'badan', True, nu, nv, tebal, tumpul)
tempel('lampu_bingkai', [(.758, .070, 1.2), (.744, .098, 1.2), (.705, .108, .9), (.664, .098, .5), (.648, .070, .5)], .0022, 'layar', .006); tempel('garis_lampu', [(.7415, .088, 1.2), (.7350, .092, 1.2)], .0046, 'plat', .003, 2, 5, .0006)
for s_ in (1, -1):
    c_ = Vector(hx(s_ * .044, .694, .0010)); n_ = (Vector((1, s_ * .30, .10))).normalized(); q_ = n_.to_track_quat('Y', 'Z').to_matrix().to_4x4()
    for nm, pf, mt in (('mata', [(0, -.004), (.018, -.002), (.0265, .0025), (.0275, .0045), (.0245, .0045), (.017, .0005), (0, -.001)], 'reflektor'), ('biji', [(0, .010), (.006, .0085), (.0105, .004), (.0115, -.001), (0, -.001)], 'lampu_kaca')): putar(nm, pf, (0, 0, 0), mt, 'badan', 36, False).matrix_world = Matrix.Translation(c_ + n_ * .0035) @ q_
for s_ in (1, -1): patch('sein_depan', [[hx(s_ * (.062 + .040 * t), .800 + .030 * t + dz, .0030) for t in (0, .33, .66, 1)] for dz in (.0065, 0, -.0065)], 'kuning', 'badan', False, 4, 5, .003, .001, False, 1 if s_ < 0 else -1)
# spatbor dalam dan sisi dalam tameng
patch('dalam_depan', [[(1.075, 0, .575), (1.055, .07, .575), (1.005, .120, .572)], [(1.000, 0, .520), (.990, .07, .518), (.955, .135, .515)], [(.930, 0, .430), (.925, .07, .428), (.900, .140, .428)], [(.888, 0, .340), (.885, .07, .338), (.868, .142, .340)], [(.862, 0, .285), (.860, .07, .283), (.846, .135, .288)]], 'plastik', 'badan', True)
patch('tameng_dalam', [[(.842, 0, .905), (.842, .05, .902), (.844, .092, .892), (.850, .116, .878)], [(.815, 0, .820), (.818, .07, .820), (.832, .135, .818), (.852, .163, .815)], [(.795, 0, .720), (.800, .08, .720), (.830, .165, .715), (.866, .200, .690)], [(.785, 0, .610), (.792, .08, .610), (.828, .168, .600), (.870, .202, .588)], [(.788, 0, .500), (.795, .08, .500), (.822, .150, .492), (.866, .188, .500)], [(.800, 0, .400), (.804, .08, .400), (.818, .130, .398), (.855, .164, .410)], [(.835, 0, .322), (.836, .08, .322), (.838, .125, .322), (.846, .150, .335)]], 'plastik_kasar', 'badan', True, 5, 5, .003, .0015, True, 1)
kotak('laci', (.808, .075, .640), (.030, .095, .150), 'plastik', 'badan', (0, -3, 6), .012); putar('kunci', [(0, .0), (.017, .0), (.017, .010), (.012, .014), (0, .014)], (0, 0, 0), 'besi', 'badan', 24, False).matrix_world = Matrix.Translation((.806, -.080, .792)) @ Matrix.Rotation(math.radians(90), 4, 'Z'); tabung('gantungan', [(.800, 0, .60), (.770, 0, .588), (.765, 0, .565), (.782, 0, .556)], .0045, 'besi', 'badan', 8, 5)
# ---------- lantai dan rok samping ----------
patch('lantai', [[(.862, 0, .318), (.862, .07, .317), (.856, .125, .318), (.850, .150, .322)], [(.780, 0, .306), (.780, .08, .304), (.778, .148, .302), (.775, .176, .305)], [(.680, 0, .304), (.680, .08, .302), (.680, .152, .300), (.680, .182, .303)], [(.580, 0, .308), (.580, .08, .306), (.580, .148, .304), (.580, .178, .308)], [(.480, 0, .326), (.480, .08, .324), (.480, .138, .326), (.480, .166, .334)]], 'plastik_kasar', 'badan', True, 5, 5, .004)
for i in range(8): x = .835 - .040 * i; tabung('alur_lantai', [(x, -.120, .3205 - .013 * min(1, i / 2)), (x, 0, .3225 - .013 * min(1, i / 2)), (x, .120, .3205 - .013 * min(1, i / 2))], .0030, 'karet', 'badan', 6, 6)
patch('rok', [[(.866, .154, .345), (.800, .178, .310), (.680, .186, .303), (.560, .182, .312), (.440, .170, .350), (.330, .160, .405)], [(.862, .150, .305), (.795, .172, .270), (.680, .182, .258), (.560, .178, .268), (.440, .166, .302), (.340, .152, .352)], [(.850, .125, .278), (.785, .145, .238), (.680, .155, .224), (.560, .152, .232), (.445, .142, .262), (.350, .130, .310)]], 'plastik', 'badan', False, 4, 5, .003, .0015, True, 1)
patch('garis_rok', [[(.80, .1795, .302), (.68, .1880, .294), (.56, .1842, .303), (.45, .1728, .335)], [(.80, .1790, .294), (.68, .1874, .286), (.56, .1836, .295), (.45, .1722, .327)]], 'garis', 'badan', False, 2, 6, .0015, .0004, True, 1)
# ---------- badan bawah jok ----------
patch('depan_jok', [[(.515, 0, .700), (.508, .05, .700), (.480, .092, .698), (.400, .126, .692), (.300, .140, .690)], [(.492, 0, .640), (.486, .05, .640), (.458, .096, .636), (.390, .132, .628), (.300, .148, .625)], [(.468, 0, .550), (.464, .05, .550), (.442, .098, .546), (.385, .136, .538), (.310, .154, .535)], [(.462, 0, .450), (.459, .05, .450), (.442, .102, .447), (.398, .140, .442), (.340, .158, .440)], [(.482, 0, .370), (.479, .05, .370), (.462, .108, .368), (.420, .146, .366), (.365, .162, .366)], [(.505, 0, .322), (.502, .05, .322), (.486, .112, .322), (.446, .150, .326), (.395, .166, .332)]], 'plastik_kasar', 'badan', True, 5, 5)
patch('sisi', [[(.330, .148, .682), (.200, .158, .690), (.060, .162, .702), (-.090, .156, .722), (-.240, .136, .752), (-.370, .104, .790), (-.470, .066, .828)], [(.356, .158, .600), (.225, .170, .622), (.075, .174, .650), (-.085, .166, .684), (-.240, .144, .724), (-.375, .110, .770), (-.480, .070, .815)], [(.382, .164, .510), (.262, .172, .545), (.110, .174, .592), (-.060, .164, .642), (-.225, .142, .692), (-.370, .108, .745), (-.485, .068, .800)], [(.398, .162, .432), (.300, .164, .474), (.150, .162, .538), (-.025, .150, .604), (-.200, .128, .664), (-.360, .098, .722), (-.485, .060, .785)]], 'cat', 'badan', False, 4, 5, .003, .0014, True, 1)
patch('strip', [[(.300, .1735, .585), (.170, .1775, .618), (.020, .1755, .655), (-.130, .1640, .692), (-.280, .1405, .733)], [(.308, .1745, .566), (.180, .1782, .601), (.030, .1760, .641), (-.125, .1638, .681), (-.278, .1400, .724)]], 'garis', 'badan', False, 2, 6, .0012, .0004, True, 1)
patch('sisi_bawah', [[(.395, .158, .425), (.300, .160, .468), (.150, .158, .532), (-.025, .146, .598), (-.200, .124, .658), (-.340, .098, .708)], [(.372, .148, .380), (.290, .148, .418), (.150, .144, .480), (-.010, .132, .548), (-.180, .112, .612), (-.320, .088, .668)]], 'plastik', 'badan', False, 4, 5, .003, .0014, True, 1)
patch('perut', [[(.46, 0, .33), (.44, .08, .33), (.40, .145, .335)], [(.30, 0, .46), (.30, .08, .46), (.29, .140, .43)], [(.10, 0, .56), (.10, .08, .56), (.10, .135, .52)], [(-.12, 0, .62), (-.12, .07, .62), (-.12, .118, .59)], [(-.33, 0, .69), (-.33, .05, .69), (-.33, .085, .672)]], 'plastik', 'badan', True, 3, 3, .003, .001, True, 1)
# ---------- jok ----------
st = [(.522, .030, .700, .001), (.532, .060, .722, .005), (.505, .094, .752, .010), (.420, .118, .772, .014), (.300, .134, .766, .016), (.150, .146, .762, .017), (.010, .148, .774, .018), (-.090, .143, .800, .019), (-.200, .130, .822, .018), (-.310, .108, .834, .015), (-.390, .078, .834, .010), (-.420, .046, .822, .004)]
patch('jok', [[(x, 0, z), (x, w * .45, z - c * .18), (x, w * .80, z - c * .95), (x, w * .985, z - c * 2.0 - .008), (x + .002, w * 1.0, z - c * 2.4 - .030), (x + .004, w * .955, z - c * 2.4 - .050 + (.012 if x < -.3 else 0))] for x, w, z, c in st], 'jok', 'badan', True, 5, 5, .004, .002); patch('alas_jok', [[(x, 0, z), (x, w * .5, z), (x, w, z)] for x, w, z in ((.505, .070, .705), (.40, .112, .706), (.20, .136, .702), (0, .140, .712), (-.18, .124, .742), (-.33, .094, .772), (-.41, .050, .795))], 'plastik', 'badan', True, 4, 4, .003, .001)
for s in (1, -1): tabung('jahitan', [(x, s * w * .845, z - c * 1.12 + .0012) for x, w, z, c in st[1:-1]], .0014, 'plastik_kasar', 'badan', 6, 6)
# ---------- ekor, lampu belakang, behel, dudukan plat ----------
patch('ekor', [[(-.400, 0, .846), (-.400, .040, .845), (-.395, .078, .836)], [(-.470, 0, .858), (-.468, .036, .856), (-.460, .070, .844)], [(-.535, 0, .856), (-.531, .030, .853), (-.520, .058, .842)], [(-.562, 0, .842), (-.556, .028, .840), (-.542, .052, .832)]], 'cat_gelap', 'badan', True)
patch('lampu_belakang', [[(-.558, 0, .838), (-.552, .035, .836), (-.520, .066, .828), (-.485, .072, .822)], [(-.572, 0, .815), (-.565, .036, .813), (-.530, .069, .808), (-.488, .075, .804)], [(-.562, 0, .790), (-.555, .035, .789), (-.522, .066, .786), (-.486, .072, .784)]], 'merah', 'badan', True, 4, 5, .006)
tabung('behel', [(-.300, .118, .800), (-.400, .114, .842), (-.500, .092, .876), (-.570, .050, .892), (-.590, 0, .896), (-.570, -.050, .892), (-.500, -.092, .876), (-.400, -.114, .842), (-.300, -.118, .800)], .0105, 'cat_gelap', 'badan', 12, 6)
patch('spatbor_belakang', [[(-.470, 0, .772), (-.470, .035, .770), (-.462, .062, .760)], [(-.560, 0, .690), (-.558, .034, .689), (-.548, .058, .682)], [(-.640, 0, .580), (-.637, .033, .580), (-.626, .055, .576)], [(-.690, 0, .490), (-.687, .032, .490), (-.676, .052, .488)]], 'plastik', 'badan', True, 5, 4, .004)
for s in (1, -1): tabung('tangkai_sein', [(-.545, s * .050, .705), (-.555, s * .090, .706)], .008, 'plastik', 'badan', 10, 1); ekstrusi('sein_belakang', [(-.590, .702), (-.560, .722), (-.528, .712), (-.532, .692), (-.565, .688)], s * .088, s * .142, 'kuning', 'badan', .006)
RP = (0, 36, 0); kotak('plat_belakang', (-.688, 0, .555), (.0022, .240, .085), 'plat', 'badan', RP, .001); kotak('mata_kucing', (-.655, 0, .628), (.006, .05, .022), 'merah', 'badan', RP, .002)
R_ = [(.292, a) for a in (62, 85, 110, 132)]; patch('hugger', [[(r * math.cos(math.radians(a)), 0, RB + r * math.sin(math.radians(a))), (r * math.cos(math.radians(a)), .040, RB + r * math.sin(math.radians(a))), ((r - .018) * math.cos(math.radians(a)), .062, RB + (r - .018) * math.sin(math.radians(a))), ((r - .050) * math.cos(math.radians(a)), .066, RB + (r - .050) * math.sin(math.radians(a)))] for r, a in R_], 'plastik', 'ayun', True, 5, 4)
# ---------- mesin dan CVT (ikut ayunan belakang) ----------
def kapsul(a, b, ra, rb, n=10):
    a, b = Vector(a), Vector(b); d = math.atan2(b.y - a.y, b.x - a.x); return [(a.x + ra * math.cos(d + math.pi / 2 + math.pi * i / n), a.y + ra * math.sin(d + math.pi / 2 + math.pi * i / n)) for i in range(n + 1)] + [(b.x + rb * math.cos(d - math.pi / 2 + math.pi * i / n), b.y + rb * math.sin(d - math.pi / 2 + math.pi * i / n)) for i in range(n + 1)]
ekstrusi('cvt_dasar', kapsul((.305, .296), (.005, .262), .096, .092), .052, .118, 'mesin', 'ayun', .004, 2, 2); ekstrusi('cvt_tutup', kapsul((.305, .296), (.005, .262), .090, .086), .118, .152, 'mesin', 'ayun', .014, 4, 2); ekstrusi('cvt_lis', kapsul((.300, .295), (.010, .263), .064, .060), .150, .158, 'plastik', 'ayun', .004, 2, 2)
for x, z in ((.393, .318), (.350, .376), (.260, .384), (.165, .368), (.070, .345), (-.070, .300), (-.072, .225), (.060, .180), (.170, .190), (.265, .201), (.355, .226)): baut((x, .153, z), .0065, 'ayun')
tabung('engkol', [(.300, .158, .290), (.300, .172, .290), (.245, .176, .262), (.170, .178, .246), (.120, .178, .246)], .0075, 'besi', 'ayun', 10, 4); tabung('pijakan_engkol', [(.120, .176, .246), (.120, .222, .246)], .0105, 'karet', 'ayun', 12, 1)
ekstrusi('saringan', [(.300, .400), (.300, .470), (.180, .492), (.030, .478), (-.075, .440), (-.085, .392), (.030, .368), (.180, .382)], .070, .140, 'plastik', 'ayun', .012, 3, 5)
ekstrusi('blok', [(.385, .235), (.395, .315), (.35, .375), (.26, .385), (.18, .35), (.18, .25), (.27, .205)], -.075, .055, 'mesin', 'ayun', .010, 2, 4); putar('kipas', [(0, -.128), (.058, -.128), (.082, -.120), (.090, -.105), (.090, -.070), (0, -.070)], (.300, 0, .292), 'plastik', 'ayun', 48, False)
for i in range(16): a = 2 * math.pi * i / 16; tabung('sirip', [(.300 + .022 * math.cos(a), -.1295, .292 + .022 * math.sin(a)), (.300 + .066 * math.cos(a + .35), -.1280, .292 + .066 * math.sin(a + .35))], .0028, 'cat_gelap', 'ayun', 6, 1)
for i in range(6): kotak('sirip_silinder', (.402 + .0125 * i, -.005, .268 - .003 * i), (.0042, .112, .078), 'mesin', 'ayun', (0, 0, 0), .001, 1)
kotak('kepala_silinder', (.500, -.005, .246), (.050, .104, .076), 'mesin', 'ayun', (0, 0, 0), .012); ekstrusi('lengan_kanan', [(.260, .360), (.120, .320), (-.028, .290), (-.030, .236), (.110, .236), (.260, .250)], -.095, -.072, 'mesin', 'ayun', .005, 2, 5)
# ---------- knalpot ----------
tabung('leher_knalpot', [(.498, -.040, .212), (.480, -.070, .178), (.410, -.112, .172), (.320, -.140, .190), (.240, -.150, .222)], .0135, 'besi', 'ayun', 14, 6); tabung('knalpot', [(.250, -.152, .222), (.215, -.160, .240), (.150, -.166, .262), (.000, -.172, .305), (-.150, -.178, .348), (-.235, -.180, .372), (-.262, -.181, .380)], [.016, .034, .052, .058, .058, .052, .036], 'cat_gelap', 'ayun', 28, 6, True, .82)
patch('pelindung_knalpot', [[(.155, -.2160, .305), (.02, -.2235, .345), (-.13, -.2292, .388), (-.215, -.2250, .408)], [(.160, -.2225, .275), (.02, -.2310, .315), (-.13, -.2360, .358), (-.222, -.2310, .381)], [(.160, -.2170, .245), (.02, -.2240, .283), (-.13, -.2300, .326), (-.218, -.2260, .352)]], 'aluminium', 'ayun', False, 4, 5, .002, .0008, False, 1); tabung('ujung_knalpot', [(-.250, -.181, .377), (-.292, -.183, .389)], .0145, 'krom', 'ayun', 16, 1)
# ---------- peredam kejut ----------
a, b = Vector((-.030, .118, .335)), Vector((-.055, .112, .655)); d = b - a; tabung('peredam', [a, a + d * .55], .0145, 'cat_gelap', 'ayun', 14, 1); tabung('batang_peredam', [a + d * .5, b], .0060, 'krom', 'badan', 10, 1); q = d.normalized(); e1 = q.cross(Vector((0, 1, 0))).normalized(); e2 = q.cross(e1)
tabung('per', [a + d * (.16 + .74 * i / 120) + (e1 * math.cos(2 * math.pi * 9 * i / 120) + e2 * math.sin(2 * math.pi * 9 * i / 120)) * .0235 for i in range(121)], .0043, 'karet', 'peredam', 8, 1); [putar('topi_per', [(0, -.004), (.030, -.004), (.030, .004), (0, .004)], (0, 0, 0), 'besi', 'ayun' if t < .5 else 'badan', 24, False).__setattr__('matrix_world', Matrix.Translation(a + d * t) @ q.to_track_quat('Y', 'Z').to_matrix().to_4x4()) for t in (.15, .91)]
# ---------- setang ----------
tabung('batang_setang', [(.800, .330, .972), (.838, .180, .978), (.868, .080, .965), (.874, 0, .955), (.868, -.080, .965), (.838, -.180, .978), (.800, -.330, .972)], .0110, 'besi', 'setang', 14, 8); tabung('komstir', [PORO + KEMUDI * .56, PORO + KEMUDI * .79], .018, 'besi', 'setang', 16, 1)
patch('batok_depan', [[(.905, 0, 1.052), (.898, .055, 1.046), (.872, .100, 1.030), (.846, .128, 1.012)], [(.944, 0, 1.028), (.934, .062, 1.022), (.900, .118, 1.008), (.862, .152, .996)], [(.965, 0, .992), (.953, .064, .988), (.912, .122, .982), (.868, .158, .980)], [(.958, 0, .955), (.946, .058, .954), (.908, .108, .956), (.868, .140, .962)], [(.930, 0, .926), (.920, .046, .926), (.890, .084, .932), (.862, .106, .942)]], 'cat', 'setang', True)
patch('batok_belakang', [[(.908, 0, 1.052), (.900, .055, 1.046), (.872, .100, 1.030), (.846, .128, 1.012)], [(.872, 0, 1.046), (.868, .055, 1.040), (.850, .104, 1.024), (.834, .134, 1.006)], [(.832, 0, 1.012), (.830, .055, 1.008), (.824, .110, 1.000), (.820, .146, .990)], [(.818, 0, .968), (.818, .055, .966), (.818, .108, .966), (.822, .140, .968)], [(.832, 0, .930), (.832, .046, .930), (.838, .084, .934), (.850, .104, .942)]], 'plastik', 'setang', True, 5, 5, .003, .0012, True, 1)
patch('spidometer', [[(.880, 0, 1.0525), (.874, .040, 1.0495), (.866, .066, 1.0420)], [(.858, 0, 1.0420), (.855, .044, 1.0395), (.849, .073, 1.0325)], [(.834, 0, 1.0185), (.832, .040, 1.0165), (.829, .067, 1.0115)]], 'layar', 'setang', True, 4, 5, .002, .0006, True, 1)
for s in (1, -1):
    tabung('grip', [(.8255, s * .215, .977), (.812, s * .275, .974), (.7985, s * .335, .971)], [.0165, .0160, .0168], 'karet', 'setang', 16, 3); tabung('jalu', [(.7985, s * .335, .971), (.7945, s * .352, .970)], [.0170, .0140], 'aluminium', 'setang', 16, 1); [tabung('ulir', [(.8255 - .027 * t + .0168 * math.cos(w), s * (.215 + .120 * t), .977 - .006 * t + .0168 * math.sin(w)) for w in np.linspace(0, 2 * math.pi, 15)], .0011, 'karet', 'setang', 4, 1) for t in np.linspace(.08, .92, 9)]
    kotak('saklar', (.836, s * .186, .980), (.040, .052, .046), 'plastik', 'setang', (0, 0, -s * 12), .010); kotak('tombol', (.8145, s * .186, .986), (.006, .012, .010), 'kuning' if s > 0 else 'merah', 'setang', (0, 0, -s * 12), .002)
    tabung('tuas', [(.872, s * .175, .972), (.884, s * .205, .966), (.868, s * .265, .960), (.850, s * .322, .958)], [.0075, .0068, .0056, .0066], 'aluminium', 'setang', 10, 6, True, .7)
    tabung('tangkai_spion', [(.850, s * .150, .992), (.848, s * .160, 1.035), (.842, s * .186, 1.088), (.836, s * .218, 1.136)], .0052, 'plastik', 'setang', 10, 6)
    mx = Matrix.Translation((.828, s * .262, 1.158)) @ Matrix.Rotation(math.radians(s * 9), 4, 'Z') @ Matrix.Rotation(math.radians(-8), 4, 'Y'); vs, fs = [], []; NU, NV = 12, 28
    for i in range(NU + 1):
        t = i / NU
        for j in range(NV): w = 2 * math.pi * j / NV; cx, cz = math.cos(w), math.sin(w); e = 2.6; rr = (abs(cx) ** e + abs(cz) ** e) ** (-1 / e); q = math.cos(t * math.pi / 2) ** .55; vs.append(mx @ Vector((.030 * math.sin(t * math.pi / 2), .068 * rr * cx * q * (1 + .10 * s * cz), .040 * rr * cz * q)))
    for i in range(NU):
        for j in range(NV): j2 = (j + 1) % NV; fs.append((i * NV + j, i * NV + j2, (i + 1) * NV + j2, (i + 1) * NV + j))
    fs.append(tuple(range(NV))); luar(jadikan('spion', vs, fs, 'plastik', 'setang')); vk = [mx @ Vector((-.0012, y * .90, z * .90)) for y, z in [((mx.inverted() @ v).y, (mx.inverted() @ v).z) for v in vs[:NV]]]; o = jadikan('kaca_spion', vk, [tuple(range(NV))], 'kaca_spion', 'setang', False); o.data.flip_normals() if o.data.polygons[0].normal.x > 0 else None
# ---------- plat depan, standar, pijakan, rangka ----------
kotak('dudukan_plat', (hx(0, .868)[0] + .004, 0, .868), (.010, .110, .030), 'plastik', 'badan', (0, -41, 0), .003); kotak('plat_depan', (hx(0, .868)[0] + .013, 0, .871), (.0022, .200, .070), 'plat', 'badan', (0, -41, 0), .001)
tabung('standar_samping', [(.480, .120, .262), (.470, .150, .200), (.430, .205, .056), (.425, .212, .038)], [.010, .009, .008, .008], 'besi', 'standar', 10, 3); kotak('tapak_standar', (.424, .216, .035), (.045, .030, .008), 'besi', 'standar', (8, 0, 10), .003); tabung('standar_tengah', [(.330, .110, .215), (.180, .125, .170), (.090, .135, .150)], .011, 'besi', 'ayun', 10, 3); tabung('standar_tengah2', [(.330, -.110, .215), (.180, -.118, .170), (.110, -.124, .152)], .011, 'besi', 'ayun', 10, 3); tabung('palang_standar', [(.200, .122, .175), (.200, -.116, .175)], .009, 'besi', 'ayun', 10, 1)
for s in (1, -1): tabung('pijakan', [(.300, s * .165, .395), (.285, s * .232, .397)], .0125, 'karet', 'badan', 12, 1)
def tulisan(t, p, rot, uk, mat, k):
    c = bpy.data.curves.new('t', 'FONT'); c.body = t; c.size = uk; c.extrude = .0008; c.resolution_u = 2; c.align_x = 'CENTER'; c.align_y = 'CENTER'; c.font = bpy.data.fonts.load(AKAR + '/aset/huruf/Oswald[wght].ttf'); o = bpy.data.objects.new('t', c); S.collection.objects.link(o); o.matrix_world = Matrix.Translation(p) @ rot; c.materials.append(M[mat]); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); n = bpy.data.objects.new('tulisan', me); n.matrix_world = o.matrix_world.copy(); S.collection.objects.link(n); bpy.data.objects.remove(o); return ke(n, k)
def hadap(nr, atas=(0, 0, 1)): z = Vector(nr).normalized(); x = Vector(atas).cross(z).normalized(); y = z.cross(x); return Matrix((x, y, z)).transposed().to_4x4()
tulisan('DR 0062 AX', (hx(0, .868)[0] + .0146, 0, .8722), hadap((math.cos(math.radians(41)), 0, math.sin(math.radians(41)))), .048, 'layar', 'badan'); q = math.radians(36); tulisan('DR 0062 AX', Vector((-.688, 0, .555)) + Vector((-math.cos(q), 0, math.sin(q))) * .0014, hadap((-math.cos(q), 0, math.sin(q))), .054, 'layar', 'badan')
# ---------- rapikan ----------
dg = bpy.context.evaluated_depsgraph_get(); hasil = {}
for k, L in BAG.items():
    baru = []
    for o in L:
        me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); n = bpy.data.objects.new(o.name, me); n.matrix_world = o.matrix_world.copy()
        if o.get('balik'): bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
        S.collection.objects.link(n); baru.append(n)
    for o in L: bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action='DESELECT'); [n.select_set(True) for n in baru]; bpy.context.view_layer.objects.active = baru[0]; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.name = k; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True); hasil[k] = o
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(42)) if hasattr(bpy.ops.object, 'shade_smooth_by_angle') else None
print('MOTOR', {k: sum(len(p.vertices) - 2 for p in o.data.polygons) for k, o in hasil.items()}, 'total', sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in hasil.values()))
bpy.ops.wm.save_as_mainfile(filepath=f'{OUT}/motor.blend')
