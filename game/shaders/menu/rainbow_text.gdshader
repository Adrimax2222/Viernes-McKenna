shader_type canvas_item;
// Texto multicolor psicodélico que va cambiando (botones de Opciones)
uniform float speed = 0.12;
uniform float bright = 1.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float x = SCREEN_UV.x * 1.4 + SCREEN_UV.y * 0.6 - TIME * speed;
	vec3 rb = 0.55 + 0.45 * cos(6.2831 * (x + vec3(0.0, 0.33, 0.67)));
	COLOR = vec4(rb * bright, c.a);
}
