shader_type spatial;
render_mode diffuse_lambert;

uniform sampler2D map;

void vertex() {
		// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 map_texture = texture(map, UV);
	vec3 final_color = vec3(map_texture.x, map_texture.y, map_texture.z);
	ALBEDO = final_color;
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
