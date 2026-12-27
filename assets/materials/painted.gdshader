shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
// Colours come from the mesh, the OBJ import already makes them linear. "sway" lets plants move a little in the wind.

uniform float sway = 0.0;

void vertex() {
	if (sway > 0.0) {
		vec3 root = MODEL_MATRIX[3].xyz;
		float wave = sin(TIME * 1.7 + root.x * 0.6 + root.z * 0.4) + 0.4 * sin(TIME * 3.9 + root.x * 1.3);
		VERTEX.x += wave * sway * max(VERTEX.y, 0.0);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.7;
}
