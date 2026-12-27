shader_type spatial;
render_mode unshaded, shadows_disabled;
// Calm toy-like water with foam rings around the round island.

uniform float shore_radius = 14.4;
uniform vec3 shallow : source_color = vec3(0.45, 0.88, 0.90);
uniform vec3 deep : source_color = vec3(0.16, 0.62, 0.84);

varying vec2 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float angle = atan(spot.y, spot.x);
	float off = length(spot) - shore_radius;
	vec3 color = mix(shallow, deep, smoothstep(0.0, 6.0, off));
	float edge = 0.12 * sin(angle * 23.0 + TIME) + 0.08 * sin(angle * 41.0 - TIME * 1.4);
	float foam = 1.0 - smoothstep(0.28, 0.36, off + edge);
	float ring = off - 0.95 - 0.25 * sin(TIME * 0.8) + edge * 1.4;
	foam = max(foam, 0.55 * (1.0 - smoothstep(0.05, 0.11, abs(ring))));
	float glint = sin(spot.x * 2.3 + TIME * 0.7) * sin(spot.y * 5.1 - TIME * 0.9 + sin(spot.x * 1.1));
	color += 0.10 * smoothstep(0.86, 0.92, glint);
	ALBEDO = mix(color, vec3(1.0), foam);
}
