shader_type canvas_item;
// lumea fără culori: tot ce e desenat dedesubt devine gri, cu tăria a
uniform sampler2D ecran : hint_screen_texture, filter_nearest;
uniform float a = 1.0;
uniform float marginea = -100.0;             // gri doar la dreapta acestui x
uniform vec2 centru = vec2(0.0);
uniform float raza = -1.0;                   // >= 0: gri doar în afara cercului
varying vec2 p;
void vertex() { p = VERTEX; }
void fragment() {
	vec3 c = texture(ecran, SCREEN_UV).rgb;
	float k = a * smoothstep(marginea - 70.0, marginea + 10.0, p.x);
	if (raza >= 0.0) k *= smoothstep(raza - 4.0, raza + 14.0, distance(p, centru));
	COLOR = vec4(mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), k), 1.0);
}
