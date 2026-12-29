# pindahkan rekaman gerak 100STYLE (BVH) ke rangka tokoh MPFB, potong jadi putaran mulus, ekspor GLB
import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, numpy as np, math, os, sys, json
from mathutils import Matrix, Vector, Quaternion
A = dict(a.split('=') for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
OUT = (AKAR + '/bangun/orang'); G = AKAR + '/aset/gerak'; S = bpy.context.scene
C = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # BVH (Y atas, hadap +Z) ke Blender (Z atas, hadap -Y)
def bvh(p):
    t = open(p).read().split('MOTION'); nama, induk, off, tumpuk = [], [], [], []; akhir = False
    for b in t[0].splitlines():
        w = b.split()
        if not w: continue
        if w[0] in ('ROOT', 'JOINT'): induk.append(tumpuk[-1] if tumpuk else -1); nama.append(w[1]); off.append([0, 0, 0]); cur = len(nama) - 1; akhir = False
        elif w[0] == 'End': akhir = True
        elif w[0] == '{': tumpuk.append(cur if not akhir else -9)
        elif w[0] == '}': tumpuk.pop(); akhir = False
        elif w[0] == 'OFFSET' and not akhir: off[cur] = [float(x) for x in w[1:4]]
    b = t[1].strip().splitlines(); d = np.array([[float(x) for x in l.split()] for l in b[2:]]); return nama, induk, np.array(off), d, float(b[1].split(':')[1])
def rot(ax, d):
    c, s = np.cos(np.radians(d)), np.sin(np.radians(d)); z, o = np.zeros_like(c), np.ones_like(c); r = {'x': [[o, z, z], [z, c, -s], [z, s, c]], 'y': [[c, z, s], [z, o, z], [-s, z, c]], 'z': [[c, -s, z], [s, c, z], [z, z, o]]}[ax]
    return np.moveaxis(np.array(r), (0, 1), (-2, -1))
def dunia(nama, induk, off, d):
    n = len(d); R = np.zeros((n, len(nama), 3, 3)); P = np.zeros((n, len(nama), 3))
    for j in range(len(nama)):
        e = d[:, 3 + j * 3 + 0: 3 + j * 3 + 3]; L = rot('y', e[:, 0]) @ rot('x', e[:, 1]) @ rot('z', e[:, 2])
        if induk[j] < 0: R[:, j] = L; P[:, j] = d[:, :3]
        else: R[:, j] = R[:, induk[j]] @ L; P[:, j] = P[:, induk[j]] + (R[:, induk[j]] @ off[j])
    return R, P
potong = {b.split(',')[0]: b.strip().split(',')[1:] for b in open(G + '/Frame_Cuts.csv')}; kol = open(G + '/Frame_Cuts.csv').readline().strip().split(',')[1:]
def klip(gaya, jenis):
    n, i, o, d, dt = bvh(f'{G}/{gaya}_{jenis}.bvh'); a, b = int(potong[gaya][kol.index(jenis + '_START')]), int(potong[gaya][kol.index(jenis + '_STOP')]); R, P = dunia(n, i, o, d[a:b]); return n, R, P, dt
MINP = 45
def putaran(n, R, P):  # cari satu putaran langkah lurus dengan sambungan paling mulus
    J = {k: x for x, k in enumerate(n)}; h = P[:, 0][:, [0, 2]]; v = np.gradient(h, axis=0) * 60; k = np.ones(41) / 41; vs = np.stack([np.convolve(v[:, c], k, 'same') for c in (0, 1)], 1); sp = np.linalg.norm(vs, axis=1); ar = np.unwrap(np.arctan2(vs[:, 0], vs[:, 1]))
    f = P[:, J['LeftAnkle']][:, [0, 2]] - h; dep = (f * np.stack([np.sin(ar), np.cos(ar)], 1)).sum(1); dep = np.convolve(dep, np.ones(5) / 5, 'same'); pk = [i for i in range(60, len(dep) - 60) if dep[i] == dep[i - 12:i + 13].max() and dep[i] > dep.std()]
    best = None; cepat = np.median(sp) * .9 if MINP < 45 else 0
    for a, b in zip(pk, pk[1:]):
        if not MINP < b - a < 100 or np.median(sp[a:b + 1]) < cepat: continue
        lurus = np.ptp(ar[a:b + 1]); laju = np.ptp(sp[a:b + 1]) / sp[a:b + 1].mean(); Ra, Rb = R[a], R[b]; Q = np.arccos(np.clip((np.trace(np.swapaxes(Ra, 1, 2) @ Rb, axis1=1, axis2=2) - 1) / 2, -1, 1)).mean(); skor = lurus * 1.5 + laju * .6 + Q * 2
        if best is None or skor < best[0]: best = (skor, a, b, float(np.degrees(lurus)), float(laju), float(np.degrees(Q)), float(np.median(sp[a:b + 1])), float(ar[a:b + 1].mean()))
    print('LAJU', np.percentile(sp, (5, 25, 50, 75, 95)).round()); return best
rig = next(o for o in S.objects if o.type == 'ARMATURE'); BN = rig.data.bones
PETA = {'pelvis': 'Hips', 'spine_01': 'Chest', 'spine_02': 'Chest3', 'spine_03': 'Chest4', 'neck_01': 'Neck', 'head': 'Head'}
for s, t in (('l', 'Left'), ('r', 'Right')): PETA.update({f'clavicle_{s}': t + 'Collar', f'upperarm_{s}': t + 'Shoulder', f'lowerarm_{s}': t + 'Elbow', f'hand_{s}': t + 'Wrist', f'thigh_{s}': t + 'Hip', f'calf_{s}': t + 'Knee', f'foot_{s}': t + 'Ankle', f'ball_{s}': t + 'Toe'})
Rr = {b.name: np.array(b.matrix_local.to_3x3()) for b in BN}; Hd = {b.name: np.array(b.head_local) for b in BN}
def sejajar(a, b): a, b = a / np.linalg.norm(a), b / np.linalg.norm(b); return np.array(Vector(a).rotation_difference(Vector(b)).to_matrix())
AL = {}
for s, x in (('l', 1), ('r', -1)):
    AL[f'upperarm_{s}'] = sejajar(Hd[f'lowerarm_{s}'] - Hd[f'upperarm_{s}'], [x, 0, 0]); AL[f'lowerarm_{s}'] = sejajar(Hd[f'hand_{s}'] - Hd[f'lowerarm_{s}'], [x, 0, 0]); AL[f'hand_{s}'] = sejajar(Hd[f'middle_01_{s}'] - Hd[f'hand_{s}'], [x, 0, 0])
    AL[f'thigh_{s}'] = sejajar(Hd[f'calf_{s}'] - Hd[f'thigh_{s}'], [0, 0, -1]); AL[f'calf_{s}'] = sejajar(Hd[f'foot_{s}'] - Hd[f'calf_{s}'], [0, 0, -1])
urut = [b.name for b in BN]; tinggi_pinggul = (Hd['thigh_l'][2] + Hd['thigh_r'][2]) / 2
def terapkan(nama, n, R, P, a, b, arah, putar=True, tekuk=24.):
    J = {k: x for x, k in enumerate(n)}; H = rot('y', np.array(-np.degrees(arah))); R = H @ R[a:b + 1]; P = (H @ P[a:b + 1][..., None])[..., 0]; N = b - a
    pin = (P[:, J['LeftHip']] + P[:, J['RightHip']]) / 2; sumber = 43.744 + 43.214 + 9.70 + 1.3; sk = tinggi_pinggul / sumber; jl = P[:, 0].copy(); t = np.linspace(0, 1, N + 1)[:, None]
    maju = (jl[-1] - jl[0]) / (N / 60) * sk; ak = (jl - jl[0]) - t * (jl[-1] - jl[0]) if putar else jl - jl.mean(0); ak[:, 1] = jl[:, 1] - 43.744 - 43.214 - 9.70 - 1.3
    act = bpy.data.actions.new(nama); rig.animation_data_create(); rig.animation_data.action = act; M = round(N / 2); awal = {}
    for f in range(M + 1):
        i = min(N, f * N / M); i0 = int(i); i1 = min(N, i0 + 1); w = i - i0; glob = {}
        for bn in urut:
            pr = BN[bn].parent; src = PETA.get(bn)
            if src:
                q0, q1 = Quaternion(Matrix(R[i0, J[src]]).to_quaternion()), Quaternion(Matrix(R[i1, J[src]]).to_quaternion()); q = q0.slerp(q1, w)
                if putar:  # tutup putaran: sebar selisih awal-akhir
                    if bn not in awal: awal[bn] = (Quaternion(Matrix(R[0, J[src]]).to_quaternion()), Quaternion(Matrix(R[-1, J[src]]).to_quaternion()))
                    e = awal[bn][0] @ awal[bn][1].inverted(); q = Quaternion().slerp(e, f / M) @ q
                Rq = np.array(q.to_matrix()); Rq = Rq @ rot('x', np.array(-math.degrees(CD[bn]) * KH[bn])) if bn in KH else Rq; D = C @ Rq @ C.T; glob[bn] = D @ AL.get(bn, np.eye(3)) @ Rr[bn]
            else:
                rel = np.linalg.inv(Rr[pr.name]) @ Rr[bn] if pr else Rr[bn]; glob[bn] = (glob[pr.name] @ rel) if pr else rel
                if any(k in bn for k in ('index', 'middle', 'ring', 'pinky')) and pr: glob[bn] = glob[bn] @ np.array(Matrix.Rotation(math.radians(tekuk), 3, A.get('sumbu', 'X')))
            lok = np.linalg.inv(np.linalg.inv(Rr[pr.name]) @ Rr[bn]) @ np.linalg.inv(glob[pr.name]) @ glob[bn] if pr else np.linalg.inv(Rr[bn]) @ glob[bn]
            pb = rig.pose.bones[bn]; pb.rotation_mode = 'QUATERNION'; qn = Matrix(lok).to_quaternion()
            if f and qn.dot(pb.rotation_quaternion) < 0: qn.negate()
            pb.rotation_quaternion = qn
            if src or 'index' in bn or 'middle' in bn or 'ring' in bn or 'pinky' in bn: pb.keyframe_insert('rotation_quaternion', frame=f)
            if bn == 'pelvis':
                x = ak[i0] * (1 - w) + ak[i1] * w; geser = C @ (x * sk); pb.location = Vector(np.linalg.inv(Rr[bn]) @ geser); pb.keyframe_insert('location', frame=f)
    return dict(nama=nama, bingkai=M, detik=round(N / 60, 3), laju=round(float(np.linalg.norm(maju[[0, 2]])), 3))
def condong(gaya='Neutral'):  # kemiringan depan-belakang kepala dan leher saat diam
    n, R, P, dt = klip(gaya, 'ID'); J = {k: x for x, k in enumerate(n)}; o = {}
    for bn, src in (('neck_01', 'Neck'), ('head', 'Head')): q = R[120:420, J[src]]; f = (np.swapaxes(R[120:420, 0], 1, 2) @ q)[:, :, 2].mean(0); o[bn] = math.atan2(-f[1], f[2])
    return o
CD = condong(); print('CONDONG', {k: round(math.degrees(v), 1) for k, v in CD.items()}); KH = {'neck_01': .35, 'head': .85}
S.render.fps = 30; info = []
for nama, gaya, jenis in (('jalan', 'Neutral', 'FW'), ('jalan_hp', 'OnPhoneRight', 'FW'), ('lari', 'Neutral', 'FR'), ('tua', 'Old', 'FW')):
    MINP = 34 if jenis == 'FR' else 45; n, R, P, dt = klip(gaya, jenis); b = putaran(n, R, P); print('PUTARAN', nama, 'bingkai', b[1], b[2], 'belok %.1f derajat, beda laju %.2f, beda pose %.1f derajat, laju sumber %.0f cm/s' % b[3:7], flush=True); info.append(terapkan(nama, n, R, P, b[1], b[2], b[7])); print(info[-1], flush=True)
n, R, P, dt = klip('Neutral', 'ID'); h = P[300, 0]; f = R[300, 0] @ [0, 0, 1]; info.append(terapkan('diam', n, R, P, 120, 420, math.atan2(f[0], f[2]))); print(info[-1])
# ---------- pose di motor dan jongkok: dihitung dengan pengunci tangan dan kaki ----------
from mathutils import Euler
SM, PM = Vector((-.446, 0, .895)).normalized(), Vector((1.222, 0, .25))
def mt(x, y, z, st=0.):  # titik motor -> ruang tokoh (motor hadap +X, tokoh hadap -Y), ikut putaran setang
    v = Vector((x, y, z)); v = PM + Matrix.Rotation(math.radians(st), 3, SM) @ (v - PM) if st else v; return Vector((v.y, -v.x, v.z))
def basis(d, n): d = d.normalized(); n = (n - d * n.dot(d)).normalized(); return np.array(Matrix((d, n, d.cross(n))).transposed())
def pose(act, f, panggul, condong_, tangan, kaki, kepala=0., tekuk_=62., lutut=.35, siku=None, dirt=None):
    glob = {}; pos = {}
    def turunkan(bn):
        pr = BN[bn].parent; rel = np.linalg.inv(Rr[pr.name]) @ Rr[bn] if pr else Rr[bn]; glob[bn] = glob[pr.name] @ rel if pr else rel; pos[bn] = pos[pr.name] + glob[pr.name] @ np.linalg.inv(Rr[pr.name]) @ (Hd[bn] - Hd[pr.name]) if pr else Hd[bn]
    def rx(a): return np.array(Matrix.Rotation(math.radians(a), 3, 'X'))
    def dua(atas, bawah, ujung, target, kutub):  # dua tulang
        a = Vector(pos[atas]); L1 = float(np.linalg.norm(Hd[bawah] - Hd[atas])); L2 = float(np.linalg.norm(Hd[ujung] - Hd[bawah])); t = Vector(target); d = t - a; D = min(d.length, (L1 + L2) * .998); d.normalize(); c = (L1 * L1 + D * D - L2 * L2) / (2 * L1 * D); kt = Vector(kutub) - d * Vector(kutub).dot(d); kt.normalize(); m = a + d * (L1 * c) + kt * (L1 * math.sqrt(max(0, 1 - c * c)))
        glob[atas] = sejajar(np.array(Hd[bawah] - Hd[atas]), np.array(m - a)) @ Rr[atas]; pos[bawah] = np.array(m); e = a + d * D; glob[bawah] = sejajar(np.array(Hd[ujung] - Hd[bawah]), np.array(e - m)) @ Rr[bawah]; pos[ujung] = np.array(e)
    for bn in urut:
        pr = BN[bn].parent; s = bn[-1]
        if bn == 'pelvis' : pos[bn] = np.array(panggul, float); glob[bn] = rx(condong_ * .35) @ Rr[bn]
        elif bn in ('spine_01', 'spine_02', 'spine_03'): turunkan(bn); glob[bn] = rx(condong_ * {'spine_01': .6, 'spine_02': .85, 'spine_03': 1.}[bn]) @ Rr[bn]
        elif bn in ('neck_01', 'head'): turunkan(bn); glob[bn] = rx(condong_ * (.45 if bn == 'neck_01' else .0) + kepala) @ Rr[bn]
        elif bn.startswith('upperarm_') and bn[:-1] == 'upperarm_': turunkan(bn); x = 1 if s == 'l' else -1; dua(bn, f'lowerarm_{s}', f'hand_{s}', tangan[s], (siku or {}).get(s, (x * .75, .35, -.8)))
        elif bn.startswith('thigh_') and bn[:-1] == 'thigh_': turunkan(bn); x = 1 if s == 'l' else -1; dua(bn, f'calf_{s}', f'foot_{s}', kaki[s], (x * lutut, -1, .55))
        elif bn in ('lowerarm_l', 'lowerarm_r', 'calf_l', 'calf_r'): pass
        elif bn in ('hand_l', 'hand_r'):
            d = Vector(Hd[f'middle_01_{s}'] - Hd[bn]); n = d.cross(Vector(Hd[f'index_01_{s}'] - Hd[f'pinky_01_{s}'])); n = n if n.z < 0 else -n; dt_ = (dirt or {}).get(s, ((0, -.93, -.38), (0, .38, -.93))); glob[bn] = basis(Vector(dt_[0]), Vector(dt_[1])) @ basis(d, n).T @ Rr[bn]
        elif bn in ('foot_l', 'foot_r'): glob[bn] = Rr[bn]
        elif pr: 
            turunkan(bn)
            if any(k in bn for k in ('index', 'middle', 'ring', 'pinky')): glob[bn] = glob[bn] @ np.array(Matrix.Rotation(math.radians(tekuk_), 3, 'X'))
        else: turunkan(bn)
    for bn in urut:
        pr = BN[bn].parent; lok = np.linalg.inv(np.linalg.inv(Rr[pr.name]) @ Rr[bn]) @ np.linalg.inv(glob[pr.name]) @ glob[bn] if pr else np.linalg.inv(Rr[bn]) @ glob[bn]; pb = rig.pose.bones[bn]; pb.rotation_mode = 'QUATERNION'; qn = Matrix(lok).to_quaternion()
        if f and qn.dot(pb.rotation_quaternion) < 0: qn.negate()
        pb.rotation_quaternion = qn; pb.keyframe_insert('rotation_quaternion', frame=f)
        if bn == 'pelvis': pr = BN[bn].parent; pb.location = Vector(np.linalg.inv(Rr[bn]) @ (np.array(panggul, float) - Hd[bn])); pb.keyframe_insert('location', frame=f)
def aksi(nama): a = bpy.data.actions.new(nama); rig.animation_data.action = a; return a
HR = {s: Vector((0, .056, -.002)) for s in 'lr'}
def di_motor(f, st, kaki_kiri=None):
    tg = {s: mt(.80, x * .275, .974, st) + HR[s] for s, x in (('l', 1), ('r', -1))}; kk = {s: mt(.60, x * .125, .325 + .085) for s, x in (('l', 1), ('r', -1))}
    if kaki_kiri: kk['l'] = mt(*kaki_kiri)
    pose(None, f, (0, -.10, .755 + .115), 7, tg, kk, 4)
a = aksi('naik'); [di_motor(k * 5, -24 + k * 8) for k in range(7)]; a = aksi('naik_kaki'); di_motor(0, 0, (.36, .34, .085)); di_motor(1, 0, (.36, .34, .085))
a = aksi('jongkok')
for f, z in ((0, 0), (45, .012), (90, 0)): pose(None, f, (0, .16, .30 + z), 34, {'l': (.16, -.50, .52 + z), 'r': (-.13, -.52, .44 - z)}, {'l': (.15, -.06, .095), 'r': (-.15, -.02, .095)}, 10, 45, .55, {'l': (.9, .2, -.4), 'r': (-.9, .2, -.4)})
info += [dict(nama='naik', bingkai=30), dict(nama='naik_kaki', bingkai=1), dict(nama='jongkok', bingkai=90)]
rig.animation_data.action = None
for a in bpy.data.actions: a.use_fake_user = True
json.dump(info, open(f'{OUT}/{A["siapa"]}.json', 'w')); bpy.ops.wm.save_as_mainfile(filepath=f'{OUT}/{A["siapa"]}_2.blend')
