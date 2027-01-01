shader_type spatial;
render_mode unshaded, cull_disabled;

// A soft directional key with a broad cool reflected strip and a pin highlight.
// The vertex palette carries Blender's baked crevice shading.
global uniform float hbt_practical_level;
uniform vec4 swatch : source_color = vec4(1.0);
uniform float polish = 0.0;
uniform bool window_glass = false;
uniform bool pine = false;

varying vec3 local_point;

void vertex() {
	local_point = VERTEX;
	if (pine) {
		float mix_id = fract(MODEL_MATRIX[3].x * 1.672 + MODEL_MATRIX[3].z * .658);
		COLOR.rgb *= mix(vec3(.32,.68,1.18), vec3(.98,.89,.73), mix_id);
	}
	if (OUTPUT_IS_SRGB) {
		COLOR.rgb = pow(max(COLOR.rgb,vec3(0.0)),vec3(0.45455));
	}
}

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL,0.0)).xyz);
	vec3 key = normalize(vec3(-0.49,0.77,0.53));
	float light = clamp(0.52 + dot(n,key)*0.48,0.0,1.0);
	vec3 paint = COLOR.rgb;
	float night = smoothstep(0.2,1.6,hbt_practical_level);
	vec3 sun = mix(vec3(0.48,0.42,0.49), vec3(1.12,1.08,1.015),light);
	vec3 base = paint * swatch.rgb * sun;
	// BayEnamel stores each original highlight strength in the UV channel.
	float gloss = polish < 0.0 ? UV.x : polish;
	if (gloss > 0.0 || window_glass) {
		vec3 eye = normalize((INV_VIEW_MATRIX * vec4(VIEW,0.0)).xyz);
		float edge = pow(clamp(1.0-dot(n,eye),0.0,1.0),3.0);
		vec3 reflected = reflect(-eye,n);
		float strip = 1.0-smoothstep(0.02,0.19,abs(reflected.y-0.18));
		float spot = pow(max(dot(reflected,key),0.0),42.0);
		base += (0.32*edge+0.205*strip+0.47*spot)*gloss*vec3(1.0,0.975,0.88);
		if (window_glass) {
			float sky = smoothstep(-0.48,0.71,reflected.y);
			base = mix(vec3(.067,.122,.209),vec3(.286,.56,.77),sky);
			float slope = local_point.z - .56 * local_point.y + .53;
			float band = (1.0-smoothstep(.04,.087,abs(slope))) * .14;
			band += (1.0-smoothstep(.008,.028,abs(slope+.127))) * .09;
			base += (0.13*strip+edge*0.27+spot*0.45+band)*vec3(.82,.95,1.0);
		}
	}
	vec3 dusk = mix(vec3(.42,.48,.70),vec3(.91,.67,.46),max(0.0,n.y*.46+n.z*.45+.17));
	ALBEDO = base * mix(vec3(1.0),dusk,night);
}
