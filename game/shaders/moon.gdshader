shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
// Luna llena con halo... que se convierte en el ojo del Ente (eye = 1)
uniform float eye = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }

void vertex() {
	// siempre de cara a la cámara
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0, 0, 0), vec4(0, length(MODEL_MATRIX[1].xyz), 0, 0), vec4(0, 0, 1, 0), vec4(0, 0, 0, 1));
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	vec3 c = vec3(0.0);
	if (eye < 0.5) {
		float disc = smoothstep(0.5, 0.48, r);
		float maria = noise(p * 4.0 + 3.0) * 0.6 + noise(p * 9.0) * 0.3;
		vec3 moon = vec3(0.95, 0.93, 0.85) * (0.75 + 0.25 * maria);
		c = moon * disc * 1.6 + vec3(0.6, 0.65, 0.9) * exp(-r * 3.0) * 0.5 * (1.0 - disc);
	} else {
		float w = max(1.0 - pow(p.x / 0.9, 2.0), 0.0);
		float lid = 0.5 * w;
		float inside = smoothstep(0.02, 0.0, abs(p.y) - lid);
		float ang = atan(p.y, p.x);
		vec3 sclera = vec3(1.0, 0.92, 0.85);
		vec3 iris = mix(vec3(0.75, 0.35, 1.0), vec3(1.0, 0.75, 0.3), 0.5 + 0.5 * sin(ang * 30.0 + TIME * 2.0)) * 1.6;
		vec3 e = mix(sclera, iris, smoothstep(0.36, 0.33, r));
		e = mix(e, vec3(1.0, 0.8, 0.35) * 2.0, smoothstep(0.02, 0.0, abs(r - 0.35)));
		e = mix(e, vec3(0.0), smoothstep(0.14, 0.11, r));
		c = e * inside + vec3(0.8, 0.4, 1.0) * exp(-r * 2.0) * 0.6;
	}
	// que el halo llegue a cero antes del borde del cuadrado
	ALBEDO = c * smoothstep(1.0, 0.7, r);
}
