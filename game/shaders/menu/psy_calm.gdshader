shader_type canvas_item;
// Menú de inicio 1: fondo psicodélico tranquilo. Formas que fluyen despacio,
// SIN centro (nada de mandalas ni círculos concéntricos), y como mucho 2-3
// colores a la vez. La paleta cambia cada 7 segundos con un fundido suave.
uniform vec3 a0 : source_color = vec3(0.10, 0.05, 0.25);
uniform vec3 a1 : source_color = vec3(0.55, 0.15, 0.55);
uniform vec3 a2 : source_color = vec3(0.95, 0.55, 0.25);
uniform vec3 b0 : source_color = vec3(0.02, 0.15, 0.20);
uniform vec3 b1 : source_color = vec3(0.10, 0.55, 0.55);
uniform vec3 b2 : source_color = vec3(0.85, 0.90, 0.55);
uniform float mixk = 0.0;     // 0 = paleta a, 1 = paleta b (lo anima el script)
uniform float aspect = 1.7778;
uniform float fade = 1.0;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	float s = 0.0, a = 0.5;
	mat2 r = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < 6; i++) { s += a * n(p); p = r * p * 2.02 + 3.1; a *= 0.5; }
	return s;
}

void fragment() {
	vec2 p = vec2(UV.x * aspect, UV.y) * 2.2;
	float t = TIME * 0.035;
	// doble deformación del dominio: formas orgánicas que se doblan sin centro
	vec2 q = vec2(fbm(p + vec2(0.0, t)), fbm(p + vec2(5.2, 1.3 - t)));
	vec2 r = vec2(fbm(p + 3.0 * q + vec2(1.7 + t * 0.7, 9.2)), fbm(p + 3.0 * q + vec2(8.3, 2.8 - t * 0.6)));
	float f = fbm(p + 2.5 * r);
	// bandas suaves (tipo marmolado) sobre la forma
	float bands = 0.5 + 0.5 * sin(f * 9.0 + length(r) * 4.0 + TIME * 0.12);
	vec3 c0 = mix(a0, b0, mixk), c1 = mix(a1, b1, mixk), c2 = mix(a2, b2, mixk);
	vec3 col = mix(c0, c1, smoothstep(0.25, 0.75, f));
	col = mix(col, c2, smoothstep(0.55, 0.95, bands * f * 1.4) * 0.65);
	col *= 0.8 + 0.25 * r.x;
	// viñeta muy suave en los bordes (no crea centro)
	vec2 e = UV - 0.5;
	col *= 1.0 - dot(e, e) * 0.5;
	COLOR = vec4(col * fade, 1.0);
}
