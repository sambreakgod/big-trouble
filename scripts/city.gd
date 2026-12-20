extends Node3D

const RAILS = [154, 166]
const POINTS = {
	"Wheel": 1200,
	"Lamp": 10,
	"Tree": 15,
	"Car": 25,
	"Bus": 75,
	"House": 150,
	"Shop": 250,
	"Office": 500,
	"Tower": 2000,
	"Tank": 350,
	"Helicopter": 750,
	"Robot": 5000,
	"Police": 50,
	"Officer": 35,
	"Roadblock": 60,
	"Truck": 160,
	"Tanker": 180,
	"Armour": 225,
	"Jet": 950,
	"Rival": 8000,
	"Petrol": 300,
	"Depot": 400,
	"Station": 450,
	"Train": 200,
	"Stop": 30,
	"Statue": 125,
	"Billboard": 80,
	"Barrier": 40,
	"Bridge": 350
}
const DISTRICTS = [
	"Council Estate",
	"High Street",
	"Financial Quarter",
	"Public Park",
	"City Centre",
	"Railway Station",
	"Industrial Estate",
	"Army Barracks",
	"Council Estate"
]
const SHOPS = [
	"Definitely Not Tesco",
	"Greggs Gone Wrong",
	"The Flattened Arms",
	"Big Dave's Motors",
	"Pound-ish Land",
	"Proper Rough Gym",
	"Little Bottom Council"
]
const PALETTE = ["ef7557", "ffc855", "57c5bb", "ff9cac", "b099dd", "f0be87", "72bde6"]
const INK = "203250"
const CREAM = "fff2cf"
var art
var sights = preload("res://scripts/landmarks.gd").new()
var collapse = preload("res://scripts/collapse.gd").new()
var streets = preload("res://scripts/streets.gd").new()
var stones = []
var blocks = {}
var widest = 0.0
var plots = {}
var buildings_near = []
var last_block = Vector2i(1000, 1000)
var movers = []
var civilians = []
var responders = preload("res://scripts/responders.gd").new()
var street_life = preload("res://scripts/traffic.gd").new()
var buildings = []
var shop_count = 0
var rng = RandomNumberGenerator.new()


func block_id(p):
	return Vector2i(floori(p.x / 40), floori(p.z / 40))


func nearby(p):
	var block = block_id(p)
	if block != last_block:
		last_block = block
		buildings_near.clear()
		for x in range(-2, 3):
			for z in range(-2, 3):
				var plot = plots.get(block + Vector2i(x, z))
				if plot:
					buildings_near.append(plot)
	return buildings_near


func district(p):
	return clampi(floori((p.z + 240) / 160), 0, 2) * 3 + clampi(floori((p.x + 240) / 160), 0, 2)


# Static scenery stays in 40 m blocks. Snapshot only nearby blocks plus
# movers so secondary explosions can safely remove targets during iteration.
func targets(p, radius):
	var extent = Vector3.ONE * (radius + widest)
	var first = block_id(p - extent)
	var last = block_id(p + extent)
	var found = []
	for x in range(first.x, last.x + 1):
		for z in range(first.y, last.y + 1):
			var bucket = blocks.get(Vector2i(x, z))
			if bucket:
				found.append_array(bucket)
	found.append_array(movers)
	return found


func remove_target(o):
	if o.mobile:
		movers.erase(o)
	else:
		blocks[block_id(o.node.position)].erase(o)


func create(kind, p, r, hp, mobile = false):
	var n = Node3D.new()
	add_child(n)
	n.position = p
	var obj = {
		"node": n,
		"kind": kind,
		"radius": r,
		"hp": hp,
		"max_hp": hp,
		"stage": 0,
		"enemy": false,
		"speed": 0.0,
		"sections": [],
		"held": false,
		"warning": 0.0,
		"velocity": Vector3.ZERO
	}
	obj.mobile = mobile
	if mobile:
		movers.append(obj)
	else:
		var block = block_id(p)
		if not blocks.has(block):
			blocks[block] = []
		blocks[block].append(obj)
		widest = maxf(widest, r)
	return obj


