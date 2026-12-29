import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, math, sys
from mathutils import Vector
import os; R=os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene
def tk(m, f):
    nt=m.node_tree; p=next(x for x in nt.nodes if x.type=='BSDF_PRINCIPLED'); t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f); nt.links.new(t.outputs[0],p.inputs['Base Color']); nt.links.new(t.outputs[1],p.inputs['Alpha']); p.inputs['Roughness'].default_value=.7
X=[('pemain','jalan',8),('pemain','lari',6),('rahmat','diam',0),('kadek','diam',0),('kadek','jongkok',0),('warga1','jalan',5),('warga2','jalan_hp',9),('pemain','naik',15),('pemain','naik',0),('pemain','naik_kaki',0)]
mo=None
for i,(n,k,f) in enumerate(X):
    l=set(bpy.data.objects); la=set(bpy.data.actions); bpy.ops.import_scene.gltf(filepath=f'{R}/game/model/orang_{n}.glb'); b=[o for o in bpy.data.objects if o not in l]; rig=next(o for o in b if o.type=='ARMATURE'); ac=next(a for a in bpy.data.actions if a not in la and a.name.split('.')[0]==k); rig.animation_data_create()
    for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
    rig.animation_data.action=ac
    if hasattr(ac,'slots') and ac.slots: rig.animation_data.action_slot=ac.slots[0]
    [tk(s.material, f'{R}/game/tekstur/orang_{n}.png') for o in b if o.type=='MESH' for s in o.material_slots if s.material and 'orang' in s.material.name]
    xp=(i%5)*1.25; yp=-(i//5)*3.2; h=(0 if i<5 else 0)
    rig.location=(xp,yp,0)
    # bekukan pose
    S.frame_set(f)
    dg=bpy.context.evaluated_depsgraph_get()
    for o in b:
        if o.type=='MESH' and any(s.material and 'orang' in s.material.name for s in o.material_slots): m=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); q=bpy.data.objects.new('beku',m); q.matrix_world=o.matrix_world.copy(); S.collection.objects.link(q)
    if 'naik' in k:
        with bpy.data.libraries.load((AKAR + '/bangun/motor.blend')) as (a,c): c.objects=[x for x in a.objects]
        for o in c.objects:
            if o and o.type=='MESH': S.collection.objects.link(o); from mathutils import Matrix; o.matrix_world=Matrix.Translation((xp,yp,0))@Matrix.Rotation(-math.pi/2,4,'Z')@o.matrix_world
    for o in b: bpy.data.objects.remove(o)
W=bpy.data.worlds.new('w'); S.world=W; next(n for n in W.node_tree.nodes if n.type=='BACKGROUND').inputs[0].default_value=(.6,.7,.8,1)
sd=bpy.data.lights.new('s','SUN'); sd.energy=3; o=bpy.data.objects.new('s',sd); o.rotation_euler=(.8,.3,.4); S.collection.objects.link(o)
me=bpy.data.meshes.new('l'); me.from_pydata([(-9,-9,0),(12,-9,0),(12,9,0),(-9,9,0)],[],[(0,1,2,3)]); S.collection.objects.link(bpy.data.objects.new('l',me))
S.render.engine='CYCLES'; S.cycles.samples=20; S.cycles.use_denoising=True; S.render.resolution_x,S.render.resolution_y=1300,620; S.cycles.transparent_max_bounces=12
for nm,p,t,f in (('a',(2.5+2.2,-9.5+3,1.3),(2.5,0,.85),42),('b',(2.5,6.5,1.5),(2.5,0,.85),42),('c',(5.5,-10.6,1.5),(2.6,-3.2,.7),42),('d',(3.75,-1.2,1.75),(3.75,0,1.45),60)):
    c=bpy.data.cameras.new(nm); c.lens=f; o=bpy.data.objects.new(nm,c); S.collection.objects.link(o); o.location=p; o.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); S.camera=o; S.render.filepath=f'{R}/bangun/orang_{nm}.png'; bpy.ops.render.render(write_still=True)
