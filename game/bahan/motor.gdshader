// Motor: warna di titik, CUSTOM tidak dipakai. Akar warna disimpan supaya bagian gelap tetap halus.
shader_type spatial;
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.38;
	METALLIC = 0.1;
	SPECULAR = 0.6;
}
