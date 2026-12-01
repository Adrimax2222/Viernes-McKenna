shader_type canvas_item;
// Fondo a pantalla completa del viaje: túnel de ojos (mode 0) y mandala
// fractal (mode 1). También se usa en la pantalla de título.
uniform float mode = 0.0;
uniform float hue = 0.0;
uniform float speed = 0.6;
uniform float zoom = 1.0;
uniform float warp = 0.0;
uniform float intensity = 1.0;
uniform vec2 look = vec2(0.0);
uniform float time_offset = 0.0;

vec3 pal(float t, float h) { return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67) + h)); }
mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(vec2(c, s), vec2(-s, c)); }
float eye_mask(vec2 p, out float iris, out float pupil) {
	float w = max(1.0 - pow(p.x / 0.46, 2.0), 0.0);
	float lid = 0.24 * w;
	float inside = smoothstep(0.012, 0.0, abs(p.y) - lid) * step(abs(p.x), 0.46);
	float r = length(p);
	iris = smoothstep(0.19, 0.16, r);
	pupil = smoothstep(0.075, 0.055, r);
	return inside;
}

vec3 tunnel(vec2 uv, float T) {
	float r = length(uv), a = atan(uv.y, uv.x) + T * 0.15;
	float z = 0.32 / (r + 0.002) + T * speed;
	float seg = 10.0;
	float ka = abs(fract(a / 6.28318 * seg) - 0.5);
	vec2 p = vec2(ka, fract(z * 0.35)) * 2.6;
	float f = 0.0, trap = 9.0;
	for (int i = 0; i < 6; i++) {
		p = abs(p) / clamp(dot(p, p), 0.2, 9.0) - vec2(0.82 + 0.1 * sin(T * 0.21), 0.58);
		trap = min(trap, abs(p.y));
		f += exp(-abs(length(p) - 0.9) * 5.0);
	}
	vec3 col = pal(f * 0.11 + z * 0.04, hue) * (0.18 + f * 0.28) + pal(z * 0.1 + 0.5, hue) * exp(-trap * 14.0) * 0.9;
	vec2 cell = vec2(fract(a / 6.28318 * seg * 2.0) - 0.5, fract(z * 1.2) - 0.5);
	float ir, pu;
	float e = eye_mask(cell * vec2(1.0, 1.5), ir, pu);
	vec3 eye_c = mix(vec3(0.95, 0.92, 0.88), pal(z * 0.07 + 0.55, hue) * 1.6, ir);
	eye_c = mix(eye_c, vec3(0.0), pu);
	float row_on = step(0.5, fract(floor(z * 1.2) * 0.5));
	col = mix(col, eye_c, e * row_on * smoothstep(0.06, 0.3, r));
	col += pal(z * 0.2 + 0.3, hue) * pow(abs(sin(z * 6.28318)), 60.0) * 0.9;
	col += vec3(1.0, 0.94, 0.82) * smoothstep(0.22, 0.0, r) * 2.2;
	return col;
}

vec3 mandala(vec2 uv, float T) {
	uv = rot(T * 0.025) * uv;
	uv /= zoom;
	float r = length(uv), a = atan(uv.y, uv.x);
	float seg = 12.0;
	float ka = abs(mod(a, 6.28318 / seg) - 3.14159 / seg);
	vec2 z = vec2(cos(ka), sin(ka)) * r * 2.0;
	float acc = 0.0, trap = 9.0, trap2 = 9.0;
	for (int i = 0; i < 8; i++) {
		z = abs(z) / clamp(dot(z, z), 0.12, 9.0) - vec2(0.78 + 0.07 * sin(T * 0.13), 0.42 + 0.07 * cos(T * 0.11));
		z = rot(0.25 * sin(T * 0.05) + warp * 0.35) * z;
		trap = min(trap, abs(length(z) - 0.55));
		trap2 = min(trap2, abs(z.x * z.y));
		acc += exp(-length(z) * 2.2);
	}
	vec3 col = pal(acc * 0.1 + r * 0.35 - T * 0.04, hue) * (0.1 + acc * 0.2);
	col += pal(r * 0.5 + 0.4, hue) * exp(-trap * 22.0) * 1.3;
	col += pal(r * 0.3 + 0.1, hue + 0.5) * exp(-trap2 * 60.0) * 0.6;
	float band = r * 5.0 - T * 0.12;
	float bi = floor(band), bf = fract(band) - 0.5;
	float n = 7.0 + bi * 7.0;
	float ca = fract(a / 6.28318 * n + bi * 0.37 + T * 0.015 * (mod(bi, 2.0) * 2.0 - 1.0)) - 0.5;
	vec2 cell = vec2(ca * (6.28318 * (bi + 0.5) / n), bf);
	float ir, pu;
	float e = eye_mask(cell * vec2(1.1, 1.5), ir, pu);
	vec3 eye_c = mix(vec3(1.0, 0.97, 0.9), pal(bi * 0.17 + 0.6, hue) * 1.8, ir);
	eye_c = mix(eye_c, vec3(0.02), pu);
	col = mix(col, eye_c, e * step(0.5, mod(bi, 2.0)) * smoothstep(0.08, 0.3, r) * 0.95);
	col += vec3(1.0, 0.85, 0.6) * exp(-r * 4.0) * 0.6;
	return col;
}

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 uv = (vec2(UV.x, 1.0 - UV.y) - 0.5) * vec2(res.x / res.y, 1.0) + look;
	float T = TIME + time_offset;
	vec3 c = mode < 0.01 ? tunnel(uv, T) : (mode > 0.99 ? mandala(uv, T) : mix(tunnel(uv, T), mandala(uv, T), mode));
	c *= intensity;
	COLOR = vec4(max(c, 0.0), 1.0);
}
