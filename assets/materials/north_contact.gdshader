shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;

global uniform float hbt_practical_level;

void fragment() {
	vec2 at = abs(2.0*UV-1.0);
	float r = pow(dot(at*at,at*at),.25);
	float core = 1.0-smoothstep(.33,.95,r);
	ALBEDO = vec3(.081,.048,.103);
	ALPHA = core * mix(.68,.45,smoothstep(.2,1.5,hbt_practical_level));
}
