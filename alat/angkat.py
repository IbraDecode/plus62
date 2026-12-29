# Mata menyesuaikan diri di tempat teduh; kamera HP juga. Bagian gelap diangkat, bagian terang nyaris tetap.
import numpy as np
def angkat(L):
    y = np.asarray(L)[..., :3] @ np.array([.2126, .7152, .0722]); return L * (1 + 1.5 / (1 + (np.maximum(y, 0) / .12) ** 1.3))[..., None]
