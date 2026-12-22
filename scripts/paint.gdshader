shader_type spatial;
render_mode diffuse_lambert, specular_disabled, ambient_light_disabled;

// The vertex alpha channel is a lamp mask, never transparency.
// Both modes use the same painted fill. Quality adds the shadowed key light.
uniform float night = 0.0;
uniform float dusk = 0.0;
uniform bool fast = false;
uniform bool character = false;
uniform vec3 key_dir = vec3(-0.42, 0.74, 0.52);
varying vec3 fill;
varying vec3 paint;

void vertex() {
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	vec3 view = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vec3 base = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		base = max(1.055 * pow(base, vec3(1.0 / 2.4)) - 0.055, vec3(0.0));
	}
	float light = max(dot(n, key_dir), 0.0);
	float up = 0.5 + n.y * 0.5;
	vec3 shade = mix(vec3(0.46,0.39,0.51), vec3(0.66,0.74,0.83), up);
	shade = mix(shade, vec3(0.44,0.48,0.73), dusk);
	shade = mix(shade, vec3(0.24,0.32,0.59), night);
	vec3 warm = mix(vec3(1.0,0.91,0.72), vec3(1.0,0.48,0.22), dusk);
	warm = mix(warm, vec3(0.44,0.62,1.0), night);
	if (character) {
		// A brighter wrap keeps the giant readable against the street at night.
		shade += vec3(0.23,0.18,0.11) * night;
	}
	fill = base * shade;
	paint = base * 0.53;
	if (fast) {
		fill += paint * warm * light;
		paint = vec3(0.0);
	}
	if (character) {
		float edge = 1.0 - abs(dot(n,view));
		fill += mix(vec3(1.0,0.76,0.39), vec3(0.23,0.85,1.0), night)
				* smoothstep(0.54, 1.0, edge) * (0.06 + 0.24 * up);
	}
	float lamp = (1.0 - COLOR.a) * min(1.0, night + dusk * 0.8);
	fill = mix(fill, vec3(1.0,0.78,0.37) + base * 0.21, lamp);
}

void fragment() {
	ALBEDO = paint;
	EMISSION = fill;
	ROUGHNESS = 1.0;
}
