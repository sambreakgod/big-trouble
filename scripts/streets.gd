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
