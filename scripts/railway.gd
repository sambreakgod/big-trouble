extends RefCounted

const CENTER = 160
const OPEN = 1.47
var trains = []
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
		art.part(Vector3.UP * 1.55, Vector3(.8, 3.1, .8), "ffc533")
		art.part(Vector3.UP * 3.5, Vector3(1.1, 1.65, 1.4), "172039")
		for side in [-1, 1]:
			art.part(Vector3.UP * 5, Vector3(3, .42, .45), "fff6de", false, side * .65)
		art.finish("signal")
	for row in range(-6, 7):
		var pair = []
		for side in [-1, 1]:
			var p = Vector3(CENTER + side * 11, 0, row * 40 + side * 6.6)
			var gate = city.create("Barrier", p, 2, 10)
			gate.node.rotation.y = PI if side == 1 else 0
			gate.height = 6
			art.place(gate.node, art.cache.signal)
			gate.arm = art.place(gate.node, art.cache.barrier, Vector3.UP * 1.7)
			gate.arm.rotation.x = -OPEN
			gate.lamp = art.block(
				gate.node, Vector3.UP * 3.5, Vector3(1.36, 1.25, 1.25), "ff3141", true
			)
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
			if t.hp <= 0 or t.held or t.velocity != Vector3.ZERO or t.speed <= 0:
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
