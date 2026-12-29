// Warna akhir dan kabut jarak, dipakai semua bahan dunia. Masukan linear, keluaran lewat tabel 33^3 (kurva AgX).
global uniform highp sampler3D g_lut : filter_linear, repeat_disable;
global uniform vec4 g_kabut; // rgb warna, a kepadatan per meter

vec3 akhir(vec3 warna, float jarak) {
	warna = mix(g_kabut.rgb, warna, exp(-jarak * g_kabut.a)) * 2.0;
	vec3 s = clamp((log2(max(warna, vec3(0.0009765625))) + 10.0) / 16.5, 0.0, 1.0);
	return textureLod(g_lut, s * (32.0 / 33.0) + 0.5 / 33.0, 0.0).rgb;
}

// Pulau cahaya rapat: tingkat mipmap dibatasi supaya warna antarpulau tidak bocor di kejauhan.
vec3 ambil_cahaya(sampler2D peta, highp vec2 uv) {
	highp vec2 besar = vec2(textureSize(peta, 0));
	highp vec2 dx = dFdx(uv) * besar;
	highp vec2 dy = dFdy(uv) * besar;
	return textureLod(peta, uv, clamp(0.5 * log2(max(dot(dx, dx), dot(dy, dy))), 0.0, 2.0)).rgb;
}
