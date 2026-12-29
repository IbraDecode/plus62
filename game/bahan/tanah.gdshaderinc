// Tanah: seperti bangunan, ditambah genangan yang memantulkan langit.
render_mode unshaded, fog_disabled, shadows_disabled;
#include "umum.gdshaderinc"
uniform sampler2D tekstur : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D cahaya : filter_linear_mipmap, repeat_disable;
uniform sampler2D basah : filter_linear_mipmap, repeat_disable;
global uniform sampler2D g_langit : filter_linear_mipmap, repeat_enable;
global uniform float g_langit_skala;
global uniform float g_malam;
uniform highp vec4 lampu[6]; // lampu terdekat: letak dan terang
global uniform highp sampler2D g_tinggi : filter_linear, repeat_disable;
varying highp vec3 dunia;

void vertex() {
	dunia = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 langit(vec3 d, float lod) {
	vec3 c = textureLod(g_langit, vec2(0.5 + atan(d.x, -d.z) * 0.15915494, acos(clamp(d.y, -1.0, 1.0)) * 0.31830989), lod).rgb;
	return c * c * g_langit_skala;
}

// Pantulan lampu di jalan basah: memanjang ke arah mata, seperti aslinya.
vec3 pantul_lampu(vec3 p, vec3 r) {
	float jumlah = 0.0;
	for (int i = 0; i < 6; i++) {
		vec3 l = lampu[i].xyz - p;
		l /= max(length(l), 0.1);
		float samping = l.x * r.z - l.z * r.x;
		float naik = l.y - r.y;
		jumlah += step(0.0, dot(l.xz, r.xz)) * lampu[i].w * exp(-samping * samping * 420.0 - naik * naik * 34.0);
	}
	return vec3(1.0, 0.68, 0.36) * jumlah;
}

// 1 = langit terlihat, 0 = tertutup bangunan. Peta: x -40..160, z -100..16 (baris pertama selatan).
float terbuka(vec3 p, vec3 d) {
	float hasil = 1.0;
	float t = 0.35;
	for (int i = 0; i < LANGKAH; i++) {
		vec3 q = p + d * t;
		float h = textureLod(g_tinggi, vec2((q.x + 40.0) / 200.0, (16.0 - q.z) / 116.0), 0.0).r;
		hasil = min(hasil, clamp((q.y - h) / (0.08 * t) + 0.5, 0.0, 1.0));
		t *= LONCAT;
	}
	return hasil;
}

void fragment() {
	vec3 c = ambil_cahaya(cahaya, UV2);
	float b = texture(basah, UV2).r;
	vec3 t = texture(tekstur, UV).rgb;
	vec3 cahayanya = c * c * 2.2;
	vec3 warna = t * COLOR.rgb * COLOR.rgb * 3.2 * mix(1.0, 0.55, b) * cahayanya;
	if (b > 0.04) {
		vec3 pandang = normalize(dunia - CAMERA_POSITION_WORLD);
		float riak = (t.g - 0.3) * 0.10 * (1.0 - b);
		vec3 r = normalize(vec3(pandang.x + riak, max(-pandang.y, 0.015), pandang.z + riak));
		float f = 0.02 + 0.98 * pow(1.0 - r.y, 5.0);
		vec3 pantul = mix(cahayanya * 0.35, langit(r, mix(3.0, 0.0, b)), terbuka(dunia, r));
		warna = mix(warna, pantul, f * smoothstep(0.04, 0.85, b));
		if (g_malam > 0.5) {
			warna += pantul_lampu(dunia, r) * (0.05 + f) * smoothstep(0.04, 0.7, b);
		}
	}
	ALBEDO = akhir(warna, -VERTEX.z);
}
