extends RefCounted

const DIRECTIONS = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT]
const CORNERS = [
	Vector3(-11.6, 0, -11.6),
	Vector3(11.6, 0, -11.6),
	Vector3(11.6, 0, 11.6),
	Vector3(-11.6, 0, 11.6)
]
var rail = preload("res://scripts/railway.gd").new()
var lanes = {}
var until_scan = 0.0


func register(car, index, rng):
	car.heading = index % 4
	car.cruise = rng.randf_range(7, 12)
	car.speed = car.cruise
	car.turn_in = rng.randi_range(1, 4)
	car.blocked = false
	car.node.rotation.y = car.heading * PI / 2
	var dir = DIRECTIONS[car.heading]
	var side = DIRECTIONS[(car.heading + 1) % 4]
	var cross = snappedf(car.node.position.x, 40)
	car.node.position = dir * car.node.position.z + side * (cross + 3)


func scan(movers, dt):
	until_scan -= dt
	if until_scan > 0:
		return
	until_scan = .12
	lanes.clear()
	for o in movers:
		if (
			not o.has("heading")
			or o.enemy
			or o.held
			or o.velocity != Vector3.ZERO
			or o.get("on_track", false)
		):
			continue
		var p = o.node.position
		var key = Vector2i(o.heading, roundi(p.dot(DIRECTIONS[(o.heading + 1) % 4])))
		if not lanes.has(key):
			lanes[key] = []
		lanes[key].append(o)
	for group in lanes.values():
		var axis = DIRECTIONS[group[0].heading]
		group.sort_custom(func(a, b): return a.node.position.dot(axis) > b.node.position.dot(axis))
		for i in group.size():
			var car = group[i]
			car.blocked = i > 0 and (group[i - 1].node.position - car.node.position).dot(axis) < 10


# Check the receiving lane before committing to a left turn.
func merge_busy(o, pos):
	var next = (o.heading + 1) % 4
	var side = DIRECTIONS[(next + 1) % 4]
	var lane = lanes.get(Vector2i(next, roundi(pos.dot(side))))
	if lane:
		for car in lane:
			if (
				car.hp > 0
				and not car.held
				and car.velocity == Vector3.ZERO
				and car.node.position.distance_squared_to(pos) < 100
			):
				return true
	return false


func drive(o, dt, time):
	var dir = DIRECTIONS[o.heading]
	var pos = o.node.position
	var along = pos.dot(dir)
	var to_cross = fposmod(-along, 40)
	var red = int(time / 5) % 2 != o.heading % 2
	var stop = o.blocked
	var crossing = dir.x != 0 and absf(pos.x + dir.x * to_cross - rail.CENTER) < .1
	if crossing:
		# Cars already on the rails must keep going when the lights change.
		if to_cross > 15 and to_cross < 24:
			stop = stop or red or rail.blocked(pos, o.heading)
	elif red and to_cross > 9 and to_cross < 18:
		stop = true
	if o.turn_in == 1 and to_cross >= 3 and to_cross < 13 and not crossing:
		stop = stop or merge_busy(o, pos + dir * (to_cross - 3))
	o.speed = move_toward(o.speed, 0.0 if stop else o.cruise, dt * (14 if stop else 5))
	var step = o.speed * dt
	# Left turns join the near lane three metres before the junction centre.
	if to_cross >= 3 and to_cross - step < 3:
		if o.turn_in == 1 and stop:
			o.speed = 0
			return
		o.turn_in -= 1
		if o.turn_in == 0:
			pos += dir * (to_cross - 3)
			step -= to_cross - 3
			o.heading = (o.heading + 1) % 4
			dir = DIRECTIONS[o.heading]
			o.turn_in = 3
	pos += dir * step
	pos.x = wrapf(pos.x, -240, 240)
	pos.z = wrapf(pos.z, -240, 240)
	o.node.position = pos
	o.node.rotation.y = lerp_angle(o.node.rotation.y, o.heading * PI / 2, 1 - exp(-dt * 10))


func walk(person, hero, dt, time, fx):
	var n = person.node
	var away = n.position - hero
	var flee = away.length_squared() < 676
	if flee and not person.running:
		var toward = person.center + CORNERS[person.corner] - n.position
		if toward.dot(away) < 0:
			person.corner = posmod(person.corner - person.dir, 4)
			person.dir = -person.dir
		if randf() < .25:
			fx.play_at(n.position, "yell", -16, randf_range(.8, 1.5))
	person.running = flee
	var target = person.center + CORNERS[person.corner]
	var heading = target - n.position
	n.rotation.y = atan2(heading.x, heading.z)
	n.position = n.position.move_toward(target, dt * (7 if flee else person.speed))
	if n.position == target:
		person.corner = posmod(person.corner + person.dir, 4)
	n.rotation.z = sin(time * (18 if flee else 7) + person.speed) * (.47 if flee else .11)
