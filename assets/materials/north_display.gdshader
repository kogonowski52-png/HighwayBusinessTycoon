shader_type spatial;
render_mode specular_disabled;

// The door recess and shelves share one opaque pass. Sample a streak on
// the common glazing plane instead of layering transparent panes on stock.
global uniform float hbt_practical_level;
varying vec3 local_point;

void vertex() {
	local_point = VERTEX;
	if (OUTPUT_IS_SRGB) {
		COLOR.rgb = pow(max(COLOR.rgb, vec3(0.0)), vec3(.45455));
	}
}

void fragment() {
	vec3 eye = normalize((INV_VIEW_MATRIX * vec4(VIEW,0.0)).xyz);
	vec2 pane = local_point.xy + eye.xy * (2.31 - local_point.z) / max(.45, eye.z);
	float streak = abs(fract((pane.x - pane.y * .48 + .39) * .48) - .5);
	float shine = 1.0 - smoothstep(.042,.083,streak);
	shine += .58 * (1.0 - smoothstep(.009,.028,abs(streak-.113)));
	float dimmer = smoothstep(.0,1.0,hbt_practical_level);
	ALBEDO = COLOR.rgb * .81 + vec3(.102,.157,.209)*shine;
	EMISSION = COLOR.rgb * vec3(1.,.79,.49) * (.17 + .421*dimmer);
	ROUGHNESS = .65;
}
