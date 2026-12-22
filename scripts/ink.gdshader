shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;

// Expand in clip space for a crisp silhouette at either render scale.
void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	clip.xy += n.xy * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0)
			* min(0.006 * clip.w, 0.155);
	POSITION = clip;
}

void fragment() {
	ALBEDO = vec3(0.054, 0.067, 0.15);
}
