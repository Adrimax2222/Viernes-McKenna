shader_type spatial;
render_mode unshaded, cull_disabled;
// Pluma de las alas: forma recortada, barbas, raquis y un ojo cerca de la punta
#include "res://shaders/common.gdshaderinc"
uniform float hue = 0.0;
uniform float glow = 1.0;
varying vec2 seed;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	seed = fract(sin(vec2(dot(o, vec3(12.9, 78.2, 37.7)), dot(o, vec3(39.3, 11.1, 83.4)))) * 43758.5);
}

void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	vec2 p = uv - vec2(0.5, 0.0);
	float half_w = 0.5 * sin(3.14159 * pow(uv.y, 0.8)) * (1.0 - 0.25 * uv.y);
	if (abs(p.x) > half_w) discard;
	float edge = abs(p.x) / max(half_w, 0.001);
	vec3 c = mix(vec3(0.05, 0.02, 0.12), pal(uv.y * 0.6 + seed.x, hue) * 0.9, uv.y);
	c *= 0.7 + 0.3 * sin(edge * 40.0 + uv.y * 10.0);
	c += vec3(1.0, 0.85, 0.5) * smoothstep(0.02, 0.0, abs(p.x)) * 0.8;
	vec2 e = vec2(p.x / max(half_w, 0.001), (uv.y - 0.78) * 5.0);
	float r = length(e);
	c = mix(c, vec3(1.0, 0.78, 0.25) * 1.2, smoothstep(0.62, 0.55, r));
	c = mix(c, pal(0.55 + seed.y, hue) * 1.3, smoothstep(0.45, 0.4, r));
	c = mix(c, vec3(0.02, 0.0, 0.08), smoothstep(0.22, 0.18, r));
	c += vec3(1.0) * smoothstep(0.08, 0.0, length(e - vec2(-0.08, 0.08))) * 1.5;
	c *= 1.0 + glow * 0.6 * smoothstep(0.5, 1.0, uv.y);
	c *= smoothstep(1.0, 0.75, edge) * 0.4 + 0.6;
	ALBEDO = pow(c, vec3(2.2));
}
