shader_type spatial;
render_mode cull_disabled, specular_disabled;
global uniform float hbt_ambient_motion;

void vertex() {
	float tree = fract(dot(MODEL_MATRIX[3].xz, vec2(.236,.581)));
	float sway = sin(TIME * 1.19 + tree*6.28);
	VERTEX.x += sway * smoothstep(.8, 4., VERTEX.y) * hbt_ambient_motion * .051;
	// Warm and cool groups. Keep reflected green light in the lower whorls.
	COLOR.rgb *= mix(vec3(.71,.91,1.07), vec3(1.08,1.02,.92),tree);
	if (OUTPUT_IS_SRGB) {
		COLOR.rgb = pow(max(COLOR.rgb,vec3(0.)),vec3(.694));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = .92;
}
