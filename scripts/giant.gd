extends Node3D

var body = Node3D.new()
var arms = []
var legs = []
var clock = 0.0
var hurt = 0.0
var hand


func animate(dt, pace, action, progress, carrying):
	clock += dt * (2.5 + pace * 6)
	hurt = max(0, hurt - dt)
	var swing = sin(clock) * pace * .52
	var hit = sin(PI * progress)
	body.position.y = 6 + .16 * sin(clock) + abs(swing) * .72
	body.rotation = Vector3(-hurt, 0, swing * .12)
	for i in 2:
		var side = 2 * i - 1
		legs[i].rotation.x = side * swing
		arms[i].rotation = Vector3(-side * swing, 0, side * (.26 + .05 * sin(clock)))
	if carrying:
		arms[1].rotation.x = -2.23
	match action:
		"punch":
			arms[0].rotation.x = -hit * 1.82
			body.rotation.y = hit * .76
		"cross":
			arms[1].rotation.x = -hit * 1.95
			body.rotation.y = -hit * .88
		"haymaker", "heavy":
			body.rotation.y = hit * 1.23 - .65 * sin(TAU * progress)
			body.position.y += hit * 1.2
			arms[0].rotation.z = -.26 - 1.35 * hit
			arms[0].rotation.x = -hit * 1.49
		"grab":
			arms[1].rotation.x = -2.23 * smoothstep(0, 1, progress)
			body.position.y -= hit * 1.1
		"throw":
			var windup = smoothstep(0, .25, progress)
			var release = smoothstep(.25, .82, progress)
			arms[1].rotation.x = (-2.23 - .76 * windup) * (1 - release)
			body.rotation.y = -.42 * sin(TAU * progress)
		"stomp":
			legs[0].rotation.x = -hit * 1.36
			body.position.y -= .85 * hit
		"flop":
			body.position.y += 4 * sin(TAU * progress)
			body.rotation.x = 1.5 * hit
		"down":
			body.rotation.z = 1.5 * progress
			body.position.y -= 2 * progress
		"dance":
			arms[0].rotation.z = -2.5 + swing
			arms[1].rotation.z = 2.5 + swing
			body.rotation.z = .24 * sin(clock)


# Raised patches share the parent mesh and material. Extrude the silhouette
# through the curved cloth so its edges stay attached from oblique angles.
func patch(a, centre, outline, colour, depth = .32):
	var points = PackedVector2Array(outline)
	if Geometry2D.is_polygon_clockwise(points):
		points.reverse()
	var indices = Geometry2D.triangulate_polygon(points)
	var z = Vector3.BACK * (depth * .5)
	var base = Color(colour).srgb_to_linear()
	var edge = base.darkened(.26)
	for sign_z in [-1, 1]:
		for index in indices.size():
			var pt = points[indices[index if sign_z < 0 else indices.size() - 1 - index]]
			a.surface.set_color(base)
			a.surface.set_normal(Vector3.BACK * sign_z)
			a.surface.add_vertex(centre + Vector3(pt.x, pt.y, 0) + z * sign_z)
	for i in points.size():
		var p = centre + Vector3(points[i - 1].x, points[i - 1].y, 0)
		var q = centre + Vector3(points[i].x, points[i].y, 0)
		var normal = (q - p).cross(Vector3.BACK).normalized()
		for v in [p - z, q + z, q - z, p - z, p + z, q + z]:
			a.surface.set_color(edge)
			a.surface.set_normal(normal)
			a.surface.add_vertex(v)


func star(a, centre, radius, colour, depth = .32):
	var points = PackedVector2Array()
	for i in 10:
		var ray = Vector2.UP.rotated(i * TAU / 10)
		points.append(-ray * radius * (1 if i % 2 == 0 else .49))
	patch(a, centre, points, colour, depth)


# Tight, oval strips for sweatbands, cuffs and shoe soles.
func band(a, centre, size, colour, tilt = 0.0):
	var rot = Basis(Vector3.BACK, tilt)
	var col = Color(colour).srgb_to_linear()
	var half = rot * Vector3.UP * size.y * .5
	var last = Vector3.RIGHT
	for i in range(1, 17):
		var angle = TAU * i / 16
		var next = Vector3(cos(angle), 0, sin(angle))
		var p = centre + rot * (last * size * .5)
		var q = centre + rot * (next * size * .5)
		for s in [-1, 1]:
			for v in [centre, q if s < 0 else p, p if s < 0 else q]:
				a.surface.set_color(col)
				a.surface.set_normal(rot * Vector3.UP * s)
				a.surface.add_vertex(v + half * s)
		var n0 = rot * (last / size).normalized()
		var n1 = rot * (next / size).normalized()
		var positions = [p - half, q - half, q + half, p - half, q + half, p + half]
		var normals = [n0, n1, n1, n0, n1, n0]
		for k in 6:
			a.surface.set_color(col)
			a.surface.set_normal(normals[k])
			a.surface.add_vertex(positions[k])
		last = next
