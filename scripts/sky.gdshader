shader_type sky;

// Panorama in angular coordinates. Sixteen repeating sectors keep the
// cloud banks seamless on a full turn, with no extra meshes or textures.
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 mist : source_color;
uniform vec3 cloud : source_color;
uniform vec3 haze : source_color;
uniform float night = 0.0;
uniform float drift = 0.0;
uniform bool cover = false;

float hash(float x) {
	return fract(sin(x * 63.31) * 843.79);
}

float bank(vec2 p) {
	float seed = hash(mod(floor(p.x),16.0) + 1.0);
	vec2 q = vec2(fract(p.x) - 0.5, p.y - seed * 0.21);
	q *= vec2(1.3 - seed * 0.4, 1.5);
	float d = length(q - vec2(0.09,0.04)) - 0.136;
	d = min(d, length(q - vec2(-0.08,0.066)) - 0.187);
	d = min(d, length(q - vec2(-0.24,0.032)) - 0.09);
	d = min(d, length(q - vec2(0.24,0.01)) - 0.084);
	d = min(d, length(q * vec2(0.15,1.0)) - 0.061);
	return max(d, -q.y - 0.038);
}

void sky() {
	vec3 ray = EYEDIR;
	float longitude = atan(ray.x, -ray.z) / TAU;
	float h = ray.y;
	vec3 col = mix(horizon, zenith, smoothstep(-0.12,0.57,h));
	if (h > 0.0) {
		// Warm solar disc becomes a cool moon. Keep the HUD clear of glare.
		vec3 orb = normalize(vec3(0.64,0.31,-1.0));
		float r = length(ray - orb);
		col += mix(vec3(0.31,0.18,0.04),vec3(0.09,0.16,0.33),night)
				* (1.0 - smoothstep(0.0,0.38,r));
		col = mix(col, mix(vec3(1.0,0.99,0.79), vec3(0.86,0.97,1.0),night),
				1.0 - smoothstep(0.067,0.069,r));
		if (night > 0.0) {
			vec2 p = vec2(longitude * 300.0,h * 48.0);
			float star = hash(dot(floor(p),vec2(1.0,147.3)));
			float sparkle = 1.0 - smoothstep(0.01,0.105,length(fract(p)-0.5));
			col += night * step(0.94,star) * sparkle;
		}
		vec2 p = vec2(longitude * 16.0 + drift, (h - 0.085) * 2.58);
		float front = bank(p);
		float distant = bank(p * vec2(2.0,1.84) + vec2(0.33 - drift,0.07));
		col = mix(col, cloud, 0.57 * (1.0 - smoothstep(-0.002,0.002,distant)));
		col = mix(col, mix(mist,cloud,smoothstep(0.03,0.22,p.y)),
				1.0 - smoothstep(-0.002,0.002,front));
	}
	// A headland beyond the water masks the end of the playable streets.
	float headland = 0.014 + 0.019 * sin(longitude * 9.0 * TAU)
			+ 0.008 * sin(longitude * 23.0 * TAU);
	col = mix(col, mist * vec3(0.70,0.86,0.94), 1.0-smoothstep(headland,headland+0.003,h));
	col = mix(col, mist * vec3(0.38,0.72,0.89), 1.0-smoothstep(-0.015,-0.012,h));
	// Match the distant street fog as the horizon passes behind roofs.
	col = mix(haze, col, smoothstep(0.0,0.17,abs(h)) * 0.78 + 0.22);
	if (cover) {
		vec2 center = vec2(0.70,0.41);
		vec2 delta = SCREEN_UV - center;
		float beams = sin(atan(delta.x,delta.y) * 20.0);
		col += vec3(0.15,0.10,0.014) * smoothstep(0.48,0.55,beams)
				* (1.0 - smoothstep(0.18,0.74,length(delta)));
	}
	COLOR = col;
}
