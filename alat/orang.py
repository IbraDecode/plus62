# Uji mutu manusia: MPFB (aset CC0) lewat skrip, dirender di cahaya gang yang sama
import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, math, os, sys, time, json
from mathutils import Vector, Matrix, Euler
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
A = dict(a.split('=') for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
OUT = (AKAR + '/bangun/orang'); UD = LocationService.get_user_data()
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
S = bpy.context.scene
def buat(nama, x, putar, mk, kulit, rambut, baju, alis='eyebrow001', tint=(1, 1, 1), warna={}):
    b = HumanService.create_human(macro_detail_dict=mk, scale=0.1); b.name = nama
    HumanService.set_character_skin(f'{UD}/skins/{kulit}/{kulit}.mhmat', b, skin_type='GAMEENGINE')
    rig = HumanService.add_builtin_rig(b, A.get('rig', 'game_engine'))
    bag = [('eyes/high-poly/high-poly.mhclo', 'Eyes'), (f'eyebrows/{alis}/{alis}.mhclo', 'Eyebrows'), ('eyelashes/eyelashes02/eyelashes02.mhclo', 'Eyelashes'), (f'hair/{rambut}/{rambut}.mhclo', 'Hair')] + [(f'clothes/{c}/' + next(f for f in os.listdir(f'{UD}/clothes/{c}') if f.endswith('.mhclo')), 'Clothes') for c in baju]
    ob = {}
    for p, j in bag:
        if not os.path.exists(f'{UD}/{p}'): print('TIDAK ADA', p); continue
        o = HumanService.add_mhclo_asset(f'{UD}/{p}', b, asset_type=j, subdiv_levels=0, material_type='GAMEENGINE'); ob[p.split('/')[1]] = o
    akar = rig or b; bpy.context.view_layer.update()
    print('ORANG', nama, 'tinggi', round(max((b.matrix_world @ v.co).z for v in b.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices), 3), 'tulang', len(rig.data.bones) if rig else 0, {k: len(v.data.polygons) for k, v in ob.items()}, 'tubuh', len(b.data.polygons), flush=True)
    return akar, b, ob
def makro(**k): d = TargetService.get_default_macro_info_dict(); d['race'] = dict(asian=k.pop('asia', .75), caucasian=k.pop('kau', .12), african=k.pop('afr', .13)); d.update(k); return d
ORANG = dict(
 pemain=dict(mk=dict(gender=1., age=.5, muscle=.52, weight=.42, proportions=.55, height=.47, asia=.80, kau=.05, afr=.15), kulit='young_asian_male', rambut='short02', baju=['male_casualsuit06']),
 rahmat=dict(mk=dict(gender=1., age=.74, muscle=.45, weight=.68, proportions=.45, height=.42, asia=.82, kau=.03, afr=.15), kulit='middleage_asian_male', rambut='short01', baju=['namuhekam_male_polo_shirt', 'toigo_wool_pants']),
 kadek=dict(mk=dict(gender=0., age=.54, muscle=.62, weight=.48, proportions=.5, height=.47, asia=.80, kau=.05, afr=.15), kulit='middleage_asian_female', rambut='ponytail01', baju=['male_worksuit01']),
 warga1=dict(mk=dict(gender=0., age=.62, muscle=.42, weight=.62, proportions=.45, height=.44, asia=.80, kau=.05, afr=.15), kulit='middleage_asian_female', rambut='bob02', baju=['female_casualsuit01']),
 warga2=dict(mk=dict(gender=1., age=.6, muscle=.55, weight=.5, proportions=.5, height=.5, asia=.80, kau=.05, afr=.15), kulit='middleage_asian_male', rambut='short04', baju=['male_casualsuit04']))
W = ORANG[A['siapa']]; r1, b1, o1 = buat(A['siapa'], 0, 0, makro(**W['mk']), W['kulit'], W['rambut'], W['baju'])
print('TULANG', [b.name for b in r1.data.bones][:60])
for m in bpy.data.materials: print('BAHAN', m.name, [n.type for n in m.node_tree.nodes][:8], [n.image.name for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image])
bpy.ops.wm.save_as_mainfile(filepath=f'{OUT}/{A["siapa"]}_1.blend')
