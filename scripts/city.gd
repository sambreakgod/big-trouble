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
var facades = preload("res://scripts/facades.gd").new()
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
var fleet = preload("res://scripts/fleet.gd").new()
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
	if kind == "Petrol":
		var forecourt = art.place(obj.node, sights.station(art))
		obj.sections.append(forecourt)
		art.sign_text(forecourt, "FUELISH", Vector3(0, 5.18, 9.58), 1.27)
		return obj
	# Attach a small contact shadow to the building so it vanishes on collapse.
	if not art.cache.has("footprint"):
		art.begin()
		art.paint(Vector3(.11, .29, -.11), Vector3(21.54, 0, 20.54), "817980")
		art.paint(Vector3(.31, .3, -.31), Vector3(20.8, 0, 19.8), "55566c")
		art.finish("footprint")
	art.place(obj.node, art.cache.footprint).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint_id = maxi(0, PALETTE.find(colour))
	for i in floors:
		var level = facades.level(art, kind, colour, paint_id, i, floors, sign_name)
		obj.sections.append(art.place(obj.node, level, Vector3.UP * i * 4))
	if sign_name != "":
		var label = art.sign_text(obj.sections[0], sign_name, Vector3(0, 5.16, 10.47), 2.13)
		var width = label.font.get_string_size(sign_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
		label.pixel_size = minf(label.pixel_size, 18.55 / width)
		if kind == "Shop":
			shop_count += 1
	return obj


func prop(kind, p):
	var obj = create(kind, p, 9 if kind == "Bridge" else 1.6, 6)
	var n = obj.node
	var model = art.place(n, sights.furniture(art, kind))
	if kind != "Bridge":
		model.visibility_range_end = 110
	match kind:
		"Tree":
			model.rotation.y = p.x * .13 + p.z * .21
			model.scale.y = 1 + .16 * sin(p.x + p.z * .63)
		"Billboard", "Stop":
			var stop = kind == "Stop"
			if not stop:
				# Face diagonally into the junction, clear of the shop awning.
				n.rotation.y = -.83
			var label = art.sign_text(
				n, "BUS STOP" if stop else "BUY MORE\nSOCKS",
				Vector3(0, 4.65 if stop else 4.36, .36), .77 if stop else 1.04
			)
			label.visibility_range_end = 78
		"Bridge":
			obj.hp = 30
			obj.max_hp = 30
			obj.height = 8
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
	# Preserve the traffic seed by drawing once for each civilian vehicle.
	var variant = 0 if enemy else rng.randi() % 7
	if kind == "Train":
		variant = int(p.x == RAILS[1])
	fleet.mount(art, obj, variant)
	return obj


func generate(a, traffic, crowd):
	art = a
	rng.seed = 138
	streets.draw_town(self, art, RAILS)
	for x in range(-6, 6):
		for z in range(-6, 6):
			var p = Vector3(40 * x + 20, 0, 40 * z + 20)
			var d = district(p)
			art.place(self, streets.pavement(art, d == 3), p)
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
			var paint_id = rng.randi() % 7
			var building_obj = building(p, kind, PALETTE[paint_id], title)
			building_obj.hall = title == SHOPS[6]
			if kind != "Petrol":
				building_lod(building_obj, kind, paint_id)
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
		fleet.pedestrian(art, n, i % 7)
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
func building_lod(obj, kind, paint_id):
	var mesh = facades.silhouette(art, kind, PALETTE[paint_id], paint_id, obj.sections.size())
	obj.proxy = art.place(obj.node, mesh)
	obj.proxy.visibility_range_begin = 90
	obj.proxy.visibility_range_begin_margin = 3
	# Cull a whole block before the far plane cuts the tower diagonally.
	obj.proxy.visibility_range_end = art.far_clip - 25.0
	for section in obj.sections:
		section.visibility_parent = section.get_path_to(obj.proxy)
		for child in section.get_children():
			if child is GeometryInstance3D:
				child.visibility_range_end = 84
