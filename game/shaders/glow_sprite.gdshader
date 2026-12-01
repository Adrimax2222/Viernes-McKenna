shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// Resplandor suave (ojos, manos)
uniform vec3 color : source_color = vec3(1.0, 0.85, 0.63);
uniform float power = 1.0;
void fragment() {
	vec2 d = UV - 0.5;
	float a = exp(-dot(d, d) * 18.0) * 0.9 + exp(-dot(d, d) * 120.0);
	ALBEDO = color * a * power;
}
