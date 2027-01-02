shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
	float s = sin(UV.x * 26.0 + sin(UV.y * 9.0 + TIME * 3.0)) * 0.5 + 0.5;
	float f = fract(UV.y * 5.0 - TIME * 0.9 + s * 0.25);
	ALBEDO = mix(vec3(0.55,0.82,0.92), vec3(1.0), step(0.55, f * 0.6 + s * 0.5));
	ALPHA = 0.85 * smoothstep(1.0, 0.45, UV.y) * smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.88, UV.x);
}
