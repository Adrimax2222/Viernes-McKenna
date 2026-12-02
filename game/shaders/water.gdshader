shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
// Agua de la fuente: ondas que se mueven, reflejo del cielo del atardecer y,
// cuando la fuente "guarda" (punto de guardado), un brillo dorado que respira.
uniform vec3 deep : source_color = vec3(0.08, 0.22, 0.26);
uniform vec3 sky : source_color = vec3(1.0, 0.6, 0.3);
uniform float glow = 0.4;

float n(vec2 p) { return sin(p.x) * sin(p.y); }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += (sin(w.x * 3.0 + TIME * 1.6) + sin(w.z * 2.6 - TIME * 1.3)) * 0.008;
}

void fragment() {
	vec3 w = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 p = w.xz * 4.0;
	float r1 = n(p + TIME * vec2(0.8, 0.5)) + n(p * 1.7 - TIME * vec2(0.4, 0.9)) * 0.5;
	vec3 nrm = normalize(vec3(cos(p.x + TIME) * 0.15 + r1 * 0.08, 1.0, cos(p.y - TIME) * 0.15 - r1 * 0.08));
	NORMAL = normalize((VIEW_MATRIX * vec4(nrm, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0), 3.0);
	ALBEDO = mix(deep, sky * 0.7, fres * 0.8);
	ROUGHNESS = 0.05;
	METALLIC = 0.1;
	float sparkle = smoothstep(0.9, 1.0, r1) * 0.6;
	EMISSION = sky * (sparkle + fres * 0.25) + vec3(1.0, 0.8, 0.35) * glow * (0.6 + 0.4 * sin(TIME * 2.0));
	ALPHA = 0.88;
}
