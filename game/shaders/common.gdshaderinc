// Funciones comunes de los shaders del viaje (paleta, rotación)
vec3 pal(float t, float h) { return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67) + h)); }
mat2 rot2(float a) { float c = cos(a), s = sin(a); return mat2(vec2(c, s), vec2(-s, c)); }
