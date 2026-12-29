# Kursi plastik warung, ringan (sekali gambar untuk semua kursi). Depan = -Y Blender.
import bpy, math, os
bpy.ops.wm.read_factory_settings(use_empty=True); V, F = [], []
def lembar(baris):  # baris titik menjadi permukaan halus
    b = len(V); n = len(baris[0]); [V.extend(r) for r in baris]
    for j in range(len(baris) - 1):
        for i in range(n - 1): F.append((b + j * n + i, b + j * n + i + 1, b + (j + 1) * n + i + 1, b + (j + 1) * n + i))
def kaki(a, c, wa=.055, wc=.032):  # penampang L, melebar di atas
    sx = 1 if a[0] > 0 else -1; sy = 1 if a[1] > 0 else -1; b = len(V)
    for p, w in ((a, wa), (c, wc)): V.extend([(p[0] - sx * w, p[1], p[2]), p, (p[0], p[1] - sy * w, p[2])])
    F.extend([(b, b + 1, b + 4, b + 3), (b + 1, b + 2, b + 5, b + 4)])
xs = [-.215, -.20, -.1, 0, .1, .20, .215]
def x_(i, l): return xs[i] * l
# dudukan: bibir depan melengkung turun, tengah sedikit cekung
D = [(-.225, .405, 1.0), (-.215, .43, 1.0), (-.10, .425, 1.0), (.05, .415, .98), (.17, .41, .94)]
lembar([[(x_(i, l), y, z - (.03 if i in (0, 6) else 0) - .008 * (i == 3)) for i in range(7)] for y, z, l in D])
# sandaran dengan tiga celah tegak
def sandar(t): return .17 + .10 * t + .02 * math.sin(t * 3.1), .41 + .40 * t
for a, b in ((-.205, -.135), (-.085, -.03), (.03, .085), (.135, .205)):
    lembar([[(x * (.96 + .04 * t), sandar(t)[0] - .035 * (abs(x) / .2) ** 2, sandar(t)[1]) for x in (a, b)] for t in (0, .3, .6, .82)])
lembar([[(xs[i] * .985 * (1 - .10 * (t > .95)), sandar(t)[0] - .035 * (abs(xs[i]) / .2) ** 2, sandar(t)[1] - .03 * (abs(xs[i]) / .2) ** 3 * (t > .95)) for i in range(7)] for t in (.80, .9, 1.0)])
# sandaran tangan
for s in (-1, 1):
    lembar([[(s * (.205 + w), y, z) for w in (0, .05)] for y, z in ((.215, .60), (.12, .625), (-.08, .625), (-.18, .61), (-.205, .56), (-.21, .41))])
    kaki((s * .235, -.225, .42), (s * .255, -.25, 0)); kaki((s * .215, .20, .42), (s * .235, .28, 0))
me = bpy.data.meshes.new('Kursi'); me.from_pydata(V, [], F); o = bpy.data.objects.new('Kursi', me); bpy.context.scene.collection.objects.link(o); me.polygons.foreach_set('use_smooth', [True] * len(F))
bpy.context.view_layer.objects.active = o; o.select_set(True); me.materials.append(bpy.data.materials.new('kursi')); me.validate(); print('KURSI', sum(len(f) - 2 for f in F))
bpy.ops.export_scene.gltf(filepath=os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/game/model/kursi.glb', use_selection=True, export_format='GLB')
