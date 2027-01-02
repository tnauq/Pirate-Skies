shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never;
varying vec3 world;
void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment(){
	float distance_m = length(CAMERA_POSITION_WORLD - world);
	ALBEDO = vec3(0.72, 0.29, 0.19);
	ALPHA = 0.16 + 0.82 * smoothstep(80.0, 530.0, distance_m);
}
