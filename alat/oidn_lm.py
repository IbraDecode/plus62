# oidn_lm.py masuk.f32 lebar tinggi keluar.f32 : bersihkan derau lightmap HDR (OIDN RTLightmap)
import ctypes, sys, os
D = os.environ['OIDN_LIB']; L = ctypes.CDLL(D + '/libOpenImageDenoise.so.2'); v, z, s = ctypes.c_void_p, ctypes.c_size_t, ctypes.c_char_p
L.oidnNewDevice.restype = v; L.oidnNewDevice.argtypes = [ctypes.c_int]; L.oidnCommitDevice.argtypes = [v]; L.oidnNewFilter.restype = v; L.oidnNewFilter.argtypes = [v, s]; L.oidnSetSharedFilterImage.argtypes = [v, s, v, ctypes.c_int] + [z] * 5; L.oidnCommitFilter.argtypes = [v]; L.oidnExecuteFilter.argtypes = [v]; L.oidnGetDeviceError.argtypes = [v, ctypes.POINTER(s)]; L.oidnGetDeviceError.restype = ctypes.c_int
w, h = int(sys.argv[2]), int(sys.argv[3]); a = bytearray(open(sys.argv[1], 'rb').read()); assert len(a) == w * h * 12; o = bytearray(len(a)); ca = (ctypes.c_char * len(a)).from_buffer(a); co = (ctypes.c_char * len(o)).from_buffer(o)
d = L.oidnNewDevice(1); L.oidnCommitDevice(d); f = L.oidnNewFilter(d, b'RTLightmap'); L.oidnSetSharedFilterImage(f, b'color', ctypes.addressof(ca), 3, w, h, 0, 0, 0); L.oidnSetSharedFilterImage(f, b'output', ctypes.addressof(co), 3, w, h, 0, 0, 0); L.oidnCommitFilter(f); L.oidnExecuteFilter(f)
e = s(); k = L.oidnGetDeviceError(d, ctypes.byref(e))
if k: raise SystemExit(f'OIDN {k} {e.value}')
open(sys.argv[4], 'wb').write(o)
