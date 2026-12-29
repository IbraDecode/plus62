// Benda halus: warna dan cahaya sudah menyatu di titik.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "umum.gdshaderinc"
uniform sampler2D tekstur : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;

void fragment() {
	ALBEDO = akhir(texture(tekstur, UV).rgb * COLOR.rgb * COLOR.rgb * 4.0, -VERTEX.z);
}
