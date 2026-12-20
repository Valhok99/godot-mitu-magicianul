shader_type canvas_item;
// Apă cu reflexii: oglindește ce e deasupra suprafeței, cu valuri în pași de un pixel.
// COLOR.r = înălțimea suprafeței (în pixeli / 1024)
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec4 deep : source_color = vec4(0.13, 0.36, 0.62, 1.0);
uniform vec4 shallow : source_color = vec4(0.36, 0.74, 0.93, 1.0);
uniform float t = 0.0;
varying vec2 wp;
varying float surf;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = VERTEX; surf = COLOR.r * 1024.0; }
void fragment() {
	vec2 q = floor(wp);
	float wave = floor(sin(q.x * 0.11 + t * 2.0) * 1.2 + sin(q.x * 0.23 - t * 1.4) * 0.9 + 0.5);
	float d = q.y - surf - wave;
	if (d < 0.0) discard;
	float w = floor(sin(q.y * 0.9 + t * 3.0) * (1.0 + d * 0.06) + sin(q.y * 0.37 - t * 2.1) * 1.5 + 0.5);
	vec2 uv = SCREEN_UV + vec2(w / 640.0, -(2.0 * (q.y - surf) + 1.0) / 360.0);
	vec3 refl = texture(screen_tex, clamp(uv, vec2(0.001), vec2(0.999))).rgb;
	float k = clamp(d / 56.0, 0.0, 1.0);
	vec3 c = mix(shallow.rgb, deep.rgb, floor(k * 7.0) / 7.0);
	c = mix(refl, c, 0.42 + 0.4 * k);
	// sclipiri orizontale
	float row = floor(q.y / 3.0);
	float s = h(vec2(floor((q.x + t * (6.0 + 8.0 * h(vec2(row, 1.0)))) / 9.0), row));
	if (mod(q.y, 3.0) < 1.0 && s > 0.86) c += 0.16 * (1.0 - k);
	if (d < 1.0) c = vec3(0.95, 1.0, 1.0);
	else if (d < 3.0) c = mix(c, vec3(0.75, 0.94, 1.0), 0.65);
	COLOR = vec4(c, 1.0);
}
