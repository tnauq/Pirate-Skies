shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 w;
float h(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(h(i),h(i+vec2(1,0)),f.x), mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x), f.y); }
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 p = w.xz * 0.02; float t = TIME * 0.05;
	float v = n(p + t) * 0.6 + n(p * 2.7 - t * 1.6) * 0.4;
	vec3 c = mix(vec3(0.16,0.05,0.05), vec3(0.85,0.2,0.04), smoothstep(0.38,0.5,v));
	ALBEDO = mix(c, vec3(1.0,0.72,0.2), smoothstep(0.56,0.66,v));
}
