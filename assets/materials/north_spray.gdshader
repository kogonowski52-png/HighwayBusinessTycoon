shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float flow;
uniform float travel;

void fragment() {
	// Narrow strands separating into beads as the fan opens.
	float a = UV.x * 23.0;
	float y = UV.y;
	float strand = pow(.5+.5*cos(a*6.283),5.0);
	float phase = a*7.9 + y*83.0 - travel*40.0;
	float bead = pow(.5+.5*cos(phase),6.0);
	float glint = bead*strand;
	ALBEDO = mix(vec3(.33,.79,1.0), vec3(.99,1.,1.), .25+glint*.75);
	ALPHA = flow*(1.-smoothstep(.59,1.,y))*(.063+strand*.29+glint*.63);
}
