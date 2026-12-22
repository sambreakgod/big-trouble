extends RefCounted

const CENTER = 160
const OPEN = 1.47
var trains = []
var has_traps = false
var crossings = {}


func build(city, local, express):
	trains = [local, express]
	var art = city.art
	if not art.cache.has("barrier"):
		art.begin()
		for i in 8:
			art.part(
				Vector3(0, 0, i * .82 + .41),
				Vector3(.38, .44, .83),
				"fff6de" if i % 2 else "ef334e"
			)
		art.finish("barrier")
		art.begin()
		art.part(Vector3.UP * .43, Vector3(1.27, .85, 1.27), "172039")
		art.part(Vector3.UP * 1.89, Vector3(.69, 2.62, .69), "ffc533")
		art.part(Vector3.UP * 1.71, Vector3(.99, .64, .95), "303d58")
		art.part(Vector3.UP * 3.5, Vector3(2.67, 1.55, .57), "fff6de")
		art.part(Vector3.UP * 3.5, Vector3(2.46, 1.33, .64), "172039")
		for side in [-1, 1]:
			art.part(Vector3.UP * 5, Vector3(3, .43, .41), "fff6de", false, side * .65)
			art.part(Vector3(.62 * side, 3.48, 0), Vector3(.88, .85, .75), "522735")
		art.finish("signal")
		art.begin()
		for side in [-1, 1]:
			art.part(Vector3(.62 * side, 0, 0), Vector3(.82, .8, .84), "ff3141")
			for face in [-1, 1]:
				var lens = Vector3(.62 * side, .04, .43 * face)
				art.lit_quad(lens, Vector3.RIGHT * .52 * face, Vector3.UP * .52, "ff6950")
		art.finish("crossing_lamps")
	for row in range(-6, 7):
		var pair = []
		for side in [-1, 1]:
			var p = Vector3(CENTER + side * 11, 0, row * 40 + side * 6.6)
			var gate = city.create("Barrier", p, 2, 10)
			gate.node.rotation.y = PI if side == 1 else 0
			gate.height = 6
			# Each driver approaches along X, with the arm swinging through Z.
			art.place(gate.node, art.cache.signal).rotation.y = PI * .5
			gate.arm = art.place(gate.node, art.cache.barrier, Vector3.UP * 1.7)
			gate.arm.rotation.x = -OPEN
			gate.lamp = art.place(gate.node, art.cache.crossing_lamps, Vector3.UP * 3.48)
			gate.lamp.rotation.y = PI * .5
			gate.lamp.hide()
			for mesh in gate.node.get_children():
				mesh.visibility_range_end = 120
			pair.append(gate)
		crossings[row] = {"gates": pair, "closed": false, "angle": -OPEN}


func tick(dt, time, game = null):
	for row in crossings:
		var crossing = crossings[row]
		var close = false
		for t in trains:
			if not running(t):
				continue
			# Match the 490 m train loop even when its nose crosses the map edge.
			var ahead = wrapf((row * 40 - t.node.position.z) * signf(t.node.basis.z.z), -245, 245)
			if ahead >= -10 and ahead <= 2.5 * t.speed:
				close = true
				break
		if not close and crossing.angle == -OPEN:
			continue
		if close and not crossing.closed and game != null:
			var p = Vector3(CENTER, 2, row * 40)
			if p.distance_squared_to(game.hero.position) < 30 * 30:
				game.fx.play_at(p, "horn", -9)
		crossing.angle = move_toward(crossing.angle, 0 if close else -OPEN, dt * 2)
		crossing.closed = close or crossing.angle > -OPEN
		for gate in crossing.gates:
			if gate.hp <= 0:
				continue
			gate.arm.rotation.x = crossing.angle
			gate.lamp.visible = crossing.closed and int(time * 5) % 2 == 0


func blocked(pos, heading):
	var row = roundi(pos.z / 40)
	var crossing = crossings.get(row)
	if not crossing or not crossing.closed:
		return false
	return crossing.gates[0 if heading == 1 else 1].hp > 0


func running(t):
	return t.hp > 0 and not t.held and t.velocity == Vector3.ZERO and t.speed > 0


# Pick the first train due on a reachable track. Ignore a train that just
# passed the placement point until it completes its next lap.
func trap_spot(g):
	if not g.held or g.held.kind not in ["Car", "Bus", "Tanker"] or g.motion.airborne:
		return null
	var aim = g.hero.position + g.forward() * 7 * g.size
	var spot = null
	var soonest = INF
	for train in trains:
		if not running(train):
			continue
		var rail_x = train.node.position.x
		var p = Vector3(rail_x, 0, clampf(aim.z, -240, 240))
		if p.distance_to(g.hero.position) > 14 * g.size:
			continue
		var ahead = (p.z - train.node.position.z) * signf(train.node.basis.z.z)
		var eta = maxf(0, wrapf(ahead, -5, 485)) / train.speed
		if eta < soonest:
			spot = p
			soonest = eta
	return spot


func place_vehicle(g):
	var spot = trap_spot(g)
	if spot == null:
		return
	var car = g.held
	g.held = null
	car.held = false
	car.on_track = true
	has_traps = true
	car.node.position = spot
	car.node.rotation = Vector3(0, PI / 2, 0)
	g.fx.burst(spot, 8, 6)
	g.fx.play_at(spot, "crash", -8, .65)
	g.notify("Mind the gap!")


func dangerous_lane(car):
	if car.get("on_track", false):
		return true
	if not car.has("cruise") or car.heading % 2 == 0:
		return false
	var pair = crossings.get(roundi(car.node.position.z / 40))
	return pair != null and pair.gates[0 if car.heading == 1 else 1].hp <= 0


# Only player-created hazards can earn Havoc. Regular traffic can never
# complete the train challenge or summon police by itself.
func collisions(g):
	for train in trains:
		if not running(train):
			continue
		var p = train.node.position
		if absf(p.z - snappedf(p.z, 40)) > 10 and not has_traps:
			continue
		for car in g.city.movers:
			if car.hp <= 0 or car.held or car.velocity != Vector3.ZERO:
				continue
			var delta = car.node.position - p
			if absf(delta.z) > 5.5 or absf(delta.x) > 5.5 or not dangerous_lane(car):
				continue
			if car.kind == "Car" and absf(delta.x) > 3.5:
				continue
			var side = -1 if p.x < CENTER else 1
			car.on_track = false
			car.node.position.y = 4
			car.velocity = Vector3(side * 21, 17, train.node.basis.z.z * train.speed)
			g.fx.burst(p + Vector3.UP * 2, 36, 19)
			g.fx.shockwave(p, 16)
			train.secret = "Off the Rails"
			g.hit(train, 999)
			break
