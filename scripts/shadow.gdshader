shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

void fragment() {
	// Fade from a dense footprint into the asphalt. The plane stays on the
	// street throughout the jump, even with dynamic shadows disabled.
	float r = length(UV * 2.0 - 1.0);
	ALBEDO = vec3(0.036, 0.046, 0.13);
	ALPHA = (1.0 - smoothstep(0.35, 1.0, r)) * 0.57;
}
