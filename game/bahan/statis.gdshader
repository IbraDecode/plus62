// Bangunan: tekstur x warna titik x cahaya panggang.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "umum.gdshaderinc"
uniform sampler2D tekstur : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D cahaya : filter_linear_mipmap, repeat_disable;

void fragment() {
	vec3 c = ambil_cahaya(cahaya, UV2);
	ALBEDO = akhir(texture(tekstur, UV).rgb * COLOR.rgb * COLOR.rgb * c * c * (3.2 * 2.2), -VERTEX.z);
}
