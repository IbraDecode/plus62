// Langit siap tampil: gambar sudah melewati tabel warna. Selalu mengikuti kamera dan digambar di paling jauh.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D tekstur : source_color, filter_linear, repeat_enable;
varying vec3 arah;

void vertex() {
	arah = VERTEX;
	POSITION = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * VERTEX, 1.0);
}

void fragment() {
	vec3 d = normalize(arah);
	// Gambar memuat 576 dari 1024 baris (langit dan sedikit di bawah cakrawala).
	ALBEDO = textureLod(tekstur, vec2(0.5 + atan(d.x, -d.z) * 0.15915494, min(acos(clamp(d.y, -1.0, 1.0)) * 0.31830989 * 1.7777778, 0.998)), 0.0).rgb;
}
