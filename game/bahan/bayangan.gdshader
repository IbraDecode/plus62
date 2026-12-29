// Bayangan matahari: jala yang sama ditekan ke lantai searah sinar. Stensil mencegah bagian bertumpuk jadi lebih gelap.
shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
stencil_mode read, write, compare_not_equal, 1;
global uniform sampler2D g_sinar : filter_linear, repeat_disable;
global uniform vec3 g_arah;
global uniform float g_malam;
uniform float lantai = 0.0;
varying highp vec3 dunia;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	p -= g_arah * max(p.y - lantai, 0.0) / g_arah.y;
	p.y = lantai + 0.012;
	dunia = p;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
}

void fragment() {
	float s = textureLod(g_sinar, vec2((dunia.x - 4.0) / 108.0, 1.0 + dunia.z / 84.0), 0.0).r;
	if (s < 0.05) {
		discard;
	}
	ALBEDO = mix(vec3(1.0), vec3(0.22, 0.25, 0.31), s * (1.0 - 0.6 * g_malam));
}
