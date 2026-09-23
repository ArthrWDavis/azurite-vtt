shader_type spatial;
render_mode diffuse_lambert;
render_mode depth_draw_always;
render_mode unshaded;

uniform vec3 color;
uniform sampler2D sprite_mask;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec4 mask = texture(sprite_mask, UV);
	float multiplier = mask.a / 255.0f;
	vec3 scaled_color = vec3(color.x / 255.0f, color.y / 255.0f, color.z / 255.0f);
	vec3 final_color = vec3(scaled_color.r * mask.a, scaled_color.g * mask.a, scaled_color.b * mask.a);
	ALBEDO = final_color;
	ALPHA = mask.a;
	SPECULAR = 0.0;
}

//void light() {
	//// Called for every pixel for every light affecting the material.
	//// Uncomment to replace the default light processing function with this one.
//}
