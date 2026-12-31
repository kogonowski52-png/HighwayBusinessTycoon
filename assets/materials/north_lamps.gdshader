shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float gain = 1.0;
void vertex() {
	if (OUTPUT_IS_SRGB) {
		COLOR.rgb = pow(max(COLOR.rgb, vec3(0.0)), vec3(.45455));
	}
}
void fragment() {
	ALBEDO = COLOR.rgb * gain;
}
