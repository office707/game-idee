shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
// Painted lawn with a cobbled path along the given points and sand at the shore.

uniform vec2 path[6];
uniform int path_points = 0;
uniform float path_width = 0.85;
// Paved round square: x, z, radius
uniform vec3 plaza = vec3(0.0);
uniform float shore_radius = 12.9;
uniform vec3 grass_dark : source_color = vec3(0.44, 0.62, 0.25);
uniform vec3 grass_light : source_color = vec3(0.62, 0.77, 0.34);
uniform vec3 sand : source_color = vec3(0.96, 0.86, 0.62);
uniform vec3 stone_a : source_color = vec3(0.93, 0.82, 0.68);
uniform vec3 stone_b : source_color = vec3(0.86, 0.68, 0.56);
uniform vec3 gap : source_color = vec3(0.66, 0.52, 0.40);

varying vec2 spot;

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(12.7, 31.1)), dot(p, vec2(26.9, 18.3)));
	return fract(sin(p) * 437.58);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i).x, hash2(i + vec2(1.0, 0.0)).x, f.x),
			mix(hash2(i + vec2(0.0, 1.0)).x, hash2(i + vec2(1.0, 1.0)).x, f.x), f.y);
}

float path_distance(vec2 p) {
	float best = 100.0;
	for (int i = 0; i < path_points - 1; i++) {
		vec2 along = path[i + 1] - path[i];
		float t = clamp(dot(p - path[i], along) / dot(along, along), 0.0, 1.0);
		best = min(best, distance(p, path[i] + along * t));
	}
	return best;
}

vec3 cobbles(vec2 p) {
	vec2 cell = floor(p);
	float first = 8.0;
	float second = 8.0;
	vec2 id = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = cell + vec2(float(x), float(y));
			float d = distance(p, c + 0.2 + 0.6 * hash2(c));
			if (d < first) {
				second = first;
				first = d;
				id = c;
			} else {
				second = min(second, d);
			}
		}
	}
	vec3 stone = mix(stone_a, stone_b, hash2(id).y) * (1.06 - first * 0.22);
	return mix(gap, stone, smoothstep(0.05, 0.16, second - first));
}

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float rough = noise(spot * 1.6);
	float patches = noise(spot * 0.45 + 7.0) * 0.65 + rough * 0.35;
	vec3 color = mix(grass_dark, grass_light, smoothstep(0.25, 0.75, patches));
	color *= 0.94 + 0.12 * noise(spot * 9.0);
	float d = min(path_distance(spot), distance(spot, plaza.xy) - plaza.z + path_width) + (rough - 0.5) * 0.35;
	if (d < path_width + 0.15) {
		vec3 way = cobbles(spot * 2.1);
		color = mix(way, color * 0.86, smoothstep(path_width - 0.04, path_width + 0.04, d));
	}
	float shore = length(spot) + (rough - 0.5) * 0.7;
	ALBEDO = mix(color, sand, smoothstep(shore_radius - 0.05, shore_radius + 0.05, shore));
	ROUGHNESS = 0.8;
}
