shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Superficies de los decorados nuevos (misión 2) sin texturas: el dibujo se
// calcula en coordenadas del mundo (triplanar), así una caja ya parece
// azulejo, linóleo, madera, moqueta de autobús, pizarra o metal.
// pattern: 0 liso con suciedad · 1 azulejo · 2 linóleo moteado · 3 madera
//          4 moqueta de bus · 5 pizarra · 6 metal cepillado · 7 baldosa de terrazo
//          8 ladrillo · 9 hierba/tierra

uniform int pattern = 0;
uniform vec3 color_a : source_color = vec3(0.8);
uniform vec3 color_b : source_color = vec3(0.5);
uniform vec3 color_c : source_color = vec3(0.2);
uniform float scale = 1.0;
uniform float grime = 0.35;
uniform float rough = 0.8;
uniform float metal = 0.0;
uniform float bump = 0.6;
uniform float wet = 0.0;

varying vec3 wpos;
varying vec3 wnrm;

float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n2(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n2(p); p *= 2.03; a *= 0.5; } return s; }

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// devuelve color en .rgb y "altura" en .a para el relieve
vec4 surf(vec2 p, float facing_up) {
	p *= scale;
	vec3 c = color_a;
	float h = 0.5;
	if (pattern == 1 || pattern == 7) {
		// azulejo / terrazo: juntas y piezas con un tono distinto cada una
		vec2 cell = floor(p * (pattern == 1 ? 4.0 : 2.0));
		vec2 f = fract(p * (pattern == 1 ? 4.0 : 2.0));
		float joint = step(0.04, f.x) * step(0.04, f.y);
		float tone = h21(cell) * 0.18;
		c = mix(color_b, color_a * (0.92 + tone), joint);
		if (pattern == 7) {
			float chips = step(0.86, n2(p * 38.0)) * 0.5 + step(0.9, n2(p * 61.0 + 3.0)) * 0.5;
			c = mix(c, color_c, chips * joint);
		}
		h = joint * 0.7;
	} else if (pattern == 2) {
		float sp = step(0.78, n2(p * 55.0)) * 0.6 + step(0.85, n2(p * 90.0 + 7.0)) * 0.4;
		c = mix(color_a, color_b, sp);
		c *= 0.94 + fbm(p * 3.0) * 0.12;
		h = 0.5 + sp * 0.1;
	} else if (pattern == 3) {
		float g = fbm(vec2(p.x * 1.2, p.y * 14.0));
		float rings = sin((p.y + g * 0.8) * 40.0) * 0.5 + 0.5;
		c = mix(color_a, color_b, rings * 0.55 + g * 0.3);
		// tablones
		float plank = step(0.03, fract(p.x * 1.5));
		c *= mix(0.55, 1.0, plank);
		h = rings * 0.4 + plank * 0.5;
	} else if (pattern == 4) {
		// moqueta de asientos de bus: dibujo geométrico de los 90
		vec2 q = p * 6.0;
		float zig = abs(fract(q.x + floor(q.y) * 0.5) - 0.5) * 2.0;
		float band = step(0.5, fract(q.y * 0.5 + zig * 0.35));
		float dots = step(0.82, n2(q * 3.7));
		c = mix(color_a, color_b, band);
		c = mix(c, color_c, dots);
		c *= 0.85 + n2(p * 120.0) * 0.3;
		h = 0.5 + n2(p * 120.0) * 0.3;
	} else if (pattern == 5) {
		// pizarra con restos de tiza borrada
		float chalk = fbm(p * 2.5) * smoothstep(0.45, 0.8, fbm(p * 0.7 + 4.0));
		c = mix(color_a, color_b, chalk * 0.6);
		h = 0.5;
	} else if (pattern == 6) {
		float br = n2(vec2(p.x * 2.0, p.y * 300.0));
		c = color_a * (0.85 + br * 0.25);
		h = br * 0.3;
	} else if (pattern == 8) {
		vec2 q = vec2(p.x * 4.0, p.y * 8.0);
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 f = fract(q);
		float joint = step(0.06, f.x) * step(0.1, f.y);
		c = mix(color_b, color_a * (0.8 + h21(floor(q)) * 0.35), joint);
		h = joint * 0.8 + n2(p * 40.0) * 0.2;
	} else if (pattern == 9) {
		float g = fbm(p * 1.5);
		float blades = n2(p * 80.0);
		c = mix(color_b, color_a, smoothstep(0.35, 0.65, g));
		c *= 0.75 + blades * 0.45;
		c = mix(c, color_c, smoothstep(0.62, 0.8, fbm(p * 0.6 + 9.0)) * 0.8);
		h = blades * 0.6 + g * 0.4;
	} else {
		c = color_a * (0.9 + fbm(p * 4.0) * 0.2);
		h = fbm(p * 6.0);
	}
	return vec4(c, h);
}

void fragment() {
	vec3 n = abs(wnrm);
	vec3 w = pow(n, vec3(4.0)); w /= (w.x + w.y + w.z);
	vec4 sx = surf(wpos.zy, 0.0);
	vec4 sy = surf(wpos.xz, 1.0);
	vec4 sz = surf(wpos.xy, 0.0);
	vec4 s = sx * w.x + sy * w.y + sz * w.z;
	// suciedad: más abajo, en las esquinas y en manchas grandes
	float dirt = fbm(wpos.xz * 0.8 + wpos.y * 0.5) * 0.7 + (1.0 - smoothstep(0.0, 0.6, wpos.y)) * 0.3;
	vec3 col = s.rgb * mix(1.0, 0.55 + 0.45 * (1.0 - dirt), grime);
	ALBEDO = col;
	ROUGHNESS = clamp(rough - wet * 0.6 + (s.a - 0.5) * 0.15, 0.04, 1.0);
	METALLIC = metal;
	// relieve a partir de la "altura" del dibujo
	vec3 dx = dFdx(wpos), dy = dFdy(wpos);
	float hx = dFdx(s.a), hy = dFdy(s.a);
	vec3 r1 = cross(dy, wnrm), r2 = cross(wnrm, dx);
	float det = dot(dx, r1);
	vec3 grad = sign(det) * (hx * r1 + hy * r2);
	vec3 nw = normalize(abs(det) * wnrm - grad * bump * 0.05);
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
}
