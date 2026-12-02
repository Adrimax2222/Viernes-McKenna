shader_type canvas_item;
// Fondo de Opciones: psicodélico en negros y grises, con formas y mandalas.
// Cada apartado tiene su dibujo (y se funde de uno a otro):
//   0 general: mandala caleidoscópico   1 gráficos: rejilla de píxeles y prismas
//   2 audio: ondas de sonido            3 juego: espiral de letras/bloques
//   4 controles: teclas que giran       5 guardar: túnel de anillos
// beat: latido (cuando cambias de opción).
uniform float mode_a = 0.0;
uniform float mode_b = 0.0;
uniform float k = 0.0;
uniform float beat = 0.0;
uniform float aspect = 1.7778;
uniform float fade = 1.0;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n(p); p *= 2.05; a *= 0.5; } return s; }
mat2 rot(float a) { return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))); }

float pat(float m, vec2 p, float t) {
	float r = length(p), a = atan(p.y, p.x);
	if (m < 0.5) {
		// mandala caleidoscópico de 12 brazos
		float seg = 6.2831 / 12.0;
		float aa = abs(mod(a + t * 0.05, seg) - seg * 0.5);
		vec2 q = vec2(cos(aa), sin(aa)) * r;
		float v = fbm(q * 4.0 + t * 0.1) + 0.5 * sin(r * 22.0 - t * 0.6);
		return 0.5 + 0.5 * sin(v * 6.0 + r * 6.0);
	} else if (m < 1.5) {
		// gráficos: píxeles que se agrupan en prismas
		vec2 g = floor(p * 26.0) / 26.0;
		float v = fbm(g * 3.0 + t * 0.08);
		float px = step(0.08, fract(p.x * 26.0)) * step(0.08, fract(p.y * 26.0));
		float tri = abs(fract((p.x * 0.866 + p.y * 0.5) * 4.0 + t * 0.05) - 0.5);
		return clamp(v * 1.2 * px + (0.5 - tri) * 0.4, 0.0, 1.0);
	} else if (m < 2.5) {
		// audio: ondas sonoras apiladas y anillos de altavoz
		float v = 0.0;
		for (int i = 0; i < 7; i++) {
			float fi = float(i);
			float y = p.y + 0.4 - fi * 0.13;
			float w = sin(p.x * (6.0 + fi * 2.0) + t * (1.0 + fi * 0.3)) * 0.04 * (1.0 + sin(t + fi));
			v += smoothstep(0.012, 0.0, abs(y - w));
		}
		v += 0.3 * smoothstep(0.02, 0.0, abs(sin(r * 30.0 - t * 2.0))) * smoothstep(0.9, 0.2, r);
		return clamp(v, 0.0, 1.0);
	} else if (m < 3.5) {
		// juego: espiral de bloques (como líneas de texto que se enrollan)
		float s = fract((a / 6.2831) * 3.0 + log(r + 0.001) * 1.5 - t * 0.05);
		float lines = step(0.5, fract(s * 9.0)) * step(0.3, h(floor(vec2(s * 9.0, r * 40.0))));
		return lines * smoothstep(0.02, 0.2, r);
	} else if (m < 4.5) {
		// controles: rejilla de teclas que giran
		vec2 g = fract(p * 5.0) - 0.5;
		vec2 id = floor(p * 5.0);
		g = rot(t * 0.2 + h(id) * 6.0) * g;
		float key = smoothstep(0.03, 0.0, abs(max(abs(g.x), abs(g.y)) - 0.32));
		key += 0.4 * smoothstep(0.02, 0.0, abs(max(abs(g.x), abs(g.y)) - 0.22));
		return key;
	}
	// guardar: túnel de anillos que avanza
	float z = 0.25 / (r + 0.05);
	float ring = smoothstep(0.08, 0.0, abs(fract(z + t * 0.3) - 0.5) - 0.25);
	return ring * 0.8 + 0.2 * fbm(vec2(a * 2.0, z));
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float t = TIME;
	float b = beat;
	p /= 1.0 + b * 0.04;
	float v = mix(pat(mode_a, p, t), pat(mode_b, p, t), k);
	// remolino suave de fondo para que nunca quede plano
	float sw = fbm(p * 2.0 + vec2(t * 0.03, -t * 0.02));
	float g = clamp(v * 0.75 + sw * 0.35, 0.0, 1.0);
	vec3 col = vec3(g * g * 0.85 + 0.03);
	col *= 1.0 + b * 0.35;
	col *= 1.0 - dot(UV - 0.5, UV - 0.5) * 0.9;
	COLOR = vec4(col * fade, 1.0);
}
