shader_type canvas_item;
// Post-proceso de toda la pantalla: aberración cromática, distorsión (warp),
// viñeta, grano y tinte. Igual que el compositor de la versión web.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float aberr = 0.0012;
uniform float vignette = 0.45;
uniform float grain = 0.04;
uniform float warp = 0.0;
uniform vec3 tint = vec3(1.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	if (warp > 0.0) {
		uv += vec2(sin(uv.y * 9.0 + TIME * 1.7), cos(uv.x * 7.0 + TIME * 1.3)) * 0.006 * warp;
		uv += c * dot(c, c) * 0.08 * warp;
	}
	float a = aberr * (0.4 + length(c) * 1.6);
	vec2 dir = normalize(c + 1e-5);
	vec3 col;
	col.r = texture(screen_tex, uv + dir * a).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - dir * a).b;
	col *= tint;
	col *= mix(1.0, smoothstep(0.85, 0.2, length(c * vec2(1.0, 0.8))), vignette);
	col += (hash(uv * 900.0 + fract(TIME) * 37.0) - 0.5) * grain;
	COLOR = vec4(col, 1.0);
}
