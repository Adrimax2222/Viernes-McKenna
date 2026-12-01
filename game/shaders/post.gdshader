shader_type canvas_item;
// Post-proceso de toda la pantalla: aberración cromática, distorsión (warp),
// viñeta, grano y tinte. Igual que el compositor de la versión web.
//
// "Estilo PS2" (ps2 > 0): el acabado de los juegos de PlayStation 2 de los 2000:
//  - halo suave y soñador (soft focus) sobre las zonas claras,
//  - imagen algo blanda, como la salida de vídeo de la consola,
//  - etalonaje: sombras frías, luces cálidas, más color,
//  - tramado ordenado (dither) con algo menos de colores, como el framebuffer de 16-24 bits,
//  - líneas de entrelazado muy suaves.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float aberr = 0.0012;
uniform float vignette = 0.45;
uniform float grain = 0.04;
uniform float warp = 0.0;
uniform vec3 tint = vec3(1.0);

uniform float ps2 = 1.0;
uniform float soft_glow = 0.4;
uniform float softness = 0.22;
uniform float saturation = 1.12;
uniform vec3 shadow_tint = vec3(0.90, 0.96, 1.10);
uniform vec3 light_tint = vec3(1.06, 1.0, 0.90);
uniform float levels = 40.0;
uniform float scanlines = 0.035;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

float bayer4(vec2 p) {
	ivec2 q = ivec2(mod(p, 4.0));
	int i = q.x + q.y * 4;
	const float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return m[i] / 16.0 - 0.5;
}

vec3 sample_ab(vec2 uv, vec2 dir, float a, float lod) {
	vec3 col;
	col.r = textureLod(screen_tex, uv + dir * a, lod).r;
	col.g = textureLod(screen_tex, uv, lod).g;
	col.b = textureLod(screen_tex, uv - dir * a, lod).b;
	return col;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	if (warp > 0.0) {
		uv += vec2(sin(uv.y * 9.0 + TIME * 1.7), cos(uv.x * 7.0 + TIME * 1.3)) * 0.006 * warp;
		uv += c * dot(c, c) * 0.08 * warp;
	}
	float a = aberr * (0.4 + length(c) * 1.6);
	vec2 dir = normalize(c + 1e-5);
	vec3 col = sample_ab(uv, dir, a, 0.0);
	if (ps2 > 0.0) {
		// imagen blanda (como la salida compuesta/S-vídeo)
		vec3 soft = sample_ab(uv, dir, a, 1.0);
		col = mix(col, soft, softness * ps2);
		// halo soñador: desenfoque grande de lo claro, mezclado en modo pantalla
		vec3 blur = textureLod(screen_tex, uv, 3.5).rgb * 0.6 + textureLod(screen_tex, uv, 5.0).rgb * 0.4;
		vec3 halo = max(blur - vec3(0.5), vec3(0.0)) * soft_glow * 2.0 * ps2;
		col = vec3(1.0) - (vec3(1.0) - col) * (vec3(1.0) - clamp(halo, 0.0, 1.0));
		// etalonaje
		float l = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 graded = col * mix(shadow_tint, light_tint, smoothstep(0.05, 0.75, l));
		graded = mix(vec3(l), graded, saturation);
		graded = mix(graded, graded * graded * (3.0 - 2.0 * graded), 0.35);
		col = mix(col, graded, ps2);
	}
	col *= tint;
	col *= mix(1.0, smoothstep(0.85, 0.2, length(c * vec2(1.0, 0.8))), vignette);
	col += (hash(uv * 900.0 + fract(TIME) * 37.0) - 0.5) * grain;
	if (ps2 > 0.0) {
		// tramado y paleta reducida (sobre píxeles "de consola": 1 por cada 2 en 1080p)
		vec2 px = floor(FRAGCOORD.xy / max(1.0, floor(1.0 / SCREEN_PIXEL_SIZE.y / 540.0)));
		vec3 q = floor(clamp(col, 0.0, 1.0) * levels + 0.5 + bayer4(px)) / levels;
		col = mix(col, q, ps2);
		col *= 1.0 - scanlines * ps2 * step(1.0, mod(px.y, 2.0));
	}
	COLOR = vec4(col, 1.0);
}
