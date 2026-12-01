shader_type spatial;
render_mode unshaded;
// Ojo del Ente: esclerótica, iris de colores que gira, anillo de oro y pupila
#include "res://shaders/common.gdshaderinc"
uniform float hue = 0.0;
uniform float glow = 1.0;
varying vec3 dir;
varying vec3 w_pos;
varying vec3 w_nrm;
varying float seed;

void vertex() {
	dir = normalize(VERTEX);
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	seed = fract(sin(dot(MODEL_MATRIX[3].xyz, vec3(12.9, 78.2, 37.7))) * 43758.5);
}

void fragment() {
	float d = acos(clamp(dir.z, -1.0, 1.0));
	float ang = atan(dir.y, dir.x);
	vec3 sclera = vec3(0.95, 0.9, 0.86) * (0.6 + 0.4 * dot(normalize(w_nrm), normalize(CAMERA_POSITION_WORLD - w_pos)));
	vec3 iris_c = pal(d * 0.8 + seed * 0.5 + TIME * 0.05, hue) * (0.8 + 0.4 * sin(ang * 36.0 + d * 20.0));
	iris_c *= 1.0 + glow * 1.2;
	vec3 c = sclera;
	c = mix(c, iris_c, smoothstep(0.62, 0.58, d));
	c = mix(c, vec3(1.0, 0.85, 0.4) * (1.5 + glow * 2.0), smoothstep(0.03, 0.0, abs(d - 0.58)) * 0.8);
	c = mix(c, vec3(0.0), smoothstep(0.24, 0.2, d));
	c += vec3(1.0, 0.95, 0.9) * smoothstep(0.06, 0.0, length(dir.xy - vec2(-0.18, 0.2))) * 2.0;
	ALBEDO = pow(c, vec3(2.2));
}
