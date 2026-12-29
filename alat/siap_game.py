# Hasil panggang -> berkas siap pakai di Godot: tabel warna linear, langit siap tampil, pantulan langit, setelan impor.
import os, sys, glob, re, shutil, numpy as np; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from angkat import angkat
from PIL import Image
AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); G = AKAR + '/game'; B = AKAR + '/bangun'; EV = 2 ** 1.0
def baca_hdr(p):
    f = open(p, 'rb'); 
    while f.readline().strip(): pass
    _, h, _, w = f.readline().split(); h, w = int(h), int(w); d = np.frombuffer(f.read(), np.uint8); o = np.zeros((h, w, 4), np.uint8); i = 0
    if d[0] != 2 or d[1] != 2: o = d[:h * w * 4].reshape(h, w, 4)
    else:
        for y in range(h):
            i += 4
            for c in range(4):
                x = 0
                while x < w:
                    n = int(d[i])
                    if n > 128: o[y, x:x + n - 128, c] = d[i + 1]; x += n - 128; i += 2
                    else: o[y, x:x + n, c] = d[i + 1:i + 1 + n]; x += n; i += n + 1
    return o[..., :3].astype(np.float32) * (2. ** (o[..., 3:].astype(np.float32) - 136))
lut = np.fromfile(AKAR + '/aset/lut_srgb.bin', np.uint8).reshape(33, 33, 33, 4)[..., :3] / 255.
lin = np.where(lut <= .04045, lut / 12.92, ((lut + .055) / 1.055) ** 2.4); np.concatenate([lin, np.ones((33, 33, 33, 1))], -1).astype(np.float16).tofile(G + '/model/lut.bin')
def warna(x):  # tabel warna yang sama dengan shader
    s = np.clip((np.log2(np.maximum(x * EV, 2 ** -10)) + 10) / 16.5, 0, 1) * 32; i = np.minimum(s.astype(int), 31); f = s - i; o = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1): w = np.where(a, f[..., 0], 1 - f[..., 0]) * np.where(b, f[..., 1], 1 - f[..., 1]) * np.where(c, f[..., 2], 1 - f[..., 2]); o = o + w[..., None] * lut[i[..., 2] + c, i[..., 1] + b, i[..., 0] + a]
    return o
rng = np.random.default_rng(1); Image.MAX_IMAGE_PIXELS = None
SET = [('', 8.)] + ([('_malam', .25)] if os.path.exists(B + '/duga_malam.bin') else [])
for A, SK in SET:
    L = np.roll(baca_hdr(f'{B}/langit{A}.hdr'), 512, 1)  # tengah gambar = utara, sesuai Godot
    h, w = L.shape[:2]; print('langit' + A, L.shape, 'cakrawala', L[h // 2 - 12:h // 2 - 2].mean((0, 1)).round(3)); L[h // 2:] = L[h // 2 - 3:h // 2 - 1].mean(0)
    Image.fromarray(np.clip(warna(L[:h // 2 + 64]) * 255 + rng.random((h // 2 + 64, w, 1)), 0, 255).astype(np.uint8)).save(f'{G}/tekstur/langit{A}.png')
    k = L.reshape(h // 4, 4, w // 4, 4, 3).mean((1, 3)); Image.fromarray((np.sqrt(np.clip(k / SK, 0, 1)) * 255 + .5).astype(np.uint8)).save(f'{G}/tekstur/langit_pantul{A}.png')
    # peta cahaya: teduh diangkat
    for n in ('cahaya' + A, 'cahaya_tanah' + A):
        a = np.asarray(Image.open(f'{B}/{n}.png').convert('RGB'), np.float32) / 255; a = np.sqrt(np.clip(angkat(a * a * 2.2) / 2.2, 0, 1)); Image.fromarray(np.clip(a * 255 + rng.random(a.shape), 0, 255).astype(np.uint8)).save(f'{G}/tekstur/{n}.png')
    d = np.fromfile(f'{B}/duga{A}.bin', np.float16).reshape(-1, 4).astype(np.float32); d[:, :3] = angkat(d[:, :3]); d.astype(np.float16).tofile(f'{G}/model/duga{A}.bin')
shutil.copy(B + '/tinggi.bin', G + '/model/tinggi.bin')
# setelan impor tekstur: kompres VRAM dan mipmap untuk dunia; data tepat untuk peta sinar
ATUR = {'sinar': (0, 0, -1), 'langit': (0, 0, -1), 'cahaya': (2, 1, 2), 'cahaya_tanah': (2, 1, 2), 'langit_pantul': (0, 1, 5)}
DASAR = 'compress/high_quality=%s\ncompress/high_quality_mode=1\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/normal_map=0\ncompress/channel_pack=0\nroughness/mode=0\nroughness/src_normal=""\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\nprocess/normal_map_invert_y=false\nprocess/hdr_as_srgb=false\nprocess/hdr_clamp_exposure=false\nprocess/size_limit=%d\ndetect_3d/compress_to=0\n'
for p in glob.glob(G + '/tekstur/*.png'):
    n = os.path.basename(p)[:-4]; c, m, l = ATUR.get(n.replace('_malam', ''), (2, 1, -1)); uk = 1024 if n.startswith('orang_') and n != 'orang_pemain' else 0; uid = re.search(r'uid="(uid://[^"]+)"', open(p + '.import').read()) if os.path.exists(p + '.import') else None
    open(p + '.import', 'w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n' + (f'uid="{uid[1]}"\n' if uid else '') + f'\n[deps]\n\nsource_file="res://tekstur/{n}.png"\n\n[params]\n\ncompress/mode={c}\nmipmaps/generate={"true" if m else "false"}\nmipmaps/limit={l}\n' + DASAR % ('true' if n.startswith('cahaya') else 'false', uk))
for p in glob.glob(G + '/model/blok*.glb'):
    open(p + '.import', 'w').write(f'[remap]\n\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n\n[deps]\n\nsource_file="res://model/{os.path.basename(p)}"\n\n[params]\n\nmeshes/ensure_tangents=false\nmeshes/generate_lods=false\nmeshes/create_shadow_meshes=false\nmeshes/light_baking=0\nmeshes/force_disable_compression=false\nanimation/import=false\ngltf/embedded_image_handling=0\n')
