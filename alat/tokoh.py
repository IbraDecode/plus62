# siapkan tokoh untuk peramban: baju sendiri, sandal jepit, satu jala, ekspor GLB dengan semua gerakan
import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, numpy as np, math, os, sys
from mathutils import Vector, Matrix, kdtree
from mathutils.bvhtree import BVHTree
A = dict(a.split('=') for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
OUT = (AKAR + '/bangun/orang'); S = bpy.context.scene; rig = next(o for o in S.objects if o.type == 'ARMATURE'); rig.data.pose_position = 'REST'; rig.animation_data.action = None; bpy.context.view_layer.update()
UD = os.environ['BLENDER_USER_RESOURCES'] + '/extensions/.user/user_default/mpfb/data'
def baca(p): im = bpy.data.images.load(p); w, h = im.size; a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(h, w, 4)[::-1].copy()
def tulis(nama, a): h, w = a.shape[:2]; im = bpy.data.images.new(nama, w, h, alpha=False); px = np.ones((h, w, 4), np.float32); px[..., :3] = np.clip(a[..., :3], 0, 1); im.pixels.foreach_set(px[::-1].ravel()); im.file_format = 'PNG'; p = f'{OUT}/{nama}.png'; im.filepath_raw = p; im.save(); bpy.data.images.remove(im); return bpy.data.images.load(p)
SW = A['siapa']; WARNA = dict(pemain=dict(tint=None), rahmat=dict(polo=(.42, .56, .50), wool=(.34, .30, .27), rambut=(.42, .42, .42)), kadek=dict(worksuit01=(.62, .66, .78)), warga1=dict(casualsuit01=(.95, .72, .78)), warga2=dict(casualsuit04=(.70, .80, .66)))[SW]
if SW == 'pemain':
    D = f'{UD}/clothes/male_casualsuit06/male_casualsuit06'; d, ao = baca(D + '_diffuse.png'), baca(D + '_ao.png'); n = d.shape[0]; at = int(n * .418); rng = np.random.default_rng(3)
    wk = np.array([.60, .235, .165]); tenun = 1 + .045 * (rng.random((at, n)) - .5) + .02 * np.sin(np.arange(n) * 2.1)[None, :]
    d[:at, :, :3] = wk[None, None] * (tenun * (.45 + .55 * ao[:at, :, 0]))[..., None]; d[at:, :, :3] *= np.array([.62, .66, .72]) * (.55 + .45 * ao[at:, :, :1]); d[int(n * .955):, int(n * .83):, :3] = .4; gb = tulis('tokoh_baju', d)
ATLAS = Image_ = None; PETAK = []
for m in bpy.data.materials:
    if not m.node_tree: continue
    for t in [x for x in m.node_tree.nodes if x.type == 'TEX_IMAGE' and x.image]:
        if SW == 'pemain' and 'casualsuit06_diffuse' in t.image.name: t.image = gb
# ---------- gabung jala pada pose istirahat ----------
dg = bpy.context.evaluated_depsgraph_get(); bag = []
for o in [o for o in S.objects if o.type == 'MESH']:
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg); nn = bpy.data.objects.new('j_' + o.name, me); nn.matrix_world = o.matrix_world
    for g in o.vertex_groups: nn.vertex_groups.new(name=g.name)
    bag.append((o, nn))
for o, nn in bag: bpy.data.objects.remove(o); S.collection.objects.link(nn)
tubuh = next(nn for o, nn in bag if len(nn.data.polygons) > 4000 and any('body' in (s.material.name if s.material else '') for s in nn.material_slots)); print('TUBUH', len(tubuh.data.polygons), [(nn.name, len(nn.data.polygons), len(nn.data.vertices)) for _, nn in bag])
# ---------- sandal jepit ----------
vb = [tubuh.matrix_world @ v.co for v in tubuh.data.vertices]; bv = BVHTree.FromPolygons(vb, [tuple(p.vertices) for p in tubuh.data.polygons]); lantai = min(v.z for v in vb); kd = kdtree.KDTree(len(vb)); [kd.insert(v, i) for i, v in enumerate(vb)]; kd.balance(); TB = .013
kr = bpy.data.materials.new('sandal'); pr = next(x for x in kr.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); pr.inputs['Base Color'].default_value = (.025, .05, .11, 1); pr.inputs['Roughness'].default_value = .6; tl = bpy.data.materials.new('tali_sandal'); pr = next(x for x in tl.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); pr.inputs['Base Color'].default_value = (.012, .012, .014, 1); pr.inputs['Roughness'].default_value = .5
def salin_bobot(o):
    for g in tubuh.vertex_groups:
        if g.name in rig.data.bones: o.vertex_groups.new(name=g.name)
    for v in o.data.vertices:
        i = kd.find(o.matrix_world @ v.co)[1]
        for g in tubuh.data.vertices[i].groups:
            nm = tubuh.vertex_groups[g.group].name
            if nm in rig.data.bones and nm.split('_')[0] in ('foot', 'ball'): o.vertex_groups[nm].add([v.index], g.weight, 'REPLACE')