func building(p, kind, colour, sign_name = ""):
	var floors = {
		"House": 2, "Shop": 2, "Office": 5, "Tower": 10, "Station": 3, "Petrol": 1, "Depot": 3
	}[kind]
	var obj = create(kind, p, 11, 20 + floors * 7)
	buildings.append(obj)
	obj.hall = false
	plots[block_id(p)] = obj
	streets.mark(p, true)
	var glass = kind in ["Tower", "Office"]
	if kind == "Petrol":
		var forecourt = art.place(obj.node, sights.station(art))
		obj.sections.append(forecourt)
		art.sign_text(forecourt, "FUELISH", Vector3(0, 5, 9.58), 1.2)
		return obj
	for i in floors:
		var roof = i == floors - 1
		var key = str(colour, roof, kind, i == 0)
		if not art.cache.has(key):
			art.begin()
			art.part(Vector3(0, 2, 0), Vector3(20, 4, 19), colour)
			art.part(Vector3(0, 3.8, 0), Vector3(20.6, .44, 19.6), CREAM)
			for s in [-1, 1]:
				for k in range(-2, 3):
					var window = "245075" if k % 2 else "38759a"
					if (k + s * 2) % 3 == 0:
						window = "ffd580" if not glass else "73c1df"
					var w = 3.65 if glass else 2.36
					art.part(Vector3(3.84 * k, 2, s * 9.56), Vector3(w, 2.4, .18), window)
					art.part(Vector3(s * 10.04, 2, 3.67 * k), Vector3(.18, 2.4, w), window)
				if i == 0 and kind == "Shop":
					for strip in range(-6, 7):
						art.part(
							Vector3(strip * 1.46, 3.45, s * 10.75),
							Vector3(1.46, .64, 2.5),
							CREAM if strip % 2 else "e73755"
						)
				if i == 0:
					art.part(Vector3(0, 1.64, s * 9.78), Vector3(3, 3.28, .45), INK)
					art.part(Vector3(0, 3.23, s * 10.17), Vector3(6, .35, 2), CREAM)
			if roof:
				if kind == "House":
					for j in 4:
						art.part(Vector3(0, 4.5 + j, 0), Vector3(21 - j * 5, 1, 20), "a63d42")
					art.part(Vector3(4, 7, -5), Vector3(2, 4, 2), colour)
				else:
					art.part(Vector3(0, 4, 0), Vector3(19.9, .36, 19), "506281")
					art.part(Vector3(-4, 5, -3), Vector3(6, 2, 6), CREAM)
					if glass:
						art.part(Vector3(-4, 11.6, -3), Vector3(.78, .94, .78), "ff3b4f")
						art.part(Vector3(-4, 8, -3), Vector3(.34, 7, .34), INK)
			art.finish(key)
		obj.sections.append(art.place(obj.node, art.cache[key], Vector3.UP * i * 4))
	art.block(obj.node, Vector3(.94, .25, -.94), Vector3(21.4, .03, 20.6), "978484")
	if sign_name != "":
		var front = obj.sections[0]
		art.block(front, Vector3(0, 5.18, 10), Vector3(20, 3.1, .6), INK)
		art.sign_text(front, sign_name, Vector3(0, 5.2, 10.35), 2.13)
		if kind == "Shop":
			shop_count += 1
	return obj


func prop(kind, p):
	var obj = create(kind, p, 9 if kind == "Bridge" else 1.6, 6)
	var n = obj.node
	match kind:
		"Tree":
			art.block(n, Vector3.UP * 2, Vector3(1, 4, 1), "854540")
			art.block(n, Vector3.UP * 5, Vector3(5, 6, 5), "36985b", true)
		"Lamp":
			art.block(n, Vector3.UP * 3, Vector3(.34, 6, .34), INK)
			art.block(n, Vector3(0, 6, 1), Vector3(.8, .55, 2.6), "fff193")
		"Billboard", "Stop":
			art.block(n, Vector3.UP * 2, Vector3(.6, 4, .6), INK)
			art.block(n, Vector3.UP * 4, Vector3(9, 3, .4), "e63b55")
			art.sign_text(
				n, "BUS STOP" if kind == "Stop" else "BUY MORE SOCKS", Vector3(0, 4, .23), 1.16
			)
		"Statue":
			art.block(n, Vector3.UP * 2, Vector3(4, 4, 4), CREAM)
			art.block(n, Vector3.UP * 6, Vector3(3, 5, 3), "499591", true)
			art.block(n, Vector3.UP * 9, Vector3(2, 2, 2), "499591", true)
		"Bridge":
			obj.hp = 30
			obj.max_hp = 30
			obj.height = 8
			art.block(n, Vector3.UP * 6, Vector3(26, 1.4, 4), "ed5546")
			for s in [-1, 1]:
				art.block(n, Vector3(11 * s, 3, 0), Vector3(2, 6, 4), CREAM)
				art.block(n, Vector3(0, 7, 2 * s), Vector3(26, 1, .3), INK)
	return obj


