shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// Partículas de luz: estrellas del túnel (flow) y polvo que gira (swirl)
uniform float size = 1.4;
uniform float swirl = 0.0;
uniform float flow = 0.0;
uniform float span = 200.0;
uniform vec3 center = vec3(0.0);
varying vec3 col;
varying float alpha;

void vertex() {
	float seed = UV.x;
	col = COLOR.rgb;
	vec3 p = VERTEX;
	p.z = mod(p.z + flow * (0.6 + seed) + span, 2.0 * span) - span;
	float a = swirl * (0.3 + seed);
	vec3 q = p - center;
	q.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q.xz;
	p = q + center;
	p.y += sin(TIME * (0.3 + seed) + seed * 40.0) * 0.8;
	vec4 mv = MODELVIEW_MATRIX * vec4(p, 1.0);
	POINT_SIZE = size * (0.5 + seed) * (300.0 / max(-mv.z, 0.1)) * (VIEWPORT_SIZE.y / 720.0);
	alpha = 0.6 + 0.4 * sin(TIME * 3.0 + seed * 60.0);
	POSITION = PROJECTION_MATRIX * mv;
}

void fragment() {
	float d = length(POINT_COORD - 0.5);
	float a = smoothstep(0.5, 0.0, d);
	ALBEDO = col * a * a * alpha * 2.0;
}
