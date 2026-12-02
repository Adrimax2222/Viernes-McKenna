shader_type canvas_item;
// Menú de inicio 2: tumbado en el monte mirando el cielo de noche.
// Estrellas en varias capas que titilan, vía láctea, nubes que pasan, ramas de
// árboles enmarcando los bordes y un toque psicodélico: todo respira a ~60 bpm.
// tint: color del botón elegido (las estrellas lo cogen un poco).
// zoom/beat: para "Salir" (zoom dramático y latido a 180 bpm).
// open: 0 ojos cerrados, 1 abiertos (párpados que se abren al despertar).
// look: desplazamiento de la mirada (para "Continuar": mirar hacia las manos).
uniform vec3 tint : source_color = vec3(0.5, 0.75, 1.0);
uniform float tint_k = 0.25;
uniform float zoom = 1.0;
uniform float beat = 0.0;
uniform float breathe = 1.0;
uniform float open = 1.0;
uniform vec2 look = vec2(0.0);
uniform float aspect = 1.7778;
uniform float red = 0.0;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 h2(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n(p); p *= 2.03; a *= 0.5; } return s; }

vec3 stars(vec2 p, float scale, float t, float bright) {
	vec2 g = p * scale;
	vec2 id = floor(g);
	vec2 f = fract(g);
	vec2 o = h2(id);
	float d = length(f - o);
	float rnd = h(id + 7.0);
	float tw = 0.6 + 0.4 * sin(t * (1.0 + rnd * 3.0) + rnd * 30.0);
	float s = smoothstep(0.06 * bright, 0.0, d) * step(0.55, rnd) * tw;
	float halo = exp(-d * 18.0) * step(0.93, rnd) * tw * 0.6;
	vec3 col = mix(vec3(0.8, 0.85, 1.0), vec3(1.0, 0.85, 0.7), h(id + 3.0));
	return col * (s + halo);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	// respiración: el mundo se acerca y aleja un pelo (60 bpm) + latido de "Salir"
	float br = sin(t * 6.2831 * 1.0) * 0.006 * breathe;
	float hb = beat * pow(max(0.0, sin(t * 6.2831 * 3.0)), 8.0) * 0.02;
	vec2 c = (uv - 0.5) / (zoom * (1.0 + br + hb)) + 0.5 + look;
	vec2 p = vec2(c.x * aspect, c.y);
	// cielo: degradado azul noche, más claro cerca del horizonte de copas
	vec3 sky = mix(vec3(0.01, 0.015, 0.05), vec3(0.04, 0.06, 0.14), smoothstep(0.0, 1.0, c.y));
	// vía láctea en diagonal
	float band = exp(-pow((c.y - 0.35 - (c.x - 0.5) * 0.6) * 3.2, 2.0));
	float dust = fbm(p * 3.0 + vec2(t * 0.002, 0.0));
	sky += vec3(0.18, 0.14, 0.28) * band * dust * 1.2;
	sky -= vec3(0.05) * band * smoothstep(0.55, 0.8, fbm(p * 6.0 + 4.0));
	// estrellas: tres capas
	vec3 st = stars(p, 60.0, t, 1.0) + stars(p + 3.1, 120.0, t * 1.3, 0.8) * 0.8 + stars(p + 7.7, 25.0, t * 0.7, 1.5) * 1.3;
	st *= 1.0 + band * 1.5;
	st = mix(st, st * mix(vec3(1.0), tint * 1.6, tint_k), 1.0);
	st = mix(st, st * vec3(1.6, 0.35, 0.3), red);
	vec3 col = sky + st;
	// toque psicodélico casi imperceptible: el cielo cambia de matiz despacio
	col += 0.025 * (0.5 + 0.5 * cos(6.2831 * (fbm(p * 1.3 + t * 0.03) + vec3(0.0, 0.33, 0.67)))) * breathe;
	col = mix(col, col * mix(vec3(1.0), tint, 0.35), tint_k * 0.5);
	// nubes que pasan
	float cl = fbm(p * 1.4 + vec2(t * 0.012, t * 0.004));
	cl = smoothstep(0.55, 0.85, cl) * 0.55;
	col = mix(col, vec3(0.08, 0.09, 0.14) + st * 0.1, cl);
	// ramas de los árboles en los bordes (siluetas que se mecen)
	vec2 e = c - 0.5;
	float edge = length(e * vec2(1.0, 1.25));
	float sway = sin(t * 0.6 + c.y * 3.0) * 0.008 + sin(t * 1.7) * 0.003;
	float leaves = fbm((c + vec2(sway, 0.0)) * vec2(9.0, 9.0)) * 0.6 + fbm((c + sway) * 22.0) * 0.4;
	float canopy = smoothstep(0.62, 0.5, edge + (leaves - 0.5) * 0.32);
	col = mix(vec3(0.004, 0.006, 0.012), col, canopy);
	// párpados: al despertar se abre una elipse
	float lid = smoothstep(0.0, 0.03, open * 0.75 - abs(uv.y - 0.5) * (1.0 + pow(abs(uv.x - 0.5) * 1.6, 2.0)));
	COLOR = vec4(col * lid, 1.0);
}
