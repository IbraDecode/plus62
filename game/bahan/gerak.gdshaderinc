// Benda bergerak: cahaya sekitar dari kubus panggang (per titik), matahari disaring peta sinar.
render_mode unshaded, fog_disabled, shadows_disabled;
#include "umum.gdshaderinc"
global uniform highp sampler2D g_duga : filter_linear, repeat_disable;
global uniform sampler2D g_sinar : filter_linear, repeat_disable;
global uniform vec3 g_arah;      // menuju matahari
global uniform vec3 g_matahari;  // terang matahari / pi
varying vec3 sekitar;
varying vec3 normal_dunia;
varying highp vec3 dunia;

// Peta 55 x 43 titik tiap 2 m mulai (4, 0), enam arah ditumpuk: +x -x +y -y +z -z (y utara).
vec3 duga(vec2 g, float arah) {
	return textureLod(g_duga, vec2((g.x + 0.5) / 55.0, (g.y + 0.5 + arah * 43.0) / 258.0), 0.0).rgb;
}

vec3 cahaya_sekitar(vec3 p, vec3 n) {
	vec2 g = clamp(vec2((p.x - 4.0) * 0.5, -p.z * 0.5), vec2(0.0), vec2(54.0, 42.0));
	vec3 w = n * n;
	return w.x * duga(g, n.x > 0.0 ? 0.0 : 1.0) + w.z * duga(g, n.z < 0.0 ? 2.0 : 3.0) + w.y * duga(g, n.y > 0.0 ? 4.0 : 5.0);
}

// Tinggi 0,12 / 0,95 / 1,75 m di atas lantai.
float sinar(vec3 p) {
	vec3 s = textureLod(g_sinar, vec2((p.x - 4.0) / 108.0, 1.0 + p.z / 84.0), 0.0).rgb;
	return p.y < 0.95 ? mix(s.r, s.g, clamp((p.y - 0.12) / 0.83, 0.0, 1.0)) : mix(s.g, s.b, clamp((p.y - 0.95) / 0.8, 0.0, 1.0));
}

void vertex() {
	dunia = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_dunia = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	sekitar = cahaya_sekitar(dunia, normal_dunia);
}
