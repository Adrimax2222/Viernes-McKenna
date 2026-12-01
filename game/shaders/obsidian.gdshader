shader_type spatial;
render_mode unshaded, cull_back;
// Piel del Ente: obsidiana con brillo iridiscente en los bordes y filigrana dorada que late
#include "res://shaders/common.gdshaderinc"
uniform float hue = 0.0;
uniform float glow = 1.0;
uniform float scale = 1.0;
uniform float rim = 1.0;
varying vec3 w_pos;
varying vec3 w_nrm;
varying vec3 o_pos;

void vertex() {
	o_pos = VERTEX;
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - w_pos);
	vec3 n = normalize(w_nrm);
	float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.2);
	vec3 o = o_pos * scale;
	float T = TIME;
	float f = sin(o.x * 2.1 + sin(o.y * 1.7 + T * 0.3) * 1.5) * sin(o.y * 2.3 + cos(o.z * 1.9) * 1.5) + 0.4 * sin(o.z * 3.1 + o.x);
	float lines = smoothstep(0.08, 0.0, abs(f));
	float pulse = 0.5 + 0.5 * sin(o.y * 0.9 - T * 2.2);
	vec3 base = vec3(0.025, 0.015, 0.05) + vec3(0.06, 0.04, 0.1) * max(dot(n, normalize(vec3(0.3, 0.8, 0.5))), 0.0);
	vec3 irid = pal(fres * 0.7 + o.y * 0.02 + T * 0.03, hue);
	vec3 gold = vec3(1.0, 0.72, 0.28);
	vec3 c = base + irid * fres * 1.6 * rim + gold * lines * (0.35 + pulse * 0.9) * glow;
	ALBEDO = pow(c, vec3(2.2));
}
