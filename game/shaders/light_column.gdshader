shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// Rayo del tercer ojo y columnas de luz lejanas (cilindros abiertos)
uniform vec3 color : source_color = vec3(1.0, 0.89, 0.64);
uniform float opacity = 0.12;
void fragment() {
	float a = (1.0 - UV.y) * smoothstep(0.5, 0.0, abs(UV.x - 0.5));
	a *= 0.75 + 0.25 * sin(UV.y * 30.0 - TIME * 3.0);
	ALBEDO = color * a * opacity * 3.0;
}
