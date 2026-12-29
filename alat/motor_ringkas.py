# ringankan motor untuk peramban: satu bahan, warna dan sifat permukaan disimpan per titik, normal dipindah dari versi halus
import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, bmesh, math, os, sys, numpy as np
A = dict(a.split('=', 1) for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
OUT = (AKAR + '/bangun'); S = bpy.context.scene; T = int(A.get('tri', 46000)); L = [o for o in S.objects if o.type == 'MESH']
for o in list(L):  # tulisan plat terlalu rapat: ringkas dulu
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(1.2), verts=bm.verts[:], edges=bm.edges[:], delimit={'MATERIAL', 'SHARP'}); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(o.data); bm.free()
JATAH = dict(badan=8200, setang=4200, roda_depan=2300, roda_belakang=2000, ayun=2300, peredam=400, standar=150) if A.get('ringan', '1') == '1' else dict(badan=2600, setang=1300, roda_depan=700, roda_belakang=650, ayun=700, peredam=60, standar=60); print('AWAL', sum(len(o.data.polygons) for o in L))
bh = bpy.data.materials.new('motor'); hasil = []
for o in L:
    asli = o.copy(); asli.data = o.data.copy(); S.collection.objects.link(asli); me = o.data; n = len(me.polygons)
    wr = np.zeros((len(me.loops), 4), np.float32); rm = np.zeros((len(me.loops), 4), np.float32)
    for q in me.polygons:
        p = next(x for x in me.materials[q.material_index].node_tree.nodes if x.type == 'BSDF_PRINCIPLED').inputs; kaca = p['Transmission Weight'].default_value > .5
        for li in q.loop_indices: wr[li] = (*((.55, .57, .58) if kaca else p['Base Color'].default_value[:3]), 1); rm[li] = (p['Roughness'].default_value, .35 if kaca else p['Metallic'].default_value, p['Coat Weight'].default_value, 1)
    c = me.color_attributes.new('Warna', 'FLOAT_COLOR', 'CORNER'); c.data.foreach_set('color', wr.ravel()); d = me.color_attributes.new('_RM', 'FLOAT_COLOR', 'CORNER'); d.data.foreach_set('color', rm.ravel()); me.color_attributes.active_color = c; me.color_attributes.render_color_index = 0
    r = min(1, JATAH[o.name] / n); m = o.modifiers.new('r', 'DECIMATE'); m.ratio = r; m.use_collapse_triangulate = True; bpy.context.view_layer.objects.active = o; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.modifier_apply(modifier='r')
    m = o.modifiers.new('n', 'DATA_TRANSFER'); m.object = asli; m.use_loop_data = True; m.data_types_loops = {'CUSTOM_NORMAL'}; m.loop_mapping = 'POLYINTERP_NEAREST'; bpy.ops.object.modifier_apply(modifier='n'); bpy.data.objects.remove(asli); o.data.materials.clear(); o.data.materials.append(bh); hasil.append((o.name, len(o.data.polygons)))
# poros gerak: titik asal tiap kelompok dipindah ke sumbunya
from mathutils import Vector, Matrix
PIVOT = {'roda_depan': (1.262, 0, .25), 'roda_belakang': (0, 0, .259), 'setang': (1.222, 0, .25), 'ayun': (.305, 0, .296), 'standar': (.480, .120, .262)}
for o in L:
    if o.name in PIVOT: v = Vector(PIVOT[o.name]); o.data.transform(Matrix.Translation(-v)); o.location = v
bpy.context.view_layer.update(); O = {o.name: o for o in L}
for a, i in (('roda_depan', 'setang'), ('roda_belakang', 'ayun')): M = O[a].matrix_world.copy(); O[a].parent = O[i]; bpy.context.view_layer.update(); O[a].matrix_world = M
print('AKHIR', dict(hasil), sum(x[1] for x in hasil)); bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=(AKAR + '/game/model/') + A.get('nama', 'motor') + '.glb', export_format='GLB', export_yup=True, export_animations=False, export_vertex_color='ACTIVE', export_attributes=True, export_all_vertex_colors=False, export_texcoords=False, export_extras=False); print('GLB', round(os.path.getsize((AKAR + '/game/model/') + A.get('nama', 'motor') + '.glb') / 1e6, 2))
