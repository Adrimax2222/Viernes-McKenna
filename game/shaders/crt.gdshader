shader_type spatial;
render_mode unshaded, cull_disabled;
// Pantalla de monitor CRT: curvatura, líneas de barrido, brillo de fósforo y
// parpadeo. mode 0: salvapantallas de tuberías 3D (procedural)
//              mode 1: la imagen de "term" (terminal verde del Ente)
//              mode 2: nieve / interferencia (cuando se cuelga)
uniform int mode = 0;
uniform sampler2D term : source_color, filter_linear;
uniform float glitch = 0.0;
uniform float seed = 0.0;
uniform float bright = 1.0;

float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

vec3 pipes(vec2 uv, float t) {
	vec3 c = vec3(0.0, 0.0, 0.02);
	for (int i = 0; i < 5; i++) {
		float fi = float(i) + seed * 3.0;
		vec2 g = floor(uv * vec2(8.0, 6.0));
		float sp = 0.6 + h(vec2(fi, 1.0)) * 0.8;
		float grow = fract(t * 0.05 * sp + h(vec2(fi, 2.0)));
		// tramos en L que van creciendo
		float y0 = floor(h(vec2(fi, 3.0)) * 6.0) / 6.0 + 0.08;
		float x1 = h(vec2(fi, 4.0)) * 0.8 + 0.1;
		float w = 0.018;
		float hz = step(abs(uv.y - y0), w) * step(uv.x, min(grow * 1.6, x1));
		float vt = step(abs(uv.x - x1), w) * step(y0, uv.y) * step(uv.y, y0 + max(0.0, grow * 1.6 - x1));
		vec3 col = 0.5 + 0.5 * cos(6.2831 * (h(vec2(fi, 5.0)) + vec3(0.0, 0.33, 0.67)));
		float shade = 0.6 + 0.4 * (1.0 - abs(uv.y - y0) / w);
		c = max(c, col * (hz + vt) * shade);
	}
	return c;
}

void fragment() {
	vec2 uv = UV;
	// curvatura del tubo
	vec2 cc = uv * 2.0 - 1.0;
	cc *= 1.0 + dot(cc, cc) * 0.06;
	uv = cc * 0.5 + 0.5;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	float t = TIME;
	if (glitch > 0.0) {
		uv.x += (h(vec2(floor(uv.y * 40.0), floor(t * 20.0))) - 0.5) * glitch * 0.15;
	}
	vec3 c;
	if (mode == 1) {
		c = texture(term, uv).rgb * vec3(0.35, 1.0, 0.45) * 1.6;
		c += vec3(0.0, 0.05, 0.01);
	} else if (mode == 2) {
		c = vec3(h(uv * 300.0 + t * 37.0)) * 0.8;
	} else {
		c = pipes(uv, t + seed * 40.0);
	}
	// líneas de barrido y viñeta del tubo
	c *= 0.75 + 0.25 * sin(uv.y * 380.0);
	c *= 1.0 - dot(cc, cc) * 0.25;
	c *= 0.96 + 0.04 * sin(t * 60.0);
	c = mix(c, vec3(h(uv * 200.0 + t)), glitch * 0.35);
	ALBEDO = c * inside * bright;
	EMISSION = c * inside * bright * 0.8;
}
