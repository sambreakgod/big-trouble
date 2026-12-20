extends RefCounted

# Reuse the actual facade meshes until they break on landing. Only the heaviest
# falling piece in each collapse can hit other targets, keeping cascades bounded.
const LIMIT = 48
var falling = []


# Bake low brick piles and taller concrete ruins once per variant.
func rubble(city, art, p, floors):
	var high = floors >= 4
	var variant = randi_range(0, 2)
	var key = str("ruin", high, variant)
	if not art.cache.has(key):
		var rng = RandomNumberGenerator.new()
		rng.seed = 50 + variant
		var palette = ["59637b", "92a8b6", "377aa2"] if high else ["99554a", "dc875f", "934237"]
		art.begin()
		art.part(Vector3.UP * .18, Vector3(19, .46, 18), "656274")
		for i in 18 if high else 12:
			var x = rng.randf_range(-7, 7)
			var z = rng.randf_range(-7, 7)
			var height = rng.randf_range(.75, 2.5) * (1.5 if high else 1)
			var tilt = rng.randf_range(-.73, .73)
			art.part(
				Vector3(x, height * .42, z),
				Vector3(rng.randf_range(2, 6), height, 3),
				palette[i % 3],
				false,
				tilt
			)
			if i % 4 == 0:
				art.part(Vector3(x, height, z), Vector3(6, .42, 3.3), "e6d8bf", false, tilt)
		art.finish(key)
	var pile = art.place(city, art.cache[key], p)
	pile.rotation.y = randi_range(0, 3) * PI * .5
	pile.visibility_range_end = 105
	city.stones.append(pile)
	return pile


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
		var velocity = (
			outward * (17 if heavy and sections.size() >= 5 else randf_range(6, 11))
			+ Vector3.UP * randf_range(3, 8)
		)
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
			fx.play_at(land, "crash", -11, randf_range(.62, .87))
			impacts.append({"p": land, "damage": clampf(-piece.v.y, 6, 48)})
		slab.queue_free()
		falling.remove_at(i)
	return impacts
