shader_type spatial;
render_mode cull_disabled, specular_disabled;
global uniform float hbt_ambient_motion;

void vertex() {
	float tree = fract(dot(MODEL_MATRIX[3].xz, vec2(.53,.79)));
	float phase = TIME * 1.39 + tree * 6.28;
	VERTEX.x += sin(phase) * smoothstep(.95,4.,VERTEX.y) * hbt_ambient_motion * .063;
	COLOR.rgb *= mix(vec3(.83,.96,1.02),vec3(1.13,1.04,.91),tree);
	if (OUTPUT_IS_SRGB) {
		COLOR.rgb = pow(max(COLOR.rgb, vec3(0.0)), vec3(.864));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = .91;
}
