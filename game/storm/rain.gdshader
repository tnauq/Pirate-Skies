shader_type canvas_item;
render_mode unshaded;

uniform float wet;
uniform float flash;
uniform float elapsed;

float grain(vec2 p) {
	vec3 h = fract(p.xyx * vec3(0.1031,0.11369,0.13787));
	h += dot(h,h.yzx+19.19);
	return fract((h.x+h.y)*h.z);
}

float cloud(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),
		mix(grain(i+vec2(0,1)),grain(i+vec2(1,1)),f.x),f.y);
}

float streaks(vec2 p, float speed) {
	p.x += p.y*0.26;
	p *= vec2(52.0,6.0);
	float phase = grain(vec2(floor(p.x),12.7));
	p.y += phase*5.0 - elapsed*speed*(0.85+phase*0.3);
	float seed = grain(floor(p));
	vec2 local = fract(p);
	float width = 1.0-smoothstep(0.0,0.092,abs(local.x-0.12-0.76*seed));
	return width*max(0.0,1.0-abs(local.y-0.5)*(3.5+seed*2.0))*seed;
}

float fracture(float y) {
	return (cloud(vec2(y*13.0,2.0))-0.5)*0.09+(cloud(vec2(y*71.0,4.0))-0.5)*0.028;
}

vec4 weather(vec2 uv, float aspect) {
	vec2 p = vec2((uv.x-0.5)*aspect,uv.y);
	vec2 drift = vec2(elapsed*0.045,0.0);
	float banks = cloud(p*vec2(3.0,6.0)+drift)*0.62+cloud(p*vec2(7.0,15.0)+drift*2.1)*0.38;
	float rim = 1.0-smoothstep(0.0,0.54,abs(p.y-0.62+0.18*(banks-0.5)));
	vec3 haze = mix(vec3(0.045,0.074,0.17),vec3(0.22,0.41,0.51),rim*0.8+banks*0.2);
	float water = streaks(p,9.0)+0.58*streaks(p*1.78,10.0)+0.3*streaks(p*2.7,11.0);
	float bolt = 0.0;
	if (flash > 0.0) {
		float x = p.x+0.48-p.y*0.18+fracture(p.y);
		float fork = abs(x+max(0.0,p.y-0.22)*0.59);
		float d = min(abs(x),fork+max(0.0,p.y-0.46));
		bolt = (1.0-smoothstep(0.001,0.006,d))*(1.0-smoothstep(0.48,0.74,p.y));
		haze += flash*(vec3(0.42,0.42,0.46)+vec3(0.35,0.35,0.46)*exp(-19.0*d));
	}
	vec3 paint = mix(haze,vec3(0.94,0.98,1.0),bolt);
	float alpha = mix(1.0,0.32,flash);
	alpha = max(alpha,bolt);
	return vec4(mix(paint,vec3(0.85,0.94,1.0),water*0.62),wet*max(alpha,water));
}

void fragment() {
	COLOR = weather(UV,SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x);
}
