shader_type spatial;
render_mode unshaded, cull_disabled;
global uniform float hbt_practical_level;
uniform bool lobby;
uniform bool glowing;
uniform bool painted;
uniform bool closed;
varying vec3 p;

void vertex() {
	p = VERTEX;
	if (OUTPUT_IS_SRGB) {
		COLOR.rgb = pow(max(COLOR.rgb, vec3(0.0)), vec3(.45455));
	}
}

// Local pools of amber light share the station clock. No per-window lights.
float lamp(vec2 d) {
	return 1.0 / (1.0 + 5.0 * dot(d,d));
}

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL,0.0)).xyz);
	vec3 sun = normalize(vec3(-.44,.68,.6));
	float night = smoothstep(.16,1.64,hbt_practical_level);
	float light = max(0.0,dot(n,sun));
	vec3 base = COLOR.rgb * mix(vec3(.58,.51,.5),vec3(1.19,1.13,1.04),light);
	if (painted) {
		vec3 eye = normalize((INV_VIEW_MATRIX * vec4(VIEW,0.0)).xyz);
		float shine = pow(max(0.0,dot(reflect(-eye,n),sun)),28.);
		base += .24*shine + .12*pow(1.0-abs(dot(eye,n)),3.);
	}
	vec2 wall = p.xy;
	float warm;
	if (lobby) {
		float lamp_x = mod(p.x + 4.437 + 1.4245,2.849) - 1.4245;
		warm = lamp(wall-vec2(-4.375,1.86)) + lamp(wall-vec2(2.392,1.86))
		     + lamp(vec2(lamp_x,p.y-3.85)) + lamp(wall-vec2(-3.85,1.68));
		warm += .57*lamp((wall-vec2(-1.,1.4))*vec2(.18,.78));
	} else {
		warm = lamp(vec2(abs(p.x)-.82,p.y-1.92))
		     + lamp(vec2(abs(p.x)-2.05,p.y-1.98)*vec2(.48,1.));
	}
	warm *= smoothstep(-.4,1.2,p.z);
	if (closed) {
		base = mix(base,vec3(dot(base,vec3(.3,.57,.13))),.43)*.72;
		warm = 0.;
	}
	vec3 dusk = base*vec3(.38,.47,.74) + warm*vec3(.84,.376,.052)*(base+.26);
	ALBEDO = mix(base + .14*warm*vec3(1.,.51,.1),dusk,night);
	if (glowing && !closed) {
		ALBEDO = COLOR.rgb * vec3(1.17,1.1,1.);
	}
}
