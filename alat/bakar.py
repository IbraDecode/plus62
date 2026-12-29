# Panggang cahaya lalu ekspor: atlas bangunan, peta tanah, cahaya titik, kubus sekitar, bayangan untuk benda bergerak, peta tinggi.
import os, sys; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from mathutils.bvhtree import BVHTree
from mathutils import noise as nz_
U = int(ARG.get('atlas', 4096)); SP = int(ARG.get('bspp', 64)); rng = np.random.default_rng(62); TG = (U, round(U * (GY1 - GY0) / (GX1 - GX0) / 4) * 4)
cy.use_adaptive_sampling = False; cy.use_denoising = False
def pilih(o): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
def srgb(x): x = np.clip(x, 0, 1); return np.where(x <= .0031308, x * 12.92, 1.055 * x ** (1 / 2.4) - .055)
def bersih(a):
    p = f'{OUT}/oidn_'; np.ascontiguousarray(a, np.float32).tofile(p + 'a'); subprocess.run(['/usr/bin/python3', '-I', R_ + '/alat/oidn_lm.py', p + 'a', str(a.shape[1]), str(a.shape[0]), p + 'b'], check=True, env=dict(PATH=os.environ['PATH'], OIDN_LIB=os.environ['OIDN_LIB'], LD_LIBRARY_PATH=os.environ['OIDN_LIB'])); o = np.fromfile(p + 'b', np.float32).reshape(a.shape); os.remove(p + 'a'); os.remove(p + 'b'); return o
def lebar(a, isi, n):
    a = a * isi[..., None]; m = isi.astype(np.float32)
    for _ in range(n):
        s = np.zeros_like(a); k = np.zeros_like(m)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): s += np.roll(a, (dy, dx), (0, 1)); k += np.roll(m, (dy, dx), (0, 1))
        b = (m == 0) & (k > 0); a[b] = s[b] / k[b][:, None]; m[b] = 1
    a[m == 0] = a[isi].mean(0); return a
# UV cahaya
t = time.time(); pilih(st); u2 = st.data.uv_layers.new(name='cahaya'); st.data.uv_layers.active = u2; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0., area_weight=0., correct_aspect=True, scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True, rotate_method='AXIS_ALIGNED', scale=True, margin_method='FRACTION', margin=.0004, shape_method='AABB'); bpy.ops.object.mode_set(mode='OBJECT')
u2 = tn.data.uv_layers.new(name='cahaya'); co = np.empty(len(tn.data.vertices) * 3, np.float32); tn.data.vertices.foreach_get('co', co); co = co.reshape(-1, 3); li = np.empty(len(tn.data.loops), np.int32); tn.data.loops.foreach_get('vertex_index', li); u2.data.foreach_set('uv', np.stack([(co[li, 0] - GX0) / (GX1 - GX0), (co[li, 1] - GY0) / (GY1 - GY0)], -1).ravel()); _a = np.empty(len(st.data.loops) * 2, np.float32); st.data.uv_layers['cahaya'].data.foreach_get('uv', _a); _a = _a.reshape(-1, 2); _l = [_a[list(p.loop_indices)] for p in st.data.polygons]; print('UV terisi', round(float(sum(abs(np.sum(q[:, 0] * np.roll(q[:, 1], -1) - np.roll(q[:, 0], -1) * q[:, 1])) / 2 for q in _l)), 3), 'rentang', _a.min(0), _a.max(0), round(time.time() - t, 1), flush=True)
def panggang(o, wh, jenis, filt=None):
    im = bpy.data.images.new('p', *wh, alpha=False, float_buffer=True); im.colorspace_settings.name = 'Non-Color'
    for s in o.material_slots:
        nt = s.material.node_tree; n = nt.nodes.get('PANGGANG') or nt.nodes.new('ShaderNodeTexImage'); n.name = 'PANGGANG'; n.image = im; nt.nodes.active = n; [setattr(x, 'select', x == n) for x in nt.nodes]
    pilih(o); o.data.uv_layers.active = o.data.uv_layers['cahaya']; bpy.ops.object.bake(type=jenis, margin=0, use_clear=True, uv_layer='cahaya', target='IMAGE_TEXTURES', **(dict(pass_filter=filt) if filt else {})); a = np.empty(wh[0] * wh[1] * 4, np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im); return a.reshape(wh[1], wh[0], 4)[..., :3].copy()
def emisi(noda):
    for B in BH.values():
        nt = B['m'].node_tree; I = B['p'].inputs; [nt.links.remove(l) for l in list(I['Emission Color'].links)]
        if noda and not isinstance(B['noda'], tuple): nt.links.new(B['noda'], I['Emission Color'])
        else: I['Emission Color'].default_value = (1, 1, 1, 1)
        I['Emission Strength'].default_value = 1
