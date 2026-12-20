extends RefCounted

const LIFTABLE = [
	"Bus", "Car", "Train", "Helicopter", "Tanker", "Police", "Truck", "Tank", "Armour"
]


func nearest(g):
	var best
	var limit = 14 * g.size
	var score = INF
	for o in g.city.movers:
		if o.kind not in LIFTABLE or o.velocity != Vector3.ZERO or o.held or o.hp <= 0:
			continue
		var reach = g.hero.position
		if o.kind == "Helicopter":
			reach.y += 12 * g.size
		var d = reach.distance_to(o.node.position)
		if d >= limit:
			continue
		if g.mode == "Challenges" and g.mission == 4 and o.kind == "Bus":
			d -= limit
		if d < score:
			best = o
			score = d
	return best


func origin(g):
	return g.hero.position + g.forward() * 6 * g.size + Vector3.UP * 8 * g.size


func velocity(g):
	return g.forward() * (44 + g.upgrade(4) * 7) + Vector3.UP * 8


func contact(p, projectile, candidates):
	for target in candidates:
		if target == projectile or target.held:
			continue
		var diff = target.node.position - p
		if abs(diff.y) >= maxi(4, target.get("height", target.sections.size() * 4 + 2)):
			continue
		if Vector2(diff.x, diff.z).length() < target.radius + 2:
			return target
	return null


# Snapshot the flight corridor once per preview. Moving targets may leave it.
func predict(g):
	var p = origin(g)
	var v = velocity(g)
	var time = (v.y + sqrt(v.y * v.y + 2 * g.gravity * (p.y - 1))) / g.gravity
	var start = Vector2(p.x, p.z)
	var travel = Vector2(v.x, v.z) * time
	var candidates = []
	for o in g.city.targets(p + g.forward() * travel.length() * .5, travel.length() * .5 + 2):
		var point = Vector2(o.node.position.x, o.node.position.z)
		if (
			point.distance_to(Geometry2D.get_closest_point_to_segment(point, start, start + travel))
			< o.radius + 2
		):
			candidates.append(o)
	var path = PackedVector3Array()
	var steps = ceili(travel.length() / 1.25)
	var dt = time / steps
	var target
	for i in steps:
		v.y -= g.gravity * dt
		p += v * dt
		target = contact(p, g.held, candidates)
		if target or p.y < 1:
			break
		if i % 3 == 0:
			path.append(p)
	path.append(p)
	return {"path": path, "kind": target.kind if target else "Street"}
