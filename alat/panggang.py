# Ubah kumpulan menjadi jala, beri bahan, lalu foto atau panggang cahaya.
import subprocess
SKC = 3.2
NODA = dict(plester=(.55, (.42, .36, .27), .75, 2.3, 4.0, (.42, .42, .36), .5), lumut=(.35, (.35, .30, .22), .7, 1.0, 2.2, (.20, .21, .16), .6), bata=(.5, (.42, .36, .26), .6, 1.1, 2.2, (.2, .21, .15), .65), beton=(.12, (.5, .45, .36), .4, 3., 5., (.4, .4, .36), .3), rolling=(.5, (.45, .34, .24), .6, 2., 3.4, (.7, .6, .5), .3))
def bahan(n):
    m = bpy.data.materials.new(n); nt = m.node_tree; N, L = nt.nodes.new, nt.links.new; p = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'); at = N('ShaderNodeAttribute'); at.attribute_name = 'warna'; I = p.inputs
    def mix(a, b, f=1., jenis='MULTIPLY'):
        x = N('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = jenis
        for s, k in ((f, 0), (a, 6), (b, 7)):
            if isinstance(s, (int, float)): x.inputs[k].default_value = s
            elif isinstance(s, tuple): x.inputs[k].default_value = (*s, 1)
            else: L(s, x.inputs[k])
        return x.outputs[2]
    def h(op, a, b=0.):
        x = N('ShaderNodeMath'); x.operation = op
        for s, k in ((a, 0), (b, 1)):
            if isinstance(s, (int, float)): x.inputs[k].default_value = s
            else: L(s, x.inputs[k])
        return x.outputs[0]
    def lembut(v, a, b):
        x = N('ShaderNodeMapRange'); x.interpolation_type = 'SMOOTHSTEP'; L(v, x.inputs[0]); x.inputs[1].default_value = min(a, b); x.inputs[2].default_value = max(a, b)
        if a > b: x.inputs[3].default_value = 1; x.inputs[4].default_value = 0
        return x.outputs[0]
    c = at.outputs['Color']
    if n != 'polos':
        t = N('ShaderNodeTexImage'); t.image = bpy.data.images.load(f'{TEK}/{n}.png', check_existing=True); uv = N('ShaderNodeUVMap'); uv.uv_map = 'UVMap'; L(uv.outputs[0], t.inputs[0]); c = mix(t.outputs[0], c)
    pos = N('ShaderNodeNewGeometry').outputs['Position']
    def derau(sk, det=4.): mp = N('ShaderNodeMapping'); mp.inputs['Scale'].default_value = sk; L(pos, mp.inputs[0]); x = N('ShaderNodeTexNoise'); x.inputs['Scale'].default_value = 1; x.inputs['Detail'].default_value = det; L(mp.outputs[0], x.inputs['Vector']); return x.outputs[0]
    nd = mix((.80, .79, .77), (1.08, 1.07, 1.05), lembut(derau((.7, .7, .7), 5.), .33, .68), 'MIX') if n not in ('polos', 'daun', 'papan') else (1., 1., 1.)
    if n in NODA:
        b, wb, kb, a0, a1, wa, ka = NODA[n]; z = N('ShaderNodeSeparateXYZ'); L(pos, z.inputs[0]); z = z.outputs[2]
        v = h('ADD', z, h('MULTIPLY', h('SUBTRACT', derau((2.6, 2.6, 2.)), .5), .9)); nd = mix(nd, mix((1., 1., 1.), wb, h('MULTIPLY', lembut(v, b, .0), kb), 'MIX'))
        v = h('ADD', z, h('MULTIPLY', h('SUBTRACT', derau((5.5, 5.5, .45), 6.), .5), 2.6)); nd = mix(nd, mix((1., 1., 1.), wa, h('MULTIPLY', lembut(v, a0, a1), ka), 'MIX'))
    tot = mix(c, nd) if not isinstance(nd, tuple) else c; L(tot, I['Base Color']); I['Roughness'].default_value = .85
    if n == 'daun': L(t.outputs[1], I['Alpha']); I['Subsurface Weight'].default_value = 0
    return dict(m=m, p=p, noda=nd)
BH = {}
def jadikan(E, nama):
    me = bpy.data.meshes.new(nama); me.from_pydata(E.v, [], E.f); mats = sorted(set(E.m)); idx = {}
    for i, n in enumerate(mats):
        if n not in BH: BH[n] = bahan(n)
        me.materials.append(BH[n]['m']); idx[n] = i
    me.polygons.foreach_set('material_index', [idx[m] for m in E.m]); me.polygons.foreach_set('use_smooth', E.h); uv = me.uv_layers.new(name='UVMap'); uv.data.foreach_set('uv', np.array([c for u in E.uv for p in u for c in p], np.float32))
    a = me.color_attributes.new('warna', 'FLOAT_COLOR', 'CORNER'); a.data.foreach_set('color', np.array([(*c, 1) for c, f in zip(E.c, E.f) for _ in f], np.float32).ravel()); me.update(); o = bpy.data.objects.new(nama, me); S.collection.objects.link(o); return o
st, ti, tn = jadikan(ST, 'statis'), jadikan(TI, 'titik'), jadikan(TN, 'tanah'); tri = lambda E: sum(len(f) - 2 for f in E.f)
print('RAKIT', dict(statis=tri(ST), titik=tri(TI), tanah=tri(TN), kol=len(KOL), lantai=len(LANTAI), benda=len(BENDA), detik=round(time.time() - T0, 1)), flush=True)
# ---------- langit: matahari 250 derajat kompas, tinggi 30 ----------
EL, AZ = math.radians(float(ARG.get('el', 31))), math.radians(90 - float(ARG.get('kompas', 238)))
MS = Vector((math.cos(EL) * math.cos(AZ), math.cos(EL) * math.sin(AZ), math.sin(EL)))
def langit_malam():  # biru tua, awan tipis, bintang, dan pendar kota di cakrawala
    im = bpy.data.images.load(f'{ASET}/langit/table_mountain_2_puresky_2k.hdr'); w, h = im.size; px = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(h, w, 4); lum = np.minimum(px[..., :3].mean(-1), 2.); ks = np.convolve; r = np.random.default_rng(7)
    el = (np.arange(h) + .5) / h * math.pi - math.pi / 2; e = np.clip(el, 0, None)[:, None, None]; awan = np.clip((lum / np.maximum(lum.mean(1, keepdims=True), 1e-4) - .75) * .9, 0, 1)[..., None]
    c = np.array([.0065, .0105, .022]) * (1 + .5 * np.exp(-e * 3)) + np.array([.050, .034, .020]) * np.exp(-e * 7) + awan * (np.array([.012, .014, .020]) + np.array([.030, .021, .013]) * np.exp(-e * 4))
    y = np.arcsin(r.random(800)) / math.pi * h + h / 2; x = r.random(800) * w; k = r.random(800) ** 6 * .6 + .03
    for a, b, t in zip(y.astype(int), x.astype(int), k):
        if a > h * .53: c[min(a, h - 1), b] += t * (1 - awan[min(a, h - 1), b]) * np.array([.9, .95, 1.])
    px[..., :3] = c; px[..., 3] = 1; im.pixels.foreach_set(px.ravel().astype(np.float32)); im.update(); im.filepath_raw = f'{OUT}/langit_malam.hdr'; im.file_format = 'HDR'; im.save(); return bpy.data.images.load(f'{OUT}/langit_malam.hdr')
def langit():
    im = bpy.data.images.load(f'{ASET}/langit/table_mountain_2_puresky_2k.hdr'); w, h = im.size; px = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(h, w, 4); lum = px[..., :3].mean(-1); b, k = np.unravel_index(lum[h // 2:].argmax(), lum[h // 2:].shape)
    px = np.roll(px, int((.5 - (AZ % (2 * math.pi)) / (2 * math.pi)) * w) % w - int(k), axis=1); c = px[..., :3]; f = np.minimum(1, 8. / np.maximum(c.max(-1, keepdims=True), 1e-6)); px[..., :3] = c * f; im.pixels.foreach_set(px.ravel()); im.update(); im.filepath_raw = f'{OUT}/langit.hdr'; im.file_format = 'HDR'; im.save(); return bpy.data.images.load(f'{OUT}/langit.hdr')
W_ = bpy.data.worlds.new('langit'); S.world = W_; nt = W_.node_tree; bg = next(n for n in nt.nodes if n.type == 'BACKGROUND'); e = nt.nodes.new('ShaderNodeTexEnvironment'); e.image = langit_malam() if MALAM else langit(); nt.links.new(e.outputs[0], bg.inputs[0])
MSW, MSE = ((.62, .78, 1.), .34) if MALAM else ((1, .80, .56), 4.4); sd = bpy.data.lights.new('matahari', 'SUN'); sd.energy = MSE; sd.color = MSW; sd.angle = math.radians(.8); so = bpy.data.objects.new('matahari', sd); S.collection.objects.link(so); so.rotation_euler = (-MS).to_track_quat('-Z', 'Y').to_euler()
LAMPION = []  # letak pendar lampu untuk permainan: x, y, z, besar, warna
if MALAM:
    r_ = random.Random(17); TERAS = [p for p in TERAS if r_.random() < .82] + [(48.2, 14.2, 2.35), (54.3, 14.2, 2.35), (60.4, 14.2, 2.35)]
    GANG = [(TIANG[0] + (-.35 if TIANG[0] < 50 else .35), TIANG[1], 4.6) for TIANG in ((16.0, 41), (16.0, 7.2), (99.4, 38.0), (99.5, 7.6))]
    for p in GANG: l_ = bpy.data.lights.new('gang', 'POINT'); l_.energy = 130; l_.color = (1., .74, .44); l_.shadow_soft_size = .08; o_ = bpy.data.objects.new('gang', l_); o_.location = p; S.collection.objects.link(o_)
    LAMPION += [(*p, .8, (1., .76, .46)) for p in GANG] + [(*p, 1.5, (1., .74, .44)) for p in JALAN] + [(*p, .42, (1., .80, .55)) for p in TERAS] + [(*p, .5, c) for p, w, c in LAMPU]
    for p in JALAN: l_ = bpy.data.lights.new('jalan', 'SPOT'); l_.energy = 1500; l_.color = (1., .70, .40); l_.spot_size = math.radians(150); l_.spot_blend = 1.; l_.shadow_soft_size = .12; o_ = bpy.data.objects.new('jalan', l_); o_.location = (p[0], p[1], p[2] - .1); S.collection.objects.link(o_)
    for p in TERAS: l_ = bpy.data.lights.new('teras', 'POINT'); l_.energy = 26; l_.color = (1., .78, .50); l_.shadow_soft_size = .06; o_ = bpy.data.objects.new('teras', l_); o_.location = p; S.collection.objects.link(o_)
for p_, w_, c_ in LAMPU: l_ = bpy.data.lights.new('l', 'AREA'); l_.shape = 'RECTANGLE'; l_.size, l_.size_y = 1.3, .3; l_.energy = w_; l_.color = c_; o_ = bpy.data.objects.new('l', l_); o_.location = p_; S.collection.objects.link(o_); o_.visible_camera = False
KAM = dict(kos=((58, 7.4, 1.7), (52, 16, 1.5), 55), jalan=((30, 75.6, 1.7), (60, 74.5, 1.6), 55), gang=((101, 66, 1.7), (101, 40, 1.4), 55), tengah=((18, 39, 1.7), (48, 40, 1.6), 55), warung=((94, 78.2, 1.7), (93.6, 70, 1.6), 55), bengkel=((22, 78.4, 1.8), (22, 68, 1.7), 60), barat=((13.6, 8, 1.7), (14, 40, 1.6), 55), atas=((60, -45, 75), (60, 38, 0), 50), selatan=((20, 4.8, 1.7), (60, 5.2, 1.5), 55), kebun=((38, 5, 1.7), (35, 14, 1.8), 60), musala=((52, 39.2, 1.7), (40, 43, 2), 60), simpang=((9, 78.5, 1.8), (30, 70, 2), 60))
S.render.engine = 'CYCLES'; cy = S.cycles; cy.device = 'CPU'; cy.max_bounces = 5; cy.diffuse_bounces = 4; cy.transparent_max_bounces = 16; cy.caustics_reflective = cy.caustics_refractive = False
if ARG.get('mode', 'foto') == 'foto':
    cy.samples = int(ARG.get('spp', 20)); cy.use_denoising = True; S.render.resolution_x, S.render.resolution_y = int(ARG.get('w', 960)), int(ARG.get('h', 540)); S.view_settings.view_transform = 'AgX'; S.view_settings.look = 'AgX - Medium High Contrast'; S.view_settings.exposure = 1.0
    for k in ARG.get('kam', 'kos').split(','): p, t, f = KAM[k]; c = bpy.data.cameras.new(k); o = bpy.data.objects.new(k, c); S.collection.objects.link(o); c.sensor_fit = 'VERTICAL'; c.angle_y = math.radians(f); o.location = p; o.rotation_euler = (Vector(t) - Vector(p)).to_track_quat('-Z', 'Y').to_euler(); S.camera = o; S.render.filepath = f'{OUT}/foto_{k}.png'; t0 = time.time(); bpy.ops.render.render(write_still=True); print('FOTO', k, round(time.time() - t0, 1), flush=True)
    raise SystemExit
exec(open(R_ + '/alat/bakar.py').read())
