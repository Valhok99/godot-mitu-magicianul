shader_type canvas_item;
// luminozitatea din setări: 1 = obișnuit
uniform sampler2D ecran : hint_screen_texture, filter_nearest;
uniform float k = 1.0;
void fragment() { COLOR = vec4(texture(ecran, SCREEN_UV).rgb * k, 1.0); }
