# Unduh ulang bahan mentah Poly Haven yang tercatat di aset/SUMBER.json.
import json, os, urllib.request
A = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'aset'); UA = {'User-Agent': 'plus62-aset'}
def ambil(u): return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=120).read()
for s in json.load(open(A + '/SUMBER.json')):
    f = json.loads(ambil('https://api.polyhaven.com/files/' + s['id']))
    daftar = [(f['hdri']['2k']['hdr']['url'], f"langit/{s['id']}_2k.hdr")] if 'hdri' in f else [(f[k]['1k']['jpg']['url'], f"tekstur/{s['id']}/{k}.jpg") for k in ('Diffuse', 'arm', 'nor_gl') if k in f]
    for u, p in daftar:
        t = os.path.join(A, p)
        if os.path.exists(t): continue
        os.makedirs(os.path.dirname(t), exist_ok=True); open(t, 'wb').write(ambil(u)); print(p)
