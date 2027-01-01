shader_type spatial;
render_mode unshaded, fog_disabled;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}

float hash_point(vec2 point) {
	vec3 h = fract(point.xyx * vec3(0.1031,0.11369,0.13787));
	h += dot(h, h.yzx + 19.19);
	return fract((h.x + h.y) * h.z);
}

float field(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash_point(cell),hash_point(cell+vec2(1,0)),f.x),
		mix(hash_point(cell+vec2(0,1)),hash_point(cell+vec2(1,1)),f.x),f.y);
}

void fragment() {
	vec2 p = world.xz;
	float range_m = length(CAMERA_POSITION_WORLD-world);
	vec2 drift = TIME * vec2(0.29, -0.17);
	vec2 q = p + 79.0*vec2(field(p/188.0+drift*0.027),field(p/236.0-drift*0.046));
	float current = field(q/95.0 + drift*0.05);
	float eddy = field(q/24.0 - drift*0.13);
	float skin = field(p/6.7+drift*0.22 + eddy*2.2);
	float detail = 1.0-smoothstep(60.0,510.0,range_m);
	float heat = 0.63*current + 0.29*eddy + 0.08*skin;
	heat += detail*(0.24*(skin-0.5)+0.085*(field(p*0.79-drift+skin)-0.5));
	float fissure = abs(heat-0.49);
	vec3 crust = mix(vec3(0.105,0.046,0.14),vec3(0.54,0.085,0.109),smoothstep(0.0,0.31,0.32-fissure));
	vec3 melt = mix(vec3(0.97,0.19,0.025),vec3(1.0,0.78,0.12),1.0-smoothstep(0.0,0.065,fissure));
	vec3 lava = mix(crust,melt,1.0-smoothstep(0.046,0.077,fissure));
	ALBEDO = mix(lava,vec3(0.89,0.349,0.2235),smoothstep(1250.0,4200.0,range_m));
}
