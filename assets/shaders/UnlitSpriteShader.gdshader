shader_type spatial;
render_mode diffuse_lambert;
render_mode depth_draw_always;
render_mode unshaded;

uniform sampler2D sprite;

void vertex() {
		// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 map_texture = texture(sprite, UV);
	vec3 final_color = vec3(map_texture.r, map_texture.g, map_texture.b);
	ALBEDO = final_color;
	ALPHA = map_texture.a;
	SPECULAR = 0.0;
	
	// Called for every pixel the material is visible on.
}

//void light() {
	//// Called for every pixel for every light affecting the material.
	//// Uncomment to replace the default light processing function with this one.
//}