for s in (1, -1):
    tapak = [v for v in vb if v.x * s > .01 and v.z < lantai + .028]; y0, y1 = min(v.y for v in tapak), max(v.y for v in tapak); N = 26; kiri, kanan = [], []
    for i in range(N + 1):
        y = y0 + (y1 - y0) * i / N; q = [v.x for v in tapak if abs(v.y - y) < .013] or [0]; t = i / N; k = .007 * math.sin(math.pi * min(1, max(0, t)) ) ** .3; a, b = min(q), max(q); 
        if i in (0, N): m = (a + b) / 2; w = max(.018, (b - a) * .32); a, b = m - w, m + w
        kiri.append((a - k, y + (-.006 if i == 0 else .006 if i == N else 0))); kanan.append((b + k, y + (-.006 if i == 0 else .006 if i == N else 0)))
    for lp in range(2): 
        for L in (kiri, kanan): L[1:-1] = [((L[i - 1][0] + L[i][0] * 2 + L[i + 1][0]) / 4, L[i][1]) for i in range(1, len(L) - 1)]
    lk = kiri + kanan[::-1]; K = len(lk); vs = [(x, y, lantai + z) for z in (-TB, .0015) for x, y in lk]; fs = [tuple(range(K)), tuple(range(2 * K - 1, K - 1, -1))] + [((i + 1) % K, i, K + i, K + (i + 1) % K) for i in range(K)]
    me = bpy.data.meshes.new('sandal'); me.from_pydata(vs, [], fs if s < 0 else fs); me.update(); o = bpy.data.objects.new('sandal', me); S.collection.objects.link(o); me.materials.append(kr); me.uv_layers.new(name='UVMap'); bpy.context.view_layer.objects.active = o; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT'); salin_bobot(o); bag.append((None, o))
    xm = lambda t: (kiri[int(t * N)][0] + kanan[int(t * N)][0]) / 2; pj = y1 - y0; jepit = Vector((xm(.14) - s * .014, y0 + pj * .17, 0))
    for sisi, L in ((0, kiri), (1, kanan)):
        uj = Vector((L[int(.56 * N)][0] * 1.0, y0 + pj * .56, 0)); tt = []
        for i in range(13):
            t = i / 12; p = jepit.lerp(uj, t); h = bv.ray_cast(Vector((p.x, p.y, lantai + .16)), Vector((0, 0, -1)), .2); z = (h[0].z + .004) if h[0] else lantai + .006; z = lantai + .004 if i == 12 else z; tt.append(Vector((p.x, p.y, z)))
        for _ in range(2): tt[1:-1] = [Vector((tt[i].x, tt[i].y, max(tt[i].z, (tt[i - 1].z + tt[i + 1].z) / 2))) for i in range(1, 12)]
        vs, fs = [], []
        for i, p in enumerate(tt):
            dr = (tt[min(12, i + 1)] - tt[max(0, i - 1)]).normalized(); a = dr.cross(Vector((0, 0, 1))).normalized(); b = a.cross(dr)
            for k in range(8): w = 2 * math.pi * k / 8; vs.append(p + a * math.cos(w) * .0062 + b * math.sin(w) * .0032)
        for i in range(12):
            for k in range(8): k2 = (k + 1) % 8; fs.append((i * 8 + k, i * 8 + k2, (i + 1) * 8 + k2, (i + 1) * 8 + k))
        me = bpy.data.meshes.new('tali'); me.from_pydata(vs, [], fs); me.polygons.foreach_set('use_smooth', [True] * len(fs)); me.update(); o = bpy.data.objects.new('tali', me); S.collection.objects.link(o); me.materials.append(tl); me.uv_layers.new(name='UVMap'); salin_bobot(o); bag.append((None, o))
