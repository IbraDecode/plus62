// Daun: seperti titik, dengan tepi terpotong.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
#include "umum.gdshaderinc"
uniform sampler2D tekstur : source_color, filter_linear_mipmap, repeat_disable;
uniform float skala = 4.0;

void fragment() {
	vec4 t = texture(tekstur, UV);
	if (t.a < 0.42) {
		discard;
	}
	ALBEDO = akhir(t.rgb * COLOR.rgb * COLOR.rgb * skala, -VERTEX.z);
}
