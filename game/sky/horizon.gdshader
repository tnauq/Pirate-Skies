shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;

uniform sampler2D view0 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D view1 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D view2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D view3 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D view4 : source_color, filter_linear_mipmap, repeat_enable;
uniform float phase = 0.0;
varying vec3 ray;

void vertex() {
	POSITION = vec4(VERTEX.xy, CLIP_SPACE_FAR, 1.0);
	ray = mat3(INV_VIEW_MATRIX) * (INV_PROJECTION_MATRIX * vec4(VERTEX.xy, 1.0, 1.0)).xyz;
}

void fragment() {
	vec3 d = normalize(ray);
	vec2 uv = vec2(0.5 + atan(d.x, -d.z) / TAU, clamp(0.5 - asin(clamp(d.y,-1.0,1.0)) / PI, 0.002, 0.998));
	// Explicit level avoids a vertical mip seam where longitude wraps.
	if (phase < 1.0) {
		ALBEDO = mix(textureLod(view0,uv,0.0).rgb, textureLod(view1,uv,0.0).rgb, phase);
	} else if (phase < 2.0) {
		ALBEDO = mix(textureLod(view1,uv,0.0).rgb, textureLod(view2,uv,0.0).rgb, phase-1.0);
	} else if (phase < 3.0) {
		ALBEDO = mix(textureLod(view2,uv,0.0).rgb, textureLod(view3,uv,0.0).rgb, phase-2.0);
	} else {
		ALBEDO = mix(textureLod(view3,uv,0.0).rgb, textureLod(view4,uv,0.0).rgb, phase-3.0);
	}
}
