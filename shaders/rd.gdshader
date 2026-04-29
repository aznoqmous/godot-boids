shader_type canvas_item;

uniform sampler2D input_texture : filter_linear;
uniform sampler2D origin_texture;
uniform bool clear = false;
uniform float size = 512.0;
uniform float diffusion_a = 1.0;
uniform float diffusion_b = 0.5;
uniform float feed = 0.055;
uniform float kill = 0.062;
uniform float delta = 0.000001;
void vertex() {
}

vec3 pick_color(vec2 uv, vec2 pos){
	return texture(input_texture, uv + pos / size).rgb;
}
vec3 laplacian(vec2 uv){
	vec3 avg = vec3(0.0);
	avg += pick_color(uv, vec2(-1.0, 1.0)) * 0.05;
	avg += pick_color(uv, vec2(-1.0, -1.0)) * 0.05;
	avg += pick_color(uv, vec2(1.0, -1.0)) * 0.05;
	avg += pick_color(uv, vec2(1.0, 1.0)) * 0.05;
	avg += pick_color(uv, vec2(-1.0, 0.0)) * 0.2;
	avg += pick_color(uv, vec2(1.0, 0.0)) * 0.2;
	avg += pick_color(uv, vec2(0.0, -1.0)) * 0.2;
	avg += pick_color(uv, vec2(0.0, 1.0)) * 0.2;
	avg -= pick_color(uv, vec2(0.0, 0.0));
	return avg;
}


void fragment() {
	
	float x = pick_color(UV, vec2(0)).x;
	float y = pick_color(UV, vec2(0)).y;
	vec3 lap = laplacian(UV);
	COLOR.x = x + (diffusion_a * lap.x - (x * y * y) + feed * (1.0 - x)) * delta;
	COLOR.y = y + (diffusion_b * lap.y + (x * y * y) - (kill + feed) * y) * delta;
	//COLOR.x = x;
	//COLOR.y = y;
	
	if(clear) COLOR = texture(origin_texture, UV);

	//COLOR = vec4(UV, 1.0, 1.0) * texture(input_texture, UV + vec2(1.0 / 1000000.0));
	
}


//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
