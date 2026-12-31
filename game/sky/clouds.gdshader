shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;

uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform float altitude;
uniform float ceiling;
uniform vec3 radii;
uniform vec3 bank_a;
uniform vec3 bank_b;
uniform vec3 bank_c;
uniform float density;
varying vec3 view_ray;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
	view_ray = (INV_PROJECTION_MATRIX * vec4(VERTEX.xy, 1.0, 1.0)).xyz;
}

// Integrate a parabolic density along only the visible part of an ellipsoid.
// Both ends go to zero smoothly, including when the eye enters the bank.
float column(vec3 offset, vec3 direction, float limit) {
	vec3 p = offset / radii;
	float mid = -dot(p, direction);
	vec3 nearest = p + mid * direction;
	float h2 = max(0.0, 1.0 - dot(nearest, nearest));
	float h = sqrt(h2);
	float a = clamp(-mid, -h, h);
	float b = clamp(limit - mid, -h, h);
	return (b-a) * (h2 - (a*a + a*b + b*b) / 3.0);
}

void fragment() {
	float depth = textureLod(depth_map, SCREEN_UV, 0.0).r;
	float z = mix(CLIP_SPACE_FAR, 1.0, depth);
	vec4 hit = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.0-1.0, z, 1.0);
	float distance_m = length(hit.xyz) / max(hit.w, 0.000001);
	vec3 eye = vec3(CAMERA_POSITION_WORLD.x, altitude, CAMERA_POSITION_WORLD.z);
	vec3 ray = mat3(INV_VIEW_MATRIX) * normalize(view_ray);
	vec3 scaled = ray / radii;
	float limit = distance_m * length(scaled);
	vec3 dir = normalize(scaled);
	float mass = column(eye-bank_a,dir,limit) + column(eye-bank_b,dir,limit) + column(eye-bank_c,dir,limit);
	float light = smoothstep(-0.65,0.55,ray.y + (altitude-bank_a.y)/radii.y * 0.45);
	ALBEDO = mix(vec3(0.43,0.61,0.80),vec3(1.0,0.98,0.87),light);
	float t = altitude / ceiling;
	float band = smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(0.7, 1.0, t));
	ALPHA = band * (1.0 - exp(-density * mass));
}
