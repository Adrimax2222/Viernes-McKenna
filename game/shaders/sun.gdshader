shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
// Sol del atardecer (siempre de cara a la cámara)... que se abre como el ojo
// del Ente en vertical: un párpado de oro con un iris geométrico.
uniform float eye = 0.0;     // 0 sol, 1 ojo abierto
uniform float open = 0.0;    // apertura del párpado 0..1

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0, 0, 0), vec4(0, length(MODEL_MATRIX[1].xyz), 0, 0), vec4(0, 0, 1, 0), vec4(0, 0, 0, 1));
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float disc = smoothstep(0.36, 0.34, r);
	vec3 sun = mix(vec3(1.0, 0.55, 0.15), vec3(1.0, 0.9, 0.6), smoothstep(0.34, 0.0, r)) * 2.2;
	vec3 halo = vec3(1.0, 0.45, 0.15) * exp(-r * 3.2) * 0.9;
	vec3 c = sun * disc + halo * (1.0 - disc);
	if (eye > 0.0) {
		// párpado vertical (el ojo se abre de arriba abajo... de lado)
		float w = max(1.0 - pow(p.y / 0.95, 2.0), 0.0);
		float lid = 0.55 * w * open;
		float inside = smoothstep(0.02, 0.0, abs(p.x) - lid);
		float ang = atan(p.y, p.x);
		vec3 sclera = vec3(1.0, 0.85, 0.55) * 1.4;
		float rings = 0.5 + 0.5 * sin(ang * 24.0 + TIME * 1.5) * sin(r * 40.0 - TIME * 3.0);
		vec3 iris = mix(vec3(1.0, 0.35, 0.05), vec3(1.0, 0.95, 0.6), rings) * 2.2;
		vec3 e = mix(sclera, iris, smoothstep(0.33, 0.30, r));
		e = mix(e, vec3(1.0, 0.95, 0.7) * 3.0, smoothstep(0.015, 0.0, abs(r - 0.31)));
		// pupila: una rendija vertical
		float slit = smoothstep(0.05, 0.03, abs(p.x)) * smoothstep(0.26, 0.2, abs(p.y));
		e = mix(e, vec3(0.02, 0.0, 0.0), slit);
		vec3 eyec = e * inside + vec3(1.0, 0.6, 0.2) * exp(-r * 2.0) * 0.8;
		c = mix(c, eyec, eye);
	}
	ALBEDO = c * smoothstep(1.0, 0.75, r);
}
