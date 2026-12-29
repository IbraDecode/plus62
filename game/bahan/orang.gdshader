shader_type spatial;
#include "gerak.gdshaderinc"
uniform sampler2D tekstur : source_color, filter_linear_mipmap, repeat_disable;

void fragment() {
	vec4 t = texture(tekstur, UV);
	if (t.a < 0.4) {
		discard;
	}
	vec3 n = normalize(normal_dunia);
	float kena = clamp(dot(n, g_arah) * 1.08 - 0.02, 0.0, 1.0);
	// Sedikit kemerahan di batas terang supaya kulit tidak seperti plastik.
	vec3 lembut = vec3(kena) + vec3(0.05, 0.015, 0.008) * (1.0 - abs(dot(n, g_arah)));
	ALBEDO = akhir(t.rgb * (sekitar + g_matahari * lembut * sinar(dunia)), -VERTEX.z);
}
