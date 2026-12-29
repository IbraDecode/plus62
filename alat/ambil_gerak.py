import io, sys, zipfile, urllib.request, os, re
U = 'https://zenodo.org/api/records/8127870/files/100STYLE.zip/content'; UA = {'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) asset-audit/1.0'}
class Jauh(io.RawIOBase):
    def __init__(s, u):
        s.u = u; s.p = 0; s.total = 0; s.c = {}
        r = urllib.request.urlopen(urllib.request.Request(u, headers={**UA, 'Range': 'bytes=0-0'}), timeout=60)
        cr = r.headers.get('Content-Range'); print('range', r.status, cr, flush=True)
        if r.status != 206: raise SystemExit('tidak mendukung range')
        s.n = int(cr.split('/')[1])
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s, o, w=0): s.p = o if w == 0 else s.p + o if w == 1 else s.n + o; return s.p
    B = 1 << 20
    def blok(s, i):
        if i not in s.c:
            a = i * s.B; b = min(s.n, a + s.B) - 1
            r = urllib.request.urlopen(urllib.request.Request(s.u, headers={**UA, 'Range': f'bytes={a}-{b}'}), timeout=120); s.c[i] = r.read(); s.total += len(s.c[i])
            if len(s.c) > 24: s.c.pop(next(iter(s.c)))
        return s.c[i]
    def readinto(s, m):
        k = min(len(m), s.n - s.p)
        if k <= 0: return 0
        i = s.p // s.B; d = s.blok(i); o = s.p - i * s.B; q = d[o:o + k]; m[:len(q)] = q; s.p += len(q); return len(q)
f = Jauh(U); z = zipfile.ZipFile(io.BufferedReader(f, 1 << 20)); L = z.namelist(); print(len(L), 'berkas; indeks terbaca', round(f.total / 1e6, 1), 'MB', flush=True)
if len(sys.argv) < 3:
    print([n for n in L if n.count('/') <= 1][:12]); print([n for n in L if re.search('Neutral|Phone|Texting|Relaxed|Old|Tired', n)][:80]); g = sorted({n.split('/')[1] for n in L if n.count('/') >= 2}); print(len(g), ' '.join(g))
else:
    for p in sys.argv[2:]:
        for n in L:
            if re.search(p, n) and not n.endswith('/') and '__MACOSX' not in n:
                b = z.read(n); o = os.path.join(sys.argv[1], os.path.basename(n)); open(o, 'wb').write(b); print('ambil', n, round(len(b) / 1e6, 1), 'MB', flush=True)
print('unduh total', round(f.total / 1e6, 1), 'MB')
