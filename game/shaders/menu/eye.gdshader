shader_type canvas_item;
// El ojo del menú de inicio 1: claramente NO humano y psicodélico. Párpados en
// forma de almendra con pestañas de luz, esclerótica con venas de colores, iris
// de anillos y rayos que giran, pupila en rendija vertical y un brillo húmedo.
// blink: 0 abierto, 1 cerrado. look: hacia dónde mira (pequeño desplazamiento).
uniform float blink = 0.0;
uniform vec2 look = vec2(0.0);
uniform vec3 tint_a : source_color = vec3(0.95, 0.45, 0.85);
uniform vec3 tint_b : source_color = vec3(0.35, 0.95, 0.85);
uniform float glow = 1.0;

float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 15731.743); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
vec3 hue(float x) { return 0.5 + 0.5 * cos(6.2831 * (x + vec3(0.0, 0.33, 0.67))); }

void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, 2.0);
	float t = TIME;
	// forma de almendra (dos arcos), el parpadeo aplasta la apertura
	float open = 1.0 - clamp(blink, 0.0, 1.0);
	float w = max(1.0 - pow(abs(p.x) / 0.95, 2.2), 0.0);
	float lid = 0.62 * w * open;
	float d_lid = abs(p.y) - lid;
	float inside = smoothstep(0.015, -0.01, d_lid);
	// aura y "pestañas" de luz alrededor
	float ang = atan(p.y, p.x);
	float rays = pow(max(0.0, sin(ang * 18.0 + t * 0.6)), 6.0) * smoothstep(0.35, 0.0, abs(d_lid - 0.12)) * w;
	vec3 aura = mix(tint_a, tint_b, 0.5 + 0.5 * sin(t * 0.4)) * (exp(-max(d_lid, 0.0) * 7.0) * 0.55 + rays * 0.9);
	// esclerótica: blanco nacarado con venas de colores
	vec2 ep = p - look * 0.25;
	float vein = smoothstep(0.62, 0.7, n(ep * 9.0 + 3.0) + n(ep * 21.0) * 0.4) * smoothstep(0.25, 0.85, length(ep));
	vec3 sclera = mix(vec3(0.98, 0.95, 0.9), vec3(0.85, 0.8, 0.95), length(ep) * 0.6);
	sclera = mix(sclera, hue(ep.x * 0.3 + t * 0.03) * 0.9, vein * 0.8);
	// iris: anillos concéntricos que giran en sentidos opuestos + rayos
	vec2 ip = ep;
	float r = length(ip);
	float ia = atan(ip.y, ip.x);
	float R = 0.42;
	float rings = sin(r * 70.0 - t * 1.5) * 0.5 + 0.5;
	float spokes = sin(ia * 36.0 + sin(r * 18.0 - t) * 2.0) * 0.5 + 0.5;
	vec3 iris = hue(r * 1.8 - t * 0.05 + spokes * 0.15) * (0.55 + 0.45 * rings);
	iris = mix(iris, vec3(1.0, 0.85, 0.4), smoothstep(0.08, 0.0, abs(r - R * 0.62)) * 0.8);
	iris *= 0.75 + 0.6 * spokes * smoothstep(0.1, R, r);
	float in_iris = smoothstep(R + 0.006, R - 0.006, r);
	// borde oscuro del iris (limbo)
	iris = mix(iris, vec3(0.02, 0.0, 0.05), smoothstep(R - 0.05, R, r));
	// pupila: rendija vertical que respira
	float pw = 0.045 + 0.02 * sin(t * 0.7);
	float pupil = smoothstep(pw + 0.01, pw - 0.01, abs(ip.x) * (1.0 + pow(ip.y / 0.3, 2.0) * 0.8)) * smoothstep(0.33, 0.28, abs(ip.y));
	vec3 eye = mix(sclera, iris, in_iris);
	eye = mix(eye, vec3(0.0), pupil);
	// brillo húmedo
	eye += vec3(1.0) * smoothstep(0.06, 0.0, length(ip - vec2(-0.12, -0.14))) * 0.9;
	eye += vec3(1.0) * smoothstep(0.03, 0.0, length(ip - vec2(0.1, 0.12))) * 0.5;
	// sombra del párpado sobre el ojo
	eye *= 1.0 - smoothstep(-0.12, 0.0, d_lid) * 0.55;
	// borde del párpado
	float lidline = smoothstep(0.03, 0.0, abs(d_lid)) * w;
	vec3 col = eye * inside + aura * (1.0 - inside) + lidline * mix(tint_b, tint_a, 0.5) * 1.2;
	float alpha = max(inside, clamp(length(aura) * 0.9 + lidline, 0.0, 1.0));
	COLOR = vec4(col * glow, alpha);
}
