# tabel warna 33^3 dari OCIO Blender: masukan linear sesudah eksposur, keluaran sRGB siap tampil
import os; AKAR = os.environ.get('PLUS62', os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import bpy, numpy as np, os, sys
import PyOpenColorIO as O
A = dict(a.split('=') for a in sys.argv[sys.argv.index('--') + 1:]) if '--' in sys.argv else {}
c = O.Config.CreateFromFile(os.path.join(bpy.utils.resource_path('LOCAL'), 'datafiles/colormanagement/config.ocio')); lp = O.LegacyViewingPipeline(); lp.setDisplayViewTransform(O.DisplayViewTransform(src='Linear Rec.709', display='sRGB', view='AgX')); lp.setLooksOverrideEnabled(True); lp.setLooksOverride('AgX - Medium High Contrast'); cpu = lp.getProcessor(c).getDefaultCPUProcessor()
N, LO, HI = 33, -10., 6.5; g = 2 ** (LO + (HI - LO) * np.arange(N) / (N - 1)); g[0] = 0
b_, g_, r_ = np.meshgrid(g, g, g, indexing='ij'); x = np.stack([r_, g_, b_], -1).reshape(-1, 3).astype(np.float32); y = x.copy(); cpu.applyRGB(y); y8 = np.clip(np.round(y * 255), 0, 255).astype(np.uint8)
np.concatenate([y8, np.full((len(y8), 1), 255, np.uint8)], 1).tofile(AKAR + '/game/model/lut.bin')
rng = np.random.default_rng(1); t = (2. ** rng.uniform(-9, 5, (20000, 1)) * rng.uniform(.15, 1, (20000, 3))).astype(np.float32); ac = t.copy(); cpu.applyRGB(ac); T = y8.reshape(N, N, N, 3) / 255.
s = np.clip((np.log2(np.maximum(t, 2 ** LO)) - LO) / (HI - LO), 0, 1) * (N - 1); i = np.minimum(s.astype(int), N - 2); f = s - i; h = 0
for dz in (0, 1):
    for dy in (0, 1):
        for dx in (0, 1): w = np.where(dx, f[:, 0], 1 - f[:, 0]) * np.where(dy, f[:, 1], 1 - f[:, 1]) * np.where(dz, f[:, 2], 1 - f[:, 2]); h = h + w[:, None] * T[i[:, 2] + dz, i[:, 1] + dy, i[:, 0] + dx]
d = np.abs(h - ac); print(f'LUT beda rata {d.mean():.4f} p95 {np.percentile(d, 95):.4f} maks {d.max():.4f}')
