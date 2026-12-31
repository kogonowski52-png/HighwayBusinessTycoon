shader_type spatial;

global uniform float hbt_ambient_motion;
uniform sampler2D wave_field : repeat_enable, filter_linear_mipmap;
varying vec2 pond;
varying vec2 world_point;

void vertex() {
	pond = VERTEX.xz;
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	// Same contour as the wetland mesh in landscape.py, including the bays.
	float a = atan(pond.y, pond.x);
	float shore = length(pond) / (1.0 + .081*sin(a*3.0+.5) + .062*cos(a*5.0));
	float t = TIME * hbt_ambient_motion;
	vec2 current = texture(wave_field,world_point*vec2(.042,.19)+vec2(.009,-.016)*t).rg;
	vec2 ripple = texture(wave_field,world_point*vec2(.079,.48)+vec2(-.021,.021)*t).rg;
	float bank = smoothstep(.49,.98,shore + .124*(current.y-.5));
	vec3 depth = mix(vec3(.027,.292,.429),vec3(.118,.678,.681),bank);
	vec3 water = mix(depth,vec3(.52,.744,.582),smoothstep(.793,.97,shore+.078*(ripple.y-.5)));
	float caustic = smoothstep(.64,.86,ripple.y*.78+current.x*.22);
	float crest = sin(world_point.y*22.0+current.y*13.0+t*.73);
	float glint = smoothstep(.81,.985,crest)*smoothstep(.50,.73,ripple.y);
	ALBEDO = water * (.70+.57*current.y) + vec3(.43,.64,.65)*(.34*caustic+.52*glint);
	ROUGHNESS = .35;
	SPECULAR = .29;
}
