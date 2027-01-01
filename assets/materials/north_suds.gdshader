shader_type spatial;
render_mode unshaded;
global uniform float hbt_practical_level;

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz);
	float light = clamp(.48+.52*dot(n,normalize(vec3(-.44,.85,.37))),0.,1.);
	float shine = pow(max(dot(NORMAL,normalize(vec3(-.41,.5,.75))),0.),14.);
	vec3 foam = mix(vec3(.47,.67,.91),vec3(.99,1.,1.), light);
	float edge = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	ALBEDO = (foam+vec3(.43,.32,.28)*shine+vec3(.31,.17,.1)*edge)
		*mix(1.,.73,smoothstep(.2,1.6,hbt_practical_level));
}
