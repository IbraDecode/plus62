// Pendar lampu: papan kecil menghadap kamera, ditambahkan ke gambar. Satu perintah gambar untuk semua lampu.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
varying vec3 warna;

void vertex() {
	vec3 pusat = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	float jauh = max(-pusat.z, 0.1);
	float besar = INSTANCE_CUSTOM.a * (1.0 + jauh * 0.022);
	// Maju sedikit supaya tidak terpotong tiang atau plafon tempat lampu menempel.
	pusat *= 1.0 - min(0.25 / jauh, 0.5);
	pusat.xy += VERTEX.xy * besar;
	warna = INSTANCE_CUSTOM.rgb * exp(-jauh * 0.012);
	POSITION = PROJECTION_MATRIX * vec4(pusat, 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = clamp(1.0 - length(p), 0.0, 1.0);
	float inti = smoothstep(0.80, 0.93, a);
	ALBEDO = warna * (a * a * a * 0.55 + inti);
}