func pick_stone(p, reach):
	var closest = null
	for pile in stones:
		var d = pile.position.distance_to(p)
		if d < reach:
			closest = pile
			reach = d
	if closest == null:
		return null
	stones.erase(closest)
	closest.scale.y *= .64
	var chunk = create("Stone", closest.position, 2, 9, true)
	art.block(chunk.node, Vector3.ZERO, Vector3(5, 3, 3), "966052")
	art.block(chunk.node, Vector3.UP * 1.6, Vector3(5.5, .6, 3.5), CREAM)
	return chunk


func vehicle(kind, p, enemy = false):
	if kind in ["Jet", "Helicopter"]:
		p.y = maxf(p.y, responders.altitude(self, p))
	var heavy = kind in ["Bus", "Train", "Tanker", "Tank", "Truck", "Armour", "Helicopter", "Jet"]
	var obj = create(
		kind,
		p,
		3 if heavy else 2,
		{"Tank": 35, "Robot": 90, "Rival": 200, "Jet": 25, "Armour": 26, "Helicopter": 22}.get(
			kind, 10
		),
		true
	)
	obj.enemy = enemy
	obj.range_radius = {"Tank": 7.5, "Rival": 9.5, "Jet": 8.0, "Officer": 4.5}.get(kind, 6.0)
	obj.orbit = 1 if rng.randf() > .5 else -1
	obj.cool = rng.randf_range(1, 3)
	if kind == "Rival":
		obj.brain = preload("res://scripts/rival.gd").new()
		obj.brain.build(art, obj)
		return obj
	var colour = "52664b" if enemy else PALETTE[rng.randi() % 7]
	if kind in ["Bus", "Train", "Tanker"]:
		colour = "e7363e"
	if kind in ["Police", "Officer"]:
		colour = "255bbb"
	var key = kind + colour
	if not art.cache.has(key):
		art.begin()
		var length = 8 if heavy else 4
		if kind in ["Robot", "Officer"]:
			for s in [-1, 1]:
				art.part(Vector3(s * 1.6, 2, 0), Vector3(2.4, 4, 3), INK)
				art.part(Vector3(s * 4, 6, 0), Vector3(2, 6, 3), colour)
			art.part(Vector3.UP * 7, Vector3(6, 6, 4), colour)
			art.part(Vector3.UP * 11, Vector3(4, 3, 4), INK)
			art.part(Vector3(0, 11, 2), Vector3(3, .8, .4), "ff3244")
		else:
			art.part(Vector3.UP * 1.12, Vector3(2.66, 1.42, length), colour)
			art.part(Vector3.UP * 2, Vector3(2.34, 1.12, length * .69), INK)
			art.part(Vector3.UP * 2.61, Vector3(2.46, .28, length * .7), colour)
			for s in [-1, 1]:
				art.part(Vector3(.89 * s, 1.19, length * .5), Vector3(.67, .4, .14), "ffee91")
				for t in [-1, 1]:
					art.part(
						Vector3(1.26 * s, .6, length * .31 * t),
						Vector3(.49, 1.25, 1.25),
						"192337",
						true
					)
			match kind:
				"Tanker":
					art.part(Vector3(0, 2.32, -1), Vector3(3.5, 3.5, 6.65), "fff4d6", true)
					art.part(Vector3(0, 2.32, -1), Vector3(3.6, 3.6, 1.38), "ff632e", true)
					art.part(Vector3(0, 2.2, 3), Vector3(2.8, 2.7, 2), colour)
					art.part(Vector3(0, 2.7, 4), Vector3(2.5, 1, .15), INK)
				"Police":
					art.part(Vector3.UP * 2.9, Vector3(2, .49, .56), "ff2941")
					art.part(Vector3.UP * 1.31, Vector3(2.71, .48, 4.03), "fff550")
				"Train":
					art.part(Vector3.UP * 2.26, Vector3(2.8, 2.6, 8.2), "246392")
					art.part(Vector3.UP * 2.7, Vector3(2.88, .98, 7.9), INK)
					art.part(Vector3(0, 1.8, 4.1), Vector3(2.82, 2.55, .32), "ffbf29")
					art.part(Vector3(0, 2.5, 4.3), Vector3(2.48, 1, .14), INK)
					for i in range(-3, 4, 2):
						art.part(Vector3(0, 2.7, i), Vector3(2.92, 1, .22), CREAM)
				"Bus":
					art.part(Vector3.UP * 3.44, Vector3(2.6, 1.45, 7.93), colour)
					art.part(Vector3.UP * 3.5, Vector3(2.7, .89, 7.18), INK)
				"Tank", "Armour":
					art.part(Vector3(0, 2.54, 3), Vector3(.63, .63, 7), INK)
				"Helicopter":
					art.part(Vector3(0, 2, 2), Vector3(3.8, 3.6, 5.1), colour, true)
					art.part(Vector3(0, 2.4, 3.3), Vector3(3.55, 2.45, 3), INK, true)
					art.part(Vector3(0, 2, -4), Vector3(.8, .8, 5), colour)
					art.part(Vector3(0, 2.8, -6), Vector3(.49, 2.48, 1.2), "ffbf29")
					art.part(Vector3.UP * 3.64, Vector3(.57, 1.7, .57), INK)
				"Jet":
					art.part(Vector3.UP * 3, Vector3(11, .35, 1.55), INK)
					art.part(Vector3(0, 3, -4), Vector3(.5, 3, 2), colour)
				"Roadblock":
					art.part(Vector3.UP * 2, Vector3(10, 1, 1), "ff5432")
		art.finish(key)
	var model = art.place(obj.node, art.cache[key])
	if kind == "Helicopter":
		obj.rotor = art.block(obj.node, Vector3.UP * 4.58, Vector3(12, .18, .67), INK)
	if kind == "Officer":
		model.scale = Vector3.ONE * .18
	return obj


