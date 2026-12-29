// Sorot lampu depan motor di jalan: bidang tipis yang ditambahkan ke gambar, tanpa lampu sungguhan.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;

void fragment() {
	// UV.x 0 di roda depan sampai 1 di ujung sorot; UV.y melebar ke samping.
	float x = UV.x;
	float y = (UV.y * 2.0 - 1.0) / (0.16 + 0.84 * x);
	float tepi = clamp(1.0 - y * y, 0.0, 1.0);
	float panjang = smoothstep(0.0, 0.16, x) * (1.0 - x) * (1.0 - x);
	ALBEDO = vec3(1.0, 0.90, 0.70) * tepi * tepi * panjang * 0.75;
}
