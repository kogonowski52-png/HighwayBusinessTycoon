shader_type spatial;
render_mode unshaded, depth_draw_never;

void fragment() {
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.8);
	float highlight = smoothstep(.91,.995,dot(NORMAL,normalize(vec3(-.5,.49,.59))));
	vec3 sheen = mix(vec3(1.,.51,.92),vec3(.31,.91,1.),smoothstep(-.4,.51,NORMAL.y));
	ALBEDO = mix(sheen,vec3(1.),highlight);
	ALPHA = min(1.,.08+rim*1.89+highlight);
}