func generate(a, traffic, crowd):
	art = a
	rng.seed = 138
	art.block(self, Vector3.DOWN * .55, Vector3(520, 1, 520), "86cb70")
	if not art.cache.has("roads"):
		art.begin()
		for j in range(-6, 7):
			var x = j * 40
			art.paint(Vector3(x, 0, 0), Vector3(15, .1, 500), "495670")
			art.paint(Vector3(0, 0, x), Vector3(500, .09, 15), "495670")
			for k in range(-6, 6):
				if (k + j) % 2 == 0:
					for stripe in range(-4, 5):
						art.paint(
							Vector3(x + stripe * 1.42, .063, k * 40 + 9.3),
							Vector3(.79, .04, 2.6),
							CREAM
						)
						art.paint(
							Vector3(k * 40 + 9.3, .063, x + stripe * 1.42),
							Vector3(2.6, .04, .79),
							CREAM
						)
				for offset in [12, 20, 28]:
					art.paint(Vector3(x, .06, k * 40 + offset), Vector3(.26, .04, 4), CREAM)
					art.paint(Vector3(k * 40 + offset, .06, x), Vector3(4, .04, .26), CREAM)
		for track in RAILS:
			for side in [-1, 1]:
				art.paint(Vector3(track + side * .97, .12, 0), Vector3(.22, .02, 490), "ccd7ed")
			for z in range(-244, 245, 3):
				art.paint(Vector3(track, .10, z), Vector3(3.44, .02, .45), "412938")
		art.finish("roads")
	art.place(self, art.cache["roads"])
	for x in range(-6, 6):
		for z in range(-6, 6):
			var p = Vector3(40 * x + 20, 0, 40 * z + 20)
			var d = district(p)
			if p == Vector3(-100, 0, 20):
				sights.big_wheel(self, p)
				continue
			if p == Vector3(60, 0, -60):
				sights.clocktower(self, p)
				continue
			if d == 3:
				prop("Statue" if z == 0 else "Tree", p)
				for s in [-1, 1]:
					prop("Tree", p + Vector3(8 * s, 0, 8))
				continue
			art.block(self, p, Vector3(25, .46, 25), "d2c9b8")
			var kind = [
				"House", "Shop", "Tower", "Tree", "Office", "Station", "Depot", "Depot", "House"
			][d]
			if d == 4 and (x + z) % 2 == 0:
				kind = "Shop"
			if d == 5 and z != 0:
				kind = "House"
			if (d == 6 and x % 2 == 0) or p == Vector3(-20, 0, -60):
				kind = "Petrol"
			var title = ""
			if kind == "Shop":
				title = SHOPS[shop_count % 6]
			if kind == "Station":
				title = "Little Bottom Rail"
			if d == 7:
				title = "KEEP OUT"
			if p == Vector3(20, 0, -20):
				title = SHOPS[6]
				kind = "Office"
			var building_obj = building(p, kind, PALETTE[rng.randi() % 7], title)
			building_obj.hall = title == SHOPS[6]
			if kind != "Petrol":
				building_lod(building_obj, kind)
			prop(["Lamp", "Tree", "Billboard", "Stop"][rng.randi() % 4], p + Vector3(-11, 0, 11))
	for z in [20, -100, 140]:
		prop("Bridge", Vector3(160, 0, z))
	for i in traffic:
		var p = Vector3((rng.randi_range(-5, 5) * 40) + 3, 0, rng.randf_range(-234, 234))
		if i == 0:
			p = Vector3(3, 0, -6)
		if i == 1:
			p = Vector3(-3, 0, 8)
		var kind = "Bus" if i % 6 == 1 else "Car"
		if i % 12 == 8:
			kind = "Tanker"
		var v = vehicle(kind, p)
		if i > 1:
			street_life.register(v, i, rng)
	var train = vehicle("Train", Vector3(RAILS[0], 0, -180))
	train.speed = 16
	var express = vehicle("Train", Vector3(RAILS[1], 0, 180))
	express.node.rotation.y = PI
	express.speed = 23
	street_life.rail.build(self, train, express)
	for i in crowd:
		var n = Node3D.new()
		add_child(n)
		var center = Vector3(
			40 * rng.randi_range(-6, 5) + 20, .25, 40 * rng.randi_range(-6, 5) + 20
		)
		var corner = i % 4
		n.position = (
			center
			+ street_life.CORNERS[corner].lerp(street_life.CORNERS[(corner + 1) % 4], rng.randf())
		)
		var key = "ped" + str(i % 7)
		if not art.cache.has(key):
			art.begin()
			for side in [-1, 1]:
				art.part(Vector3(side * .18, .34, 0), Vector3(.26, .68, .32), INK)
				art.part(
					Vector3(side * .47, 1.12, 0),
					Vector3(.23, .76, .34),
					PALETTE[i % 7],
					false,
					side * .5
				)
			art.part(Vector3.UP * 1.03, Vector3(.75, .92, .56), PALETTE[i % 7])
			art.part(Vector3.UP * 1.83, Vector3(.77, .77, .77), "ffb478")
			art.part(Vector3.UP * 2.18, Vector3(.8, .26, .8), INK)
			art.finish(key)
		art.place(n, art.cache[key]).visibility_range_end = 76
		civilians.append(
			{
				"node": n,
				"center": center,
				"corner": corner,
				"dir": -1,
				"speed": rng.randf_range(1.3, 2.4),
				"running": false
			}
		)


# Distant buildings use a shared silhouette instead of individual windows and signs.
func building_lod(obj, kind):
	var floors = obj.sections.size()
	var key = "far" + kind
	if not art.cache.has(key):
		art.begin()
		var height = 4 * floors
		art.part(
			Vector3.UP * height * .5, Vector3(20, height, 19), "5886ac" if floors > 3 else "e68b67"
		)
		for i in floors:
			art.part(Vector3.UP * (i * 4 + 3.75), Vector3(20.5, .44, 19.5), CREAM)
		if kind == "House":
			art.part(Vector3.UP * (height + 1), Vector3(17, 2, 19), "ac4940")
		art.finish(key)
	obj.proxy = art.place(obj.node, art.cache[key])
	obj.proxy.visibility_range_begin = 90
	obj.proxy.visibility_range_begin_margin = 3
	for section in obj.sections:
		section.visibility_parent = section.get_path_to(obj.proxy)
		for child in section.get_children():
			if child is GeometryInstance3D:
				child.visibility_range_end = 84