def mati():
    for B in BH.values(): [B['m'].node_tree.links.remove(l) for l in list(B['p'].inputs['Emission Color'].links)]; B['p'].inputs['Emission Strength'].default_value = 0
def tulis(nama, a, abu=False):
    h, w = a.shape[:2]; im = bpy.data.images.new(nama, w, h, alpha=False); im.colorspace_settings.name = 'Non-Color'; px = np.ones((h, w, 4), np.float32); px[..., :3] = a if a.ndim == 3 else a[..., None]; im.pixels.foreach_set(px.ravel()); im.file_format = 'PNG'; im.filepath_raw = f'{OUT if nama.startswith("cahaya") else TEK}/{nama}{AKH if nama.startswith("cahaya") else ""}.png'; im.save(); bpy.data.images.remove(im)
AKH = '_malam' if MALAM else ''
def nyala(A, wh):  # jendela berlampu dan tabung lampu: diisi langsung di petanya
    r = random.Random(23); m = st.data; uv = np.empty(len(m.loops) * 2, np.float32); m.uv_layers['cahaya'].data.foreach_get('uv', uv); uv = uv.reshape(-1, 2) * wh; W = {}
    for i in KACA:
        if r.random() < .55: W[i] = np.array(r.choice(((1.7, 1.12, .55), (1.5, 1.05, .62), (1.25, 1.2, 1.05)))) * r.uniform(.45, 1.)
    for i, c in enumerate(ST.c):
        if max(c) >= 2.5: W[i] = np.array((2.2, 2., 1.7))
    for i, w in W.items():
        p = m.polygons[i]; t = uv[list(p.loop_indices)]; a, b = np.floor(t.min(0) - 1).astype(int), np.ceil(t.max(0) + 1).astype(int); X, Y = np.meshgrid(np.arange(a[0], b[0]) + .5, np.arange(a[1], b[1]) + .5); d = np.full(X.shape, 1e9); lu = 0.
        n = len(t)
        for k in range(n): q0, q1 = t[k], t[(k + 1) % n]; lu += q0[0] * q1[1] - q1[0] * q0[1]
        for k in range(n): q0, q1 = t[k], t[(k + 1) % n]; e = q1 - q0; d = np.minimum(d, (e[0] * (Y - q0[1]) - e[1] * (X - q0[0])) / max(np.hypot(*e), 1e-6) * (1 if lu > 0 else -1))
        ok = d > -.8; yy, xx = Y.astype(int)[ok] % wh[1], X.astype(int)[ok] % wh[0]; A[yy, xx] = np.maximum(A[yy, xx], w * np.clip(.55 + d[ok] * .12, .55, 1.)[:, None])
    print('NYALA', len(W), 'muka', flush=True); return A
