shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// Halo de geometría sagrada detrás de la cabeza del Ente (plano de 200 x 200)
#include "res://shaders/common.gdshaderinc"
uniform float hue = 0.0;
uniform float power = 1.0;
varying vec2 vp;

float ring(float r, float R, float w) { return smoothstep(w, 0.0, abs(r - R)); }

void vertex() { vp = VERTEX.xy; }

void fragment() {
	float T = TIME;
	float r = length(vp), a = atan(vp.y, vp.x);
	float rays = pow(0.5 + 0.5 * sin(a * 48.0 + T * 0.4), 8.0) * 0.6 + pow(0.5 + 0.5 * sin(a * 12.0 - T * 0.2), 14.0);
	rays *= smoothstep(98.0, 20.0, r) * smoothstep(12.0, 20.0, r);
	float g = ring(r, 22.0, 0.35) + ring(r, 30.0, 0.25) + ring(r, 58.0, 0.3) + ring(r, 86.0, 0.4) * 0.8;
	vec2 q = rot2(T * 0.02) * vp;
	for (int i = 0; i < 12; i++) {
		float an = float(i) * 0.5236;
		vec2 cc = vec2(cos(an), sin(an)) * 30.0;
		g += ring(length(q - cc), 30.0, 0.22) * 0.55 * smoothstep(90.0, 40.0, r);
	}
	float ticks = step(0.92, fract(a / 6.28318 * 96.0 + T * 0.01)) * ring(r, 72.0, 2.5);
	vec3 gold = vec3(1.0, 0.8, 0.45);
	vec3 c = (pal(r * 0.015 + T * 0.02, hue) * 0.6 + gold) * rays * 0.4 + gold * (g * 0.9 + ticks * 0.8) * (0.8 + 0.2 * sin(T * 1.5 - r * 0.1));
	c += vec3(1.0, 0.75, 0.5) * exp(-r * 0.045) * 0.45;
	ALBEDO = pow(max(c * power, 0.0), vec3(2.2));
}
