shader_type canvas_item;
// Capa final de pantalla: modo para daltónicos (corrección tipo "daltonize")
// y brillo. Va por encima de todo (juego y menús).
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform int cb_mode = 0;      // 0 no, 1 protanopia, 2 deuteranopia, 3 tritanopia
uniform float brightness = 1.0;

vec3 sim(vec3 c, int m) {
	if (m == 1) return mat3(vec3(0.567, 0.558, 0.0), vec3(0.433, 0.442, 0.242), vec3(0.0, 0.0, 0.758)) * c;
	if (m == 2) return mat3(vec3(0.625, 0.7, 0.0), vec3(0.375, 0.3, 0.3), vec3(0.0, 0.0, 0.7)) * c;
	return mat3(vec3(0.95, 0.0, 0.0), vec3(0.05, 0.433, 0.475), vec3(0.0, 0.567, 0.525)) * c;
}

void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	if (cb_mode > 0) {
		// se reparte el error de color hacia los canales que sí se distinguen
		vec3 s = sim(c, cb_mode);
		vec3 err = c - s;
		vec3 fix = vec3(0.0, err.r * 0.7 + err.g, err.r * 0.7 + err.b);
		if (cb_mode == 3) fix = vec3(err.r + err.b * 0.7, err.g + err.b * 0.7, 0.0);
		c = clamp(c + fix, 0.0, 1.0);
	}
	c = pow(c, vec3(1.0 / brightness));
	COLOR = vec4(c, 1.0);
}
