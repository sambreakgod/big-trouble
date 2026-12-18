extends RefCounted

# Reuse the actual facade meshes until they break on landing. Only the heaviest
# falling piece in each collapse can hit other targets, keeping cascades bounded.
const LIMIT = 48
var falling = []


func release(city, sections, impulse):
	var direction = Vector3(impulse.x, 0, impulse.z).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3.FORWARD
	var heavy = true
	for i in range(sections.size() - 1, -1, -1):
		var slab = sections[i]
		if not slab.visible or falling.size() >= LIMIT:
			continue
		slab.visibility_parent = NodePath()
		slab.reparent(city)
		var outward = direction.rotated(Vector3.UP, randf_range(-.55, .55))
		var velocity = outward * randf_range(6, 11) + Vector3.UP * randf_range(3, 8)
		var spin = Vector3(outward.z, randf_range(-.35, .35), -outward.x)
		falling.append({"node": slab, "v": velocity, "spin": spin, "heavy": heavy})
		heavy = false


func tick(dt, gravity, fx):
	var impacts = []
	for i in range(falling.size() - 1, -1, -1):
		var piece = falling[i]
		var slab = piece.node
		piece.v.y -= gravity * dt
		slab.position += piece.v * dt
		slab.rotation += piece.spin * dt
		slab.scale *= exp(-dt * .8)
		if slab.position.y > 0 or piece.v.y >= 0:
			continue
		var land = slab.position
		land.y = 1
		fx.burst(land, 6, clampf(-piece.v.y * .35, 4, 16))
		if piece.heavy:
			fx.play("crash", -11, randf_range(.62, .87))
			impacts.append({"p": land, "damage": clampf(-piece.v.y * .65, 6, 26)})
		slab.queue_free()
		falling.remove_at(i)
	return impacts