if SW == 'rahmat':  # celana di balik ujung baju dibuang supaya tidak menembus
    pl = next(nn for _, nn in bag if 'polo' in nn.name); cl = next(nn for _, nn in bag if 'wool' in nn.name); zb = min((pl.matrix_world @ v.co).z for v in pl.data.vertices); import bmesh as bm_; b = bm_.new(); b.from_mesh(cl.data); bm_.ops.delete(b, geom=[f for f in b.faces if min((cl.matrix_world @ v.co).z for v in f.verts) > zb + .035], context='FACES'); b.to_mesh(cl.data); b.free()
# ---------- satukan ----------
bpy.ops.object.select_all(action='DESELECT')
for _, nn in bag:
    nn.select_set(True)
    for u in list(nn.data.uv_layers)[1:]: nn.data.uv_layers.remove(u)
    if nn.data.uv_layers: nn.data.uv_layers[0].name = 'UVMap'
    for c in list(nn.data.color_attributes): nn.data.color_attributes.remove(c)
bpy.context.view_layer.objects.active = tubuh; bpy.ops.object.join(); t = tubuh; t.name = 'tokoh'; t.data.polygons.foreach_set('use_smooth', [True] * len(t.data.polygons))
for g in list(t.vertex_groups):
    if g.name not in rig.data.bones: t.vertex_groups.remove(g)
