# Motor parkir: semua bagian disatukan menjadi satu jala supaya cukup satu perintah gambar.
import bpy, sys, os
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/game/model/motor_jauh.glb'
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=P)
J = [o for o in bpy.data.objects if o.type == 'MESH']; bpy.ops.object.select_all(action='DESELECT')
for o in J: o.select_set(True)
A = J[0]; bpy.context.view_layer.objects.active = A; bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
if len(J) > 1: bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True); A.name = A.data.name = 'Badan'
m = A.data.materials[0]; A.data.materials.clear(); A.data.materials.append(m); A.data.polygons.foreach_set('material_index', [0] * len(A.data.polygons))
bpy.ops.object.select_all(action='DESELECT'); A.select_set(True); print('GABUNG', len(J), len(A.data.polygons), [c.name for c in A.data.color_attributes], [round(v, 2) for v in A.dimensions])
bpy.ops.export_scene.gltf(filepath=P, use_selection=True, export_format='GLB', export_animations=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False)
