shader_type spatial;
render_mode depth_prepass_alpha;

uniform sampler2D input_texture;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec3 color = texture(input_texture, UV + vec2(TIME / 100.0)).rgb;
	ALBEDO = vec3(color.r - color.g);
	//ALPHA = color.r;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