bpy.ops.object.vertex_group_limit_total(limit=4); bpy.ops.object.vertex_group_normalize_all(lock_active=False)
t.parent = rig; t.matrix_parent_inverse = rig.matrix_world.inverted(); md = t.modifiers.new('rangka', 'ARMATURE'); md.object = rig; rig.data.pose_position = 'POSE'
# ---------- satu atlas, satu bahan, segitiga hemat ----------
def warna_bahan(m):
    p = next((x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'), None) if m.node_tree else None
    def cari(sk):
        for l in sk.links:
            n = l.from_node
            if n.type == 'TEX_IMAGE': return n.image
            for i in n.inputs:
                r = cari(i)
                if r: return r
    return (cari(p.inputs['Base Color']) if p else None), (tuple(p.inputs['Base Color'].default_value)[:3] if p else (.5, .5, .5)), p
N = 2048; AT = np.zeros((N, N, 4), np.float32); AT[..., :3] = .2; besar = {'body': (0, 0, 1024), }; tempat = [(1024, 0, 1024), (0, 1024, 1024), (1024, 1024, 512), (1536, 1024, 512), (1024, 1536, 512), (1536, 1536, 256), (1792, 1536, 256), (1536, 1792, 256), (1792, 1792, 256)]
uvl = t.data.uv_layers[0]; UV = np.empty(len(t.data.loops) * 2, np.float32); uvl.data.foreach_get('uv', UV); UV = UV.reshape(-1, 2); UV = np.where((UV < 0) | (UV > 1), UV % 1.0, UV); ur = sorted(range(len(t.data.materials)), key=lambda i: -sum(1 for p in t.data.polygons if p.material_index == i)); im_ = {}
pf = {i: [] for i in range(len(t.data.materials))}
for p in t.data.polygons: pf[p.material_index] += list(p.loop_indices)
besar_n = lambda nm: 'body' in nm or 'skin' in nm
antre = sorted(ur, key=lambda i: (0 if besar_n(t.data.materials[i].name.lower()) else 1 if any(k in t.data.materials[i].name.lower() for k in ('casual', 'polo', 'wool', 'work', 'shirt', 'pants')) else 2 if any(k in t.data.materials[i].name.lower() for k in ('short', 'bob', 'pony', 'hair')) else 3)); slot = [(0, 0, 1024)] + tempat
def ubah(a, n): 
    im = bpy.data.images.new('x', a.shape[1], a.shape[0], alpha=True, float_buffer=True); im.colorspace_settings.name = 'Non-Color'; im.alpha_mode = 'CHANNEL_PACKED'; im.pixels.foreach_set(a[::-1].ravel()); im.scale(n, n); b = np.empty(n * n * 4, np.float32); im.pixels.foreach_get(b); bpy.data.images.remove(im); return b.reshape(n, n, 4)[::-1].copy()
for i in antre:
    m = t.data.materials[i]; nm = m.name.lower(); g, w, p = warna_bahan(m); x, y, n = slot.pop(0); print('BAHAN', nm, g.name if g else w, (x, y, n), len(pf[i]))
    if g:
        iw, ih = g.size; a = np.empty(iw * ih * 4, np.float32); g.pixels.foreach_get(a); a = a.reshape(ih, iw, 4)[::-1].copy()
        if besar_n(nm): a[..., :3] *= np.array([.86, .755, .68]) if SW in ('pemain', 'warga2') else np.array([.84, .74, .66]); a[..., 3] = 1
        elif any(k in nm for k in ('short', 'bob', 'pony', 'hair')): lum = a[..., :3].mean(-1, keepdims=True); a[..., :3] = (np.array([.13, .11, .10]) if SW != 'rahmat' else np.array([.36, .35, .34])) * (.55 + lum / max(lum.mean(), .05) * .45)
        elif 'brow' in nm or 'lash' in nm: a[..., :3] = [.07, .06, .055]
        elif not any(k in nm for k in ('eye', 'high-poly')): a[..., 3] = np.where(a[..., 3] < .02, a[..., 3], 1)
        if 'casualsuit0' in nm and SW != 'pemain':  # buang logo bawaan
            r_, g_, b_ = a[..., 0], a[..., 1], a[..., 2]; mk = (r_ > b_ + .06) & (r_ > .22)
            for _ in range(3): mk = mk | np.roll(mk, 1, 0) | np.roll(mk, -1, 0) | np.roll(mk, 1, 1) | np.roll(mk, -1, 1)
            atas_ = np.zeros_like(mk); atas_[:int(ih * .5)] = True; mk &= atas_; bs = a[:int(ih * .5)][~mk[:int(ih * .5)] & (a[:int(ih * .5), :, 2] > .15)]; a[mk, :3] = np.median(bs[:, :3], 0) if len(bs) else .3
        for k, c in WARNA.items():
            if k in nm and c and k != 'rambut': a[..., :3] *= np.array(c)
        AT[y:y + n, x:x + n] = ubah(a, n)
    else: AT[y:y + n, x:x + n, :3] = np.where(np.array(w) <= .0031308, np.array(w) * 12.92, 1.055 * np.maximum(np.array(w), 1e-6) ** (1 / 2.4) - .055); AT[y:y + n, x:x + n, 3] = 1
    L = np.array(pf[i], int); q = UV[L]; e = 1.5 / n; q = np.clip(q, e, 1 - e); UV[L, 0] = (x + q[:, 0] * n) / N; UV[L, 1] = 1 - (y + (1 - q[:, 1]) * n) / N
uvl.data.foreach_set('uv', UV.ravel().astype(np.float32)); im = bpy.data.images.new('atlas', N, N, alpha=True); im.alpha_mode = 'CHANNEL_PACKED'; im.pixels.foreach_set(np.clip(AT, 0, 1)[::-1].ravel()); im.filepath_raw = f'{AKAR}/game/tekstur/orang_{SW}.png'; im.file_format = 'PNG'; im.save()
bh = bpy.data.materials.new('orang_' + SW); t.data.materials.clear(); t.data.materials.append(bh); t.data.polygons.foreach_set('material_index', [0] * len(t.data.polygons)); bpy.ops.object.select_all(action='DESELECT'); t.select_set(True); bpy.context.view_layer.objects.active = t
n0 = sum(len(p.vertices) - 2 for p in t.data.polygons); md = t.modifiers.new('r', 'DECIMATE'); md.ratio = float(A.get('tri', 11000)) / n0; md.use_collapse_triangulate = True; bpy.ops.object.modifier_move_to_index(modifier='r', index=0); bpy.ops.object.modifier_apply(modifier='r')
print('TOKOH segitiga', sum(len(p.vertices) - 2 for p in t.data.polygons), 'titik', len(t.data.vertices), 'bahan', [m.name for m in t.data.materials])
bpy.ops.wm.save_as_mainfile(filepath=f'{OUT}/{SW}_3.blend')
bpy.ops.object.select_all(action='DESELECT'); t.select_set(True); rig.select_set(True); bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(filepath=f'{AKAR}/game/model/orang_{SW}.glb', use_selection=True, export_format='GLB', export_yup=True, export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=True, export_frame_step=1, export_optimize_animation_size=True, export_skins=True, export_morph=False, export_def_bones=False, export_extras=False, export_image_format='NONE'); print('GLB', round(os.path.getsize(f'{AKAR}/game/model/orang_{SW}.glb') / 1e6, 1), 'MB')
