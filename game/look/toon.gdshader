shader_type spatial;
render_mode unshaded;
uniform vec4 base : source_color;
uniform vec4 dark : source_color;
uniform vec4 trim : source_color;
uniform vec4 highlight : source_color;
uniform vec4 glow : source_color;
uniform vec4 shadow : source_color;
uniform vec4 fog : source_color;
uniform float fog_start = 45.0;
uniform float fog_end = 320.0;

void fragment() {
	float ink = COLOR.r * 4.0;
	vec3 paint = ink < 0.5 ? base.rgb : ink < 1.5 ? dark.rgb :
		ink < 2.5 ? trim.rgb : ink < 3.5 ? highlight.rgb : glow.rgb;
	vec3 n = mat3(INV_VIEW_MATRIX) * NORMAL;
	float sun = dot(n, normalize(vec3(-0.55, 0.85, 0.4)));
	float light = 0.36 + 0.31 * step(-0.1, sun) + 0.33 * step(0.55, sun);
	vec3 lit = mix(paint * shadow.rgb, paint, light);
	ALBEDO = mix(ink > 3.5 ? glow.rgb : lit, fog.rgb, smoothstep(fog_start, fog_end, length(VERTEX)));
}
