shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, depth_prepass_alpha;
// Masa de hojas de plátano de sombra: bultos deformados con ruido, viento
// suave, huecos entre hojas y color que varía. Se vuelve translúcida cuando
// tapa al jugador: INSTANCE_CUSTOM.a = opacidad, .g = semilla.
// (depth_prepass_alpha: lo opaco se ordena bien aunque el material sea transparente)

uniform vec3 leaf_dark : source_color = vec3(0.10, 0.16, 0.06);
uniform vec3 leaf_light : source_color = vec3(0.42, 0.50, 0.16);
uniform vec3 leaf_dry : source_color = vec3(0.62, 0.46, 0.14);
uniform float wind = 1.0;

varying float v_alpha;
varying float v_seed;
varying vec3 v_local;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float noise3(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1,0,0)), f.x), mix(hash3(i + vec3(0,1,0)), hash3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0,0,1)), hash3(i + vec3(1,0,1)), f.x), mix(hash3(i + vec3(0,1,1)), hash3(i + vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	v_alpha = INSTANCE_CUSTOM.a;
	v_seed = INSTANCE_CUSTOM.g;
	vec3 n = NORMAL;
	float lump = noise3(VERTEX * 2.6 + v_seed * 13.0) * 0.55 + noise3(VERTEX * 6.0 + 3.0) * 0.22;
	VERTEX += n * (lump - 0.3) * 0.6;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 1.3 + wp.x * 0.7 + wp.z * 0.4) * 0.5 + sin(TIME * 2.9 + wp.y * 2.0) * 0.25;
	VERTEX.x += sway * 0.05 * wind * (VERTEX.y + 0.85);
	VERTEX.z += sway * 0.03 * wind * (VERTEX.y + 0.85);
	v_local = VERTEX;
}

void fragment() {
	float leaf = noise3(v_local * 9.0 + v_seed * 7.0);
	float big = noise3(v_local * 2.2 + v_seed * 3.0);
	// huecos entre las hojas en el borde de la copa
	if (leaf < 0.18 && big < 0.45) {
		discard;
	}
	vec3 col = mix(leaf_dark, leaf_light, smoothstep(0.2, 0.85, leaf));
	col = mix(col, leaf_dry, smoothstep(0.62, 0.9, big) * 0.6);
	ALBEDO = col;
	EMISSION = col * 0.06;
	ALPHA = v_alpha;
	ROUGHNESS = 0.9;
	AO = mix(0.55, 1.0, smoothstep(-0.6, 0.7, v_local.y));
	BACKLIGHT = vec3(0.35, 0.4, 0.12);
	// normal ruidosa para que la luz de las farolas "salpique" las hojas
	vec3 bump = vec3(noise3(v_local * 14.0) - 0.5, noise3(v_local * 14.0 + 5.0) - 0.5, 0.0);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(bump, 0.0)).xyz * 0.9);
}
