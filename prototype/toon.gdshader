shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 glow : source_color = vec3(0.0);
uniform float sway = 0.0;
void vertex() {
	if (sway > 0.0) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		VERTEX.x += sin(TIME * 1.7 + w.x * 0.15 + w.z * 0.2) * sway * max(VERTEX.y, 0.0);
	}
}
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2)); // vertex colours are stored as sRGB
	ALBEDO = c;
	ROUGHNESS = 1.0;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	EMISSION = glow + c * rim * 0.18;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	float band = smoothstep(-0.02, 0.06, nl) * 0.75 + smoothstep(0.55, 0.62, nl) * 0.25;
	DIFFUSE_LIGHT += band * smoothstep(0.2, 0.5, ATTENUATION) * LIGHT_COLOR / PI;
}
