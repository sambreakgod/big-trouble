extends RefCounted

# Only the capped response squad participates. Fixed warnings, carried units
# and projectiles should never slide away from their intended positions.
var ground = []


func separate(city, dt):
	ground.clear()
	for unit in city.movers:
		if not unit.enemy or unit.held or unit.velocity != Vector3.ZERO:
			continue
		if unit.kind in ["Jet", "Helicopter"]:
			continue
		for other in ground:
			var offset = unit.node.position - other.node.position
			var gap = unit.radius + other.radius
			if offset.length_squared() >= gap * gap:
				continue
			var axis = offset.normalized() if offset.length_squared() > .001 else Vector3.RIGHT
			var push = axis * minf(dt * 6, (gap - offset.length()) * .5)
			nudge(city.streets, unit, push)
			nudge(city.streets, other, -push)
		ground.append(unit)


func nudge(streets, unit, push):
	if unit.warning > 0 or unit.kind in ["Rival", "Roadblock"]:
		return
	var p = unit.node.position + push
	if absf(p.x) <= 247 and absf(p.z) <= 247 and not streets.grid.is_point_solid(streets.cell(p)):
		unit.node.position = p


# Check the aircraft footprint against nearby plots, including the clock spire.
func altitude(city, p):
	var height = 14.0
	for x in [-6, 6]:
		for z in [-6, 6]:
			var corner = p + Vector3(x, 0, z)
			var building = city.plots.get(city.block_id(corner))
			if not building:
				continue
			var delta = building.node.position - corner
			if absf(delta.x) <= 11 and absf(delta.z) <= 11:
				height = maxf(height, building.get("height", building.sections.size() * 4) + 5)
	return height


func fly(city, node, step, dt):
	var next = node.position + step
	var required = altitude(city, next)
	var ahead = altitude(city, next + step.normalized() * 10)
	node.position.y = move_toward(node.position.y, maxf(required, ahead), dt * 25)
	if node.position.y + .01 < required:
		return false
	node.position += step
	return true