SK = 2.2; HAS = {}; ULANG = not ARG.get('pakai')  # pakai=1: peta besar yang sudah ada dipakai lagi
if ULANG:
    for o, nama, wh in ((st, 'cahaya', (U, U)), (tn, 'cahaya_tanah', TG)):
        t = time.time(); cy.samples = 1; emisi(False); isi = panggang(o, wh, 'EMIT').min(-1) > .5; cy.samples = 4; emisi(True); nd = panggang(o, wh, 'EMIT'); mati(); cy.samples = SP; L = panggang(o, wh, 'DIFFUSE', {'DIRECT', 'INDIRECT'}); t1 = time.time() - t; A = bersih(lebar(L.copy(), isi, 5)); A = nyala(A, wh) if MALAM and nama == 'cahaya' else A; print('BAKAR', nama, wh, 'detik', round(t1, 1), 'terisi', round(float(isi.mean()), 3), 'p99', round(float(np.percentile(A[isi].max(-1), 99.5)), 3), 'derau', round(float(np.abs(A - L)[isi].mean() / A[isi].mean()), 3), flush=True); HAS[nama] = (A, isi)
        F = lebar(A * nd, isi, 5); e = np.sqrt(np.clip(F / SK, 0, 1)); tulis(nama, np.clip(e + (rng.random(e.shape) - .5) / 255, 0, 1).astype(np.float32))
    np.savez_compressed(f'{OUT}/tanah{AKH}.npz', L=HAS['cahaya_tanah'][0].astype(np.float16))
    # basah: genangan di jalan yang terbuka ke langit
    h, w = TG[1] // 2, TG[0] // 2; xx = GX0 + (np.arange(w) + .5) / w * (GX1 - GX0); yy = GY0 + (np.arange(h) + .5) / h * (GY1 - GY0)
    def fbm(sx, sy, sd):
        o = np.zeros((h, w), np.float32); amp = 1.
        for k in range(5):
            nx, ny = max(4, int((GX1 - GX0) / sx * 2 ** k)), max(4, int((GY1 - GY0) / sy * 2 ** k)); g = rng.random((ny + 1, nx + 1)).astype(np.float32); u = np.linspace(0, nx, w, endpoint=False); v = np.linspace(0, ny, h, endpoint=False); iu, iv = u.astype(int), v.astype(int); fu, fv = u - iu, (v - iv)[:, None]; fu, fv = fu * fu * (3 - 2 * fu), fv * fv * (3 - 2 * fv); a = g[iv][:, iu] * (1 - fu) + g[iv][:, iu + 1] * fu; b = g[iv + 1][:, iu] * (1 - fu) + g[iv + 1][:, iu + 1] * fu; o += amp * (a * (1 - fv) + b * fv); amp *= .5
        return o / 1.94
    nm = fbm(6, 4, 1); X, Y = np.meshgrid(xx, yy); tepi = np.zeros_like(nm)
    for a, b, sb in ((74, 80, 'y'), (3, 6.5, 'y'), (12, 15.5, 'x'), (99.9, 102.1, 'x'), (38, 40, 'y')): c = Y if sb == 'y' else X; d = np.minimum(c - a, b - c); tepi = np.maximum(tepi, np.where(d > 0, np.exp(-d / .55), 0))
    A = HAS['cahaya_tanah'][0]; lk = A.reshape(TG[1] // 8, 8, TG[0] // 8, 8, 3).mean((1, 3, 4)); buka = np.clip((np.kron(lk, np.ones((4, 4))) - .10) / .10, 0, 1)
    def ls(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
    bs = np.clip(ls(nm + .10 * tepi, .525, .60) * .999 + .30 * ls(nm, .40, .60), 0, 1) * buka; MALAM or tulis('basah', bs.astype(np.float32)); print('BASAH genangan', round(float((bs > .9).mean()), 3))
else: mati()
# tanaman dan benda halus: cahaya per titik, normal daun dibelokkan ke atas dan matahari
me = ti.data; me.update(); nv = len(me.vertices); mi = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get('material_index', mi); dn = [i for i, m in enumerate(me.materials) if m.name == 'daun']; N_ = np.zeros((nv, 3)); fn = np.empty(len(me.polygons) * 3, np.float32); me.polygons.foreach_get('normal', fn); fn = fn.reshape(-1, 3); ms = np.array(MS)
for p in me.polygons:
    n = fn[p.index].copy()
    if mi[p.index] in dn: n = n if n @ ms > 0 else -n; n = n * .55 + ms * .30 + np.array([0, 0, .45])
    for v in p.vertices: N_[v] += n
N_ /= np.maximum(np.linalg.norm(N_, axis=1, keepdims=True), 1e-6); me.normals_split_custom_set_from_vertices([tuple(v) for v in N_])
def titik(o): pilih(o); c = o.data.color_attributes.new('b', 'FLOAT_COLOR', 'POINT'); o.data.color_attributes.active_color = c; o.data.color_attributes.render_color_index = list(o.data.color_attributes).index(c); bpy.ops.object.bake(type='DIFFUSE', pass_filter={'DIRECT', 'INDIRECT'}, target='VERTEX_COLORS'); a = np.empty(len(o.data.vertices) * 4, np.float32); o.data.color_attributes['b'].data.foreach_get('color', a); o.data.color_attributes.remove(o.data.color_attributes['b']); return a.reshape(-1, 4)[:, :3].copy()
def titik_depan():  # segitiga mungil tak terlihat di depan tiap titik; kartu daun yang tembus pandang tidak bisa diukur langsung
    co = np.empty(nv * 3, np.float32); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); ld = np.zeros(nv, bool)
    for q in me.polygons:
        if mi[q.index] in dn: ld[list(q.vertices)] = True
    g = N_ / np.maximum(np.linalg.norm(N_, axis=1, keepdims=True), 1e-6); g[np.linalg.norm(g, axis=1) < .5] = (0, 0, 1); a = np.cross(g, np.where(np.abs(g[:, 2:]) < .9, [[0, 0, 1.]], [[1., 0, 0]])); a /= np.linalg.norm(a, axis=1, keepdims=True); b = np.cross(g, a)
    c = co + g * np.where(ld, .10, .012)[:, None]; e = .0015; vs = np.stack([c + a * e, c - a * e * .5 + b * e * .87, c - a * e * .5 - b * e * .87], 1).reshape(-1, 3)
    m = bpy.data.meshes.new('ukur'); m.from_pydata(vs.tolist(), [], np.arange(nv * 3).reshape(-1, 3).tolist()); o = bpy.data.objects.new('ukur', m); S.collection.objects.link(o); m.materials.append(bpy.data.materials.new('ukur')); [setattr(o, 'visible_' + k, False) for k in ('diffuse', 'glossy', 'transmission', 'volume_scatter', 'shadow')]
    h = titik(o).reshape(-1, 3, 3).mean(1); bpy.data.objects.remove(o); return h
cy.samples = 64; t = time.time(); V = titik_depan(); print('TITIK', nv, round(time.time() - t, 1), 'rata', V.mean(0).round(3), flush=True)
sys.path.insert(0, AKAR + '/alat'); from angkat import angkat; V = angkat(V)
# kubus cahaya sekitar tanpa matahari langsung
PX, PY, PZ = np.arange(4, 112.1, 2.), np.arange(0, 84.1, 2.), 1.0; vs, fs = [], []; d = .01
for y in PY:
    for x in PX: b = len(vs); vs += [(x + d, y, PZ), (x - d, y, PZ), (x, y + d, PZ), (x, y - d, PZ), (x, y, PZ + d), (x, y, PZ - d)]; fs += [(b + p, b + q_, b + r) for p, q_, r in ((0, 2, 4), (2, 1, 4), (1, 3, 4), (3, 0, 4), (2, 0, 5), (1, 2, 5), (3, 1, 5), (0, 3, 5))]
pm = bpy.data.meshes.new('duga'); pm.from_pydata(vs, [], fs); pm.polygons.foreach_set('use_smooth', [True] * len(fs)); pb = bpy.data.objects.new('duga', pm); S.collection.objects.link(pb); pm.materials.append(bpy.data.materials.new('duga')); [setattr(pb, 'visible_' + k, False) for k in ('diffuse', 'glossy', 'transmission', 'volume_scatter', 'shadow')]
def tanpa(f): f_ = [x for x in (so,)]; return f
cy.samples = 128; P1 = titik(pb); se = sd.energy; 
# matahari langsung dikurangi lewat bayangan geometris di bawah
fc = [f for E in (ST, TN) for f in E.f]; vt, ft, bg_ = [], [], 0
for E, filt in ((ST, False), (TN, False), (TI, True)):
    vt += E.v; r = random.Random(3); ft += [tuple(bg_ + i for i in f) for f, m in zip(E.f, E.m) if not (filt and m == 'daun' and r.random() < .5)]; bg_ += len(E.v)
bv = BVHTree.FromPolygons(vt, ft); rc = bv.ray_cast
def terang(p): return rc(Vector(p) + MS * .02, MS)[0] is None
E0 = np.array(MSW) * MSE / math.pi; AR = np.array([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], float); P = P1.reshape(-1, 6, 3).copy(); dalam = np.zeros(len(P), bool)
for i in range(len(P)):
    p = Vector((PX[i % len(PX)], PY[i // len(PX)], PZ)); 
    if terang(p): P[i] -= np.maximum(AR @ ms, 0)[:, None] * E0
P = np.maximum(P, .0008 if MALAM else .004); g = P.reshape(len(PY), len(PX), 6, 3); lum = g.mean((2, 3)); ok = lum > (.0045 if MALAM else .035)
for _ in range(12):
    s = np.zeros_like(g); k = np.zeros(lum.shape)
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): s += np.roll(g * ok[..., None, None], (dy, dx), (0, 1)); k += np.roll(ok, (dy, dx), (0, 1))
    b = ~ok & (k > 0); g[b] = s[b] / k[b][:, None, None]; ok |= b
duga = np.concatenate([np.concatenate([g[:, :, a], np.ones((*g.shape[:2], 1))], -1) for a in range(6)], 0).astype(np.float16); duga.tofile(f'{OUT}/duga{AKH}.bin'); print('DUGA', g.shape, 'rata', g.mean((0, 1)).round(3).tolist(), flush=True)
# peta sinar matahari untuk benda bergerak (3 ketinggian)
t = time.time(); BX0, BX1, BY0, BY1, RS = 4., 112., 0., 84., .125; nx, ny = int((BX1 - BX0) / RS), int((BY1 - BY0) / RS); sn = np.zeros((ny, nx, 3), np.float32)
for k, z in enumerate((.12, .95, 1.75)):
    for j in range(ny):
        for i in range(nx): sn[j, i, k] = rc((BX0 + (i + .5) * RS, BY0 + (j + .5) * RS, z), MS)[0] is None
for ax in (0, 1): sn = (np.roll(sn, 1, ax) + 2 * sn + np.roll(sn, -1, ax)) / 4
MALAM or tulis('sinar', sn); print('SINAR', nx, ny, round(time.time() - t, 1), flush=True)
hx, hy = 800, 464; tg = np.zeros((hy, hx), np.float16)
for j in range(hy):
    for i in range(hx): h_ = rc((GX0 + (i + .5) / hx * (GX1 - GX0), GY0 + (j + .5) / hy * (GY1 - GY0), 30), Vector((0, 0, -1)))[0]; tg[j, i] = max(0, h_.z) if h_ else 0
tg.tofile(f'{OUT}/tinggi.bin')
# ---------- ekspor potongan ----------
# Bahan bersegitiga sedikit disatukan untuk seluruh blok: lebih murah daripada belasan perintah gambar.
SATU = {('st', m) for m in ('asbes', 'daun', 'keramik', 'papan', 'papan_kayu', 'rolling', 'seng', 'genteng', 'bata')} | {('tn', m) for m in ('aspal', 'beton', 'paving', 'rumput', 'trotoar')}
def jala(E, nama, uv2, warna, normal=False, sel=40.):
    pt = {}; V_ = np.array(E.v)
    for i, f in enumerate(E.f): c = V_[list(f)].mean(0); pt.setdefault((E.m[i], 0, 0) if (nama, E.m[i]) in SATU else (E.m[i], int(c[0] // sel), int(c[1] // sel)), []).append(i)
    aw = np.cumsum([0] + [len(f) for f in E.f]); jd = []
    for (m, cx, cy_), L in pt.items():
        vs, fs, uv, u_, wr = [], [], [], [], []
        for i in L: b = len(vs); vs += [E.v[k] for k in E.f[i]]; fs.append(tuple(range(b, b + len(E.f[i])))); uv += E.uv[i]; u_ += [uv2[aw[i] + k] for k in range(len(E.f[i]))] if uv2 is not None else []; wr += [warna(i, k) for k in E.f[i]]
        me = bpy.data.meshes.new('m'); me.from_pydata(vs, [], fs); a = me.uv_layers.new(name='UVMap'); a.data.foreach_set('uv', np.array(uv, np.float32).ravel())
        if uv2 is not None: b = me.uv_layers.new(name='UV2'); b.data.foreach_set('uv', np.array(u_, np.float32).ravel())
        c = me.color_attributes.new('Warna', 'FLOAT_COLOR', 'CORNER'); c.data.foreach_set('color', np.array(wr, np.float32).ravel()); me.color_attributes.active_color = c; me.color_attributes.render_color_index = 0
        if m not in BM: BM[m] = bpy.data.materials.new('b_' + m)
        me.materials.append(BM[m]); o = bpy.data.objects.new(f'{nama}_{m}_{cx}_{cy_}', me); S.collection.objects.link(o); jd.append(o)
    return jd
BM = {}; enc = lambda c, s=1.: tuple(math.sqrt(min(1, max(0, v / s))) for v in c) + (1.,)
def uv2(o): a = np.empty(len(o.data.loops) * 2, np.float32); o.data.uv_layers['cahaya'].data.foreach_get('uv', a); return a.reshape(-1, 2).tolist()
J = jala(ST, 'st', uv2(st), lambda i, k: enc(ST.c[i], SKC)) + jala(TN, 'tn', uv2(tn), lambda i, k: enc(TN.c[i], SKC), sel=60.) + jala(TI, 'ti', None, lambda i, k: enc([TI.c[i][a] * V[k][a] for a in range(3)], 4.))
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in J]
bpy.ops.export_scene.gltf(filepath=R_ + f'/game/model/blok{AKH}.glb', use_selection=True, export_format='GLB', export_yup=True, export_animations=False, export_normals=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_extras=False, export_image_format='NONE')
json.dump(dict(kol=KOL, lantai=LANTAI, benda=BENDA, jalur=JALUR, matahari=list(MS), sinar=[BX0, BY0, BX1, BY1], tanah=[GX0, GY0, GX1, GY1], duga=[float(PX[0]), float(PY[0]), 2., len(PX), len(PY)], tinggi=[hx, hy], skala=SK, e_matahari=E0.tolist(), lampion=[[round(v, 3) for v in (*p[:4], *p[4])] for p in LAMPION]), open(R_ + f'/game/model/blok{AKH}.json', 'w'))
print('SELESAI potongan', len(J), 'GLB', round(os.path.getsize(R_ + f'/game/model/blok{AKH}.glb') / 1e6, 2), 'detik', round(time.time() - T0), flush=True)
