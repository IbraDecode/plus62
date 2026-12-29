shader_type spatial;
#include "gerak.gdshaderinc"
global uniform sampler2D g_langit : filter_linear_mipmap, repeat_enable;
global uniform float g_langit_skala;
uniform vec3 cat : source_color = vec3(0.42, 0.13, 0.15);
uniform vec3 cat_asal = vec3(0.150, 0.014, 0.018);

void fragment() {
	vec3 n = normalize(normal_dunia);
	vec3 pandang = normalize(dunia - CAMERA_POSITION_WORLD);
	// Bagian bercat dikenali dari rona merahnya, lalu diganti warna motor ini.
	vec3 dasar = COLOR.rgb;
	float bercat = smoothstep(0.5, 0.8, (dasar.r - max(dasar.g, dasar.b)) / max(dasar.r, 0.02)) * step(0.03, dasar.r);
	dasar = mix(dasar, cat * dasar.r / cat_asal.r, bercat);
	float s = sinar(dunia);
	vec3 r = reflect(pandang, n);
	float f = 0.04 + 0.96 * pow(1.0 - clamp(-dot(n, pandang), 0.0, 1.0), 5.0);
	vec3 l = textureLod(g_langit, vec2(0.5 + atan(r.x, -r.z) * 0.15915494, acos(clamp(r.y, -1.0, 1.0)) * 0.31830989), 2.5).rgb;
	float atas = smoothstep(-0.15, 0.35, r.y);
	vec3 pantul = mix(sekitar * 0.4, l * l * g_langit_skala * mix(0.35, 1.0, s), atas);
	float kilap = pow(clamp(dot(r, g_arah), 0.0, 1.0), 90.0) * 6.0 * s;
	ALBEDO = akhir(dasar * (sekitar + g_matahari * clamp(dot(n, g_arah), 0.0, 1.0) * s) + (pantul + g_matahari * kilap) * f * mix(0.35, 1.0, bercat), -VERTEX.z);
}
