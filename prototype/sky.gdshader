shader_type sky;
uniform float alt = 0.5; // 0 lava, 0.5 blue sky, 1 space
uniform vec3 low : source_color = vec3(0.95,0.55,0.35);
float h(vec3 p){ return fract(sin(dot(p, vec3(12.9898,78.233,37.72))) * 43758.5453); }
void sky(){
	float y = EYEDIR.y;
	vec3 blue = mix(vec3(0.80,0.92,0.94), vec3(0.22,0.52,0.82), smoothstep(-0.05,0.65,y));
	blue = mix(blue, vec3(0.93,0.90,0.80), smoothstep(0.12,-0.25,y) * 0.6);
	vec3 hell = mix(low, vec3(0.42,0.33,0.42), smoothstep(-0.1,0.7,y));
	vec3 dark = mix(vec3(0.30,0.52,0.72), vec3(0.02,0.03,0.09), smoothstep(-0.35,0.25,y));
	vec3 c = mix(hell, blue, smoothstep(0.05,0.35,alt));
	float sp = smoothstep(0.68,0.95,alt);
	c = mix(c, dark, sp);
	c += step(0.9975, h(floor(EYEDIR * 160.0))) * sp * smoothstep(0.0,0.2,y);
	float s = dot(EYEDIR, LIGHT0_DIRECTION);
	c = mix(c, vec3(1.0,0.96,0.82), smoothstep(0.9975,0.9985,s));
	c += vec3(1.0,0.85,0.6) * pow(max(s,0.0), 40.0) * 0.35;
	COLOR = c;
}
