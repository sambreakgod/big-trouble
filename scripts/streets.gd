extends RefCounted

# Each building fills five cells across, including clearance for a vehicle.
const STEP = 5
var grid = AStarGrid2D.new()
var revision = 0


func _init():
	grid.region = Rect2i(-49, -49, 99, 99)
	grid.cell_size = Vector2.ONE * STEP
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()


func cell(p):
	return Vector2i(clampi(roundi(p.x / STEP), -49, 49), clampi(roundi(p.z / STEP), -49, 49))


func mark(p, solid):
	grid.fill_solid_region(Rect2i(cell(p) - Vector2i(2, 2), Vector2i(5, 5)), solid)
	revision += 1


func nearest(p):
	var c = cell(p)
	if not grid.is_point_solid(c):
		return c
	var best = INF
	var result = c
	for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		for i in range(1, 4):
			var candidate = c + direction * i
			if grid.is_in_boundsv(candidate) and not grid.is_point_solid(candidate):
				var distance = (Vector2(candidate) * STEP).distance_squared_to(Vector2(p.x, p.z))
				if distance < best:
					best = distance
					result = candidate
				break
	return result


func spawn(p):
	var c = nearest(p)
	return Vector3(c.x * STEP, 0, c.y * STEP)


func clear(a, b):
	var count = maxi(1, ceili(a.distance_to(b) / 2))
	for i in range(1, count):
		if grid.is_point_solid(cell(a.lerp(b, float(i) / count))):
			return false
	return true


func advance(o, target, distance):
	var n = o.node
	var goal = nearest(target)
	if o.get("destination") != goal or o.get("revision") != revision:
		o.destination = goal
		o.revision = revision
		o.path = grid.get_point_path(nearest(n.position), goal)
		o.waypoint = 0
	if o.waypoint >= o.path.size():
		return
	var step = o.path[o.waypoint]
	var next = Vector3(step.x, 0, step.y)
	if next.distance_to(n.position) < .1:
		o.waypoint += 1
		return
	n.rotation.y = atan2(next.x - n.position.x, next.z - n.position.z)
	n.position = n.position.move_toward(next, distance)


# Paint a single road deck under the 25 m pavement slabs. All markings use
# two triangles each and share a draw call, including the railway sleepers.
func draw_town(city, a, rails):
	if not a.cache.has("roads"):
		a.begin()
		a.part(Vector3.DOWN * 1.5, Vector3(500, 3, 500), "39465d")
		for j in range(-6, 7):
			for k in range(-6, 6):
				for n in [Vector3.BACK, Vector3.RIGHT]:
					var across = Vector3.UP.cross(n)
					var p = across * j * 40 + n * k * 40
					if (k + j) % 2 == 0:
						for stripe in range(-4, 5):
							var center = p + across * stripe * 1.44 + n * 9.53
							a.quad(center + Vector3.UP * .06, across * .81, -n * 2.77, "e6e3d6")
					for off in [13.5, 20, 26.5]:
						a.quad(p + n * off + Vector3.UP * .06, across * .25, -n * 3.38, "e6e3d6")
		for track in rails:
			a.paint(Vector3(track, .074, 0), Vector3(3.12, 0, 490), "252f49")
			for side in [-1, 1]:
				a.paint(Vector3(track + side * .97, .12, 0), Vector3(.22, 0, 490), "ccd7ed")
			for z in range(-244, 245, 3):
				a.paint(Vector3(track, .10, z), Vector3(3.44, 0, .45), "915b53")
		a.finish("roads")
		shore(a)
	a.place(city, a.cache.roads).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var edge = a.place(city, a.cache.shore)
		edge.rotation.y = PI * .5 * i


func shore(a):
	# The playable edge is 247 m from the centre. Keep railings outside it.
	a.begin()
	a.part(Vector3(0, -1.66, 253), Vector3(512, 3.7, 6.2), "bc8b6b")
	for i in 6:
		a.paint(Vector3(0, .21, 250.5 + i), Vector3(500, 0, .9), "e0ad7b")
	for i in range(-31, 32):
		a.part(Vector3(i * 8, .94, 255), Vector3(.48, 1.8, .48), "244467")
		a.part(Vector3(i * 8, 1.93, 255), Vector3(.61, .27, .61), "fff1cf")
	a.part(Vector3(0, 1.49, 255), Vector3(510, .25, .21), "fff1cf")
	a.paint(Vector3(0, -2.05, 356), Vector3(900, 0, 200), "167c9c")
	a.paint(Vector3(0, -1.97, 270), Vector3(510, 0, 28), "29aab1")
	a.paint(Vector3(0, -1.86, 257), Vector3(510, 0, 2), "a3e9db")
	for i in 94:
		var ripple = Vector3((i * 47) % 500 - 250, -1.82, 259 + (i * 13) % 46)
		a.paint(ripple, Vector3(3 + i % 8, 0, .58), "91e3d5")
	a.finish("shore")


func pavement(a, park):
	var key = "green" if park else "paving"
	if a.cache.has(key):
		return a.cache[key]
	a.begin()
	a.part(Vector3.ZERO, Vector3(25, .46, 25), "938a8d")
	a.paint(Vector3.UP * .24, Vector3(24.8, 0, 24.8), "bab1a8")
	for n in [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT]:
		var right = Vector3.UP.cross(n)
		a.quad(n * 12.24 + Vector3.UP * .26, right * 24.99, -n * .49, "f9e5c9")
		a.quad(n * 12.98 + Vector3.UP * .024, right * 25, -n * .96, "212d44")
		for k in [13.63, 14.03]:
			a.quad(n * k + Vector3.UP * .046, right * 16.44, -n * .17, "f5be42")
		for i in range(-2, 3):
			var seam = right * i * 4.37 + n * 11.1
			a.quad(seam + Vector3.UP * .27, right * .084, -n * 2.71, "958d8e")
	if park:
		for x in [-1, 1]:
			for z in [-1, 1]:
				a.paint(Vector3(x * 6, .28, z * 6), Vector3(9.4, 0, 9.4), "62be6c")
				a.paint(Vector3(x * 6, .3, z * 6), Vector3(8.9, 0, 8.9), "8ac955")
	return a.finish(key)
