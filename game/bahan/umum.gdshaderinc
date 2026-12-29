// Warna akhir dan kabut jarak, dipakai semua bahan dunia. Masukan linear, keluaran lewat tabel 33^3 (kurva AgX).
global uniform highp sampler3D g_lut : filter_linear, repeat_disable;
global uniform vec4 g_kabut; // rgb warna, a kepadatan per meter

vec3 akhir(vec3 warna, float jarak) {
	warna = mix(g_kabut.rgb, warna, exp(-jarak * g_kabut.a)) * 2.0;
	vec3 s = clamp((log2(max(warna, vec3(0.0009765625))) + 10.0) / 16.5, 0.0, 1.0);
	return textureLod(g_lut, s * (32.0 / 33.0) + 0.5 / 33.0, 0.0).rgb;
}
