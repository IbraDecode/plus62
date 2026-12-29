// Gelap lembut tepat di bawah kaki dan roda.
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, fog_disabled, shadows_disabled;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = clamp(1.0 - dot(p, p), 0.0, 1.0);
	ALBEDO = vec3(1.0 - 0.55 * a * a);
}
