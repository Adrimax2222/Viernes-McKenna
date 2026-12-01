shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
// Mar de nubes de luz bajo el Ente
#include "res://shaders/common.gdshaderinc"
uniform float hue = 0.0;
uniform float glow = 1.0;
varying vec3 w_pos;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float a = 0.5, s = 0.0; for (int i = 0; i < 5; i++) { s += a * n(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; } return s; }

void vertex() { w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float T = TIME;
	vec2 p = w_pos.xz * 0.012;
	float d = length(w_pos.xz - vec2(0.0, -140.0));
	float c = fbm(p + vec2(T * 0.02, T * 0.035));
	float c2 = fbm(p * 2.5 - vec2(T * 0.05, 0.0));
	float dens = smoothstep(0.35, 0.75, c * 0.75 + c2 * 0.35);
	vec3 deep = vec3(0.05, 0.02, 0.12), lit = vec3(1.0, 0.78, 0.45) * 1.3, tint = pal(c * 0.4 + d * 0.0008, hue) * 0.6;
	float under = exp(-d * 0.006) * glow;
	vec3 col = mix(deep + tint * 0.3, lit * (0.35 + c2 * 0.5) + tint * 0.4, dens) + vec3(1.0, 0.85, 0.6) * under * (0.6 + dens);
	float fade = smoothstep(2200.0, 500.0, length(w_pos.xz)) * smoothstep(0.0, 120.0, length(w_pos.xz - CAMERA_POSITION_WORLD.xz));
	ALBEDO = pow(col, vec3(2.2));
	ALPHA = (0.55 + dens * 0.45) * fade;
}
