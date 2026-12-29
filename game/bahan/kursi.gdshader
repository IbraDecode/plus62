shader_type spatial;
#include "gerak.gdshaderinc"

void fragment() {
	vec3 n = normalize(normal_dunia) * (FRONT_FACING ? 1.0 : -1.0);
	ALBEDO = akhir(vec3(0.50, 0.13, 0.10) * (sekitar + g_matahari * clamp(dot(n, g_arah), 0.0, 1.0) * sinar(dunia)), -VERTEX.z);
}
