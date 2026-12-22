extends RefCounted

# Local +Z points towards the windscreen. All the paintwork and hardware are
# baked together. Even a double-decker with two rows of windows is one draw.
const INK = "16243c"
const RUBBER = "11192e"
const GLASS = "175276"
const SKY = "68dded"
const CHROME = "aacee2"
const CREAM = "fff0cb"
const RED = "e63442"
const GOLD = "ffbd2f"
const HI_VIS = "f2ff44"
const BLUE = "1360d9"
const ARMY = "55775e"
const PAINT = ["ff6245", "ffbb19", "0ac9b2", "ff6287", "916ae8", "f39243", "238ade"]
const SKIN = ["f5a671", "ac5a37", "ffc79a", "7c4435"]
const HAIR = ["432637", "ffd15a", "cc542a", "241e34", "d7e7ef"]
var drum


func mount(a, obj, variant):
	var kind = obj.kind
	var key = "fleet:" + kind
	if kind in ["Car", "Train"]:
		key += str(variant)
	if not a.cache.has(key):
		a.begin()
		match kind:
			"Car", "Police":
				car(a, variant, kind == "Police")
			"Bus", "Train":
				passenger(a, kind == "Train", variant == 1)
			"Truck", "Tanker":
				lorry(a, kind == "Tanker")
			"Tank", "Armour":
				armour(a, kind == "Tank")
			"Robot":
				robot(a)
			"Officer":
				person(a, 0, true)
			"Helicopter":
				helicopter(a)
			"Jet":
				jet(a)
			"Roadblock":
				barricade(a)
		a.finish(key)
	a.place(obj.node, a.cache[key])
	if kind == "Helicopter":
		if not a.cache.has("rotor"):
			a.begin()
			a.part(Vector3.ZERO, Vector3(12, .18, .64), INK)
			a.part(Vector3.ZERO, Vector3(.64, .18, 12), INK)
			for s in [-1, 1]:
				a.part(Vector3(s * 5.7, 0, 0), Vector3(.6, .21, .68), GOLD)
				a.part(Vector3(0, 0, s * 5.7), Vector3(.68, .21, .6), GOLD)
			a.finish("rotor")
		obj.rotor = a.place(obj.node, a.cache.rotor, Vector3.UP * 4.58)


# A low-sided cylinder for tyres, hubcaps and the fuel barrel. The source is
# one metre along Y, rotated onto the axle or along the length of the lorry.
func cylinder(a, p, diameter, length, colour, longitudinal = false):
	if drum == null:
		var mesh = CylinderMesh.new()
		mesh.height = 1
		mesh.radial_segments = 10
		mesh.rings = 0
		drum = mesh.surface_get_arrays(0)
	var rotation = Basis(Vector3.RIGHT if longitudinal else Vector3.BACK, PI * .5)
	var size = Vector3(diameter, length, diameter)
	var tint = Color(colour).srgb_to_linear()
	for i in drum[Mesh.ARRAY_INDEX]:
		a.surface.set_color(tint)
		a.surface.set_normal(rotation * drum[Mesh.ARRAY_NORMAL][i])
		a.surface.add_vertex(p + rotation * (drum[Mesh.ARRAY_VERTEX][i] * size))


func wheels(a, axles, x, d, hub):
	for z in axles:
		for s in [-1, 1]:
			var p = Vector3(x * s, d * .5, z)
			cylinder(a, p, d, .53, RUBBER)
			cylinder(a, p + Vector3.RIGHT * s * .27, d * .57, .11, hub)


# Dark low-slung undercarriage keeps vehicles grounded without dynamic shadows.
func chassis(a, length, width, y, colour):
	# One-sided contact patch tucked close to the sill, invisible from below
	# when the player lifts the vehicle.
	a.paint(Vector3.UP * .14, Vector3(width + .55, 0, length + .22), "242740")
	a.part(Vector3.UP * .38, Vector3(width - .14, .5, length - .32), RUBBER)
	a.part(Vector3.UP * 1.08, Vector3(width, 1.19, length), colour)
	for s in [-1, 1]:
		var z = s * length * .5
		a.part(Vector3(0, .66, z), Vector3(width + .08, .26, .23), INK)
		a.part(Vector3(0, .7, z + s * .13), Vector3(.76, .22, .04), CREAM if s == 1 else GOLD)
		for side in [-1, 1]:
			var lamp = Vector3(side * (width * .5 - .41), y, z)
			a.part(lamp, Vector3(.65, .41, .12), INK)
			if s == 1:
				a.lit_quad(lamp + Vector3.BACK * .075, Vector3.RIGHT * .56, Vector3.UP * .32, "fff5a1")
			else:
				a.quad(lamp + Vector3.FORWARD * .075, Vector3.LEFT * .56, Vector3.UP * .32, "ff3548")


# Sloped glass cut from a unit box, with the normals matching the rake.
func windscreen(a, depth, rake):
	var box = a.cache[a.cube]
	var tint = Color(GLASS).srgb_to_linear()
	for i in box[Mesh.ARRAY_INDEX]:
		var v = box[Mesh.ARRAY_VERTEX][i] * Vector3(2.32, .84, depth)
		var n = box[Mesh.ARRAY_NORMAL][i]
		if v.y < 0:
			v.z += signf(v.z) * rake
		n.y += absf(n.z) * rake / .84
		a.surface.set_color(tint)
		a.surface.set_normal(n.normalized())
		a.surface.add_vertex(Vector3(0, 2.05, -.22) + v)
	for s in [-1, 1]:
		var z = -.22 + s * (depth * .5 + rake * .26 + .02)
		a.quad(Vector3(0, 2.25, z), Vector3.RIGHT * 2.32 * s, Vector3(0, .2, -.2 * s * rake / .84), SKY)
		var highlight = Vector3.FORWARD * s * (depth + .5 * rake)
		a.quad(Vector3(1.17 * s, 2.25, -.22), highlight, Vector3.UP * .2, SKY)


func car(a, variant, police):
	var colour = "eff9ff" if police else PAINT[variant]
	var short_cab = not police and variant % 2 == 0
	var cab = 1.98 if short_cab else 2.56
	chassis(a, 4.55, 2.54, 1.22, colour)
	wheels(a, [-1.35, 1.35], 1.21, 1.21, CHROME)
	a.part(Vector3(0, 1.2, 2.29), Vector3(1.01, .32, .1), INK)
	windscreen(a, cab, .26 if short_cab else .58)
	a.part(Vector3(0, 2, -.47), Vector3(2.39, .91, .16), INK)
	a.part(Vector3(0, 2.5, -.22), Vector3(2.43, .22, cab + .14), CREAM)
	for s in [-1, 1]:
		a.part(Vector3(1.38 * s, 1.81, .72), Vector3(.42, .29, .29), INK)
		if short_cab:
			a.part(Vector3(.46 * s, 1.67, 1.56), Vector3(.29, .03, 1.41), CREAM)
			a.part(Vector3(.46 * s, 2.62, -.22), Vector3(.29, .04, cab), colour)
	if police:
		a.part(Vector3.UP * 1.26, Vector3(2.59, .59, 4.51), BLUE)
		for i in 4:
			a.part(Vector3(0, 1.26, i * 1.13 - 1.98), Vector3(2.63, .62, .56), HI_VIS)
		a.part(Vector3.UP * 2.71, Vector3(2.21, .22, .57), INK)
		for s in [-1, 1]:
			a.part(Vector3(.64 * s, 2.96, 0), Vector3(.84, .34, .52), BLUE)
			a.part(Vector3(.64 * s, 3.14, 0), Vector3(.64, .05, .41), SKY)


func passenger(a, train, express):
	var colour = RED
	if train:
		colour = "019785" if express else "1165b6"
	var trim = GOLD if train else CREAM
	var height = 3.77 if train else 4.82
	chassis(a, 8.18, 2.86, 1.21, trim if train else colour)
	if train:
		for z in [-2.61, 2.61]:
			a.part(Vector3(0, .44, z), Vector3(3, .62, 2.56), RUBBER)
			for s in [-1, 1]:
				var axle = Vector3(1.5 * s, .52, z)
				cylinder(a, axle + Vector3.BACK * .68, .75, .13, "52617c")
				cylinder(a, axle - Vector3.BACK * .68, .75, .13, "52617c")
	else:
		wheels(a, [-2.63, 2.63], 1.34, 1.37, CHROME)
	a.part(Vector3(0, (height + 1.57) * .5, 0), Vector3(2.86, height - 1.57, 8.18), colour)
	a.part(Vector3.UP * 1.61, Vector3(2.91, .16, 8.22), trim)
	for y in [2.54] if train else [2.32, 3.92]:
		a.part(Vector3.UP * y, Vector3(2.92, 1.14, 7.75), GLASS)
		a.part(Vector3.UP * (y + .35), Vector3(2.94, .22, 7.75), SKY)
		for z in [-2.48, -.81, .81, 2.48]:
			a.part(Vector3(0, y, z), Vector3(2.98, 1.17, .15), INK)
		for z in [-3.19, 0, 3.19]:
			for s in [-1, 1]:
				var pane = Vector3(s * 1.47, y - .11, z)
				a.lit_quad(pane, Vector3.FORWARD * 1.11 * s, Vector3.UP * .76, "226489")
		for side in [-1, 1]:
			a.part(Vector3(0, y, 4.1 * side), Vector3(2.53, 1.14, .08), GLASS)
			a.part(Vector3(0, y + .35, 4.1 * side), Vector3(2.53, .2, .12), SKY)
	if train:
		a.part(Vector3.UP * 1.06, Vector3(2.92, .7, 7.96), colour)
		a.part(Vector3(0, 2.11, 4.03), Vector3(2.89, 2.67, .13), GOLD)
		a.part(Vector3(0, .71, 4.29), Vector3(.68, .43, .52), INK)
		a.part(Vector3(0, 3.44, 4.11), Vector3(.74, .34, .13), INK)
		a.lit_quad(Vector3(0, 3.44, 4.19), Vector3.RIGHT * .46, Vector3.UP * .2, CREAM)
		a.part(Vector3(0, 1.21, 4.14), Vector3(2.29, .45, .19), INK)
		for s in [-1, 1]:
			a.lit_quad(Vector3(.83 * s, 1.22, 4.25), Vector3.RIGHT * .48, Vector3.UP * .3, CREAM)
		for z in [-2.4, 2.4]:
			a.part(Vector3(0, 2.16, z), Vector3(3, 2.58, .77), GOLD)
			a.part(Vector3(0, 2.6, z), Vector3(3.04, .88, .5), INK)
	else:
		a.part(Vector3.UP * 3.11, Vector3(2.95, .31, 8.24), trim)
		a.part(Vector3(-1.46, 1.69, 1.67), Vector3(.14, 2.6, 1.02), INK)
		for z in [1.46, 1.89]:
			a.quad(Vector3(-1.55, 2.19, z), Vector3.BACK * .33, Vector3.UP * 1.26, GLASS)
		a.part(Vector3(0, 3.11, 4.16), Vector3(2.14, .42, .14), INK)
		for i in 4:
			a.lit_quad(Vector3(.63 - i * .42, 3.11, 4.25), Vector3.RIGHT * .31, Vector3.UP * .17, GOLD)
	var roof = colour
	if train:
		roof = CREAM if express else CHROME
	a.part(Vector3.UP * height, Vector3(2.94, .25, 8.23), roof)
	for z in [-1.86, 1.86]:
		a.part(Vector3(0, height + .16, z), Vector3(1.84, .16, 1.2), INK)
		if train:
			for vent in range(-2, 3):
				a.part(Vector3(0, height + .29, z + vent * .22), Vector3(1.6, .19, .11), CHROME)
		else:
			a.part(Vector3(0, height + .26, z), Vector3(1.57, .07, .93), CHROME)


func lorry(a, fuel):
	var colour = RED if fuel else ARMY
	chassis(a, 8.26, 2.89, 1.16, colour)
	wheels(a, [-3, -1.42, 2.89], 1.41, 1.47, CHROME)
	a.part(Vector3(0, 2.54, 2.98), Vector3(2.86, 1.85, 2.3), colour)
	a.part(Vector3(0, 2.65, 3.22), Vector3(2.91, 1.07, 1.87), GLASS)
	a.part(Vector3(0, 2.97, 3.22), Vector3(2.94, .24, 1.91), SKY)
	a.part(Vector3(0, 1.49, 4.13), Vector3(1.41, .75, .18), INK)
	if fuel:
		cylinder(a, Vector3(0, 2.84, -1.23), 3.27, 5.51, CREAM, true)
		for z in [-3.28, .82]:
			cylinder(a, Vector3(0, 2.84, z), 3.32, .41, RED, true)
		a.part(Vector3(0, 4.46, -1.23), Vector3(.89, .28, .89), INK)
		for s in [-1, 1]:
			var loc = Vector3(1.66 * s, 2.84, -1.23)
			a.quad(loc, Vector3(0, .7, -.7 * s), Vector3(0, .7, .7 * s), "ff642c")
			var mark = loc + Vector3.RIGHT * s * .02
			a.quad(mark + Vector3.UP * .11, Vector3.FORWARD * s * .16, Vector3.UP * .46, INK)
			a.quad(mark - Vector3.UP * .27, Vector3.FORWARD * s * .16, Vector3.UP * .16, INK)
	else:
		a.part(Vector3(0, 2.66, -1.23), Vector3(3, 2.63, 5.52), "97ad70")
		for z in [-3.48, -1.23, 1.02]:
			a.part(Vector3(0, 2.66, z), Vector3(3.06, 2.7, .28), ARMY)


func armour(a, tank):
	var colour = ARMY if tank else "41668c"
	chassis(a, 7.1, 3.6, 1.31, colour)
	if tank:
		for s in [-1, 1]:
			a.part(Vector3(1.61 * s, .79, 0), Vector3(.98, 1.5, 7), RUBBER)
			a.part(Vector3(1.61 * s, 1.54, 0), Vector3(1.03, .26, 7.26), colour)
		wheels(a, [-2.57, -.86, .86, 2.57], 1.89, 1.33, "80966c")
	else:
		wheels(a, [-2.46, 0, 2.46], 1.73, 1.91, CHROME)
		a.part(Vector3(0, 1.97, 2.69), Vector3(2.97, .88, 1.3), GLASS)
	a.part(Vector3(0, 2.05, -.45), Vector3(3.24, 1.59, 3.26), colour)
	a.part(Vector3(0, 2.92, -.45), Vector3(1.64, .23, 1.46), INK)
	a.part(Vector3(0, 2.45, 1), Vector3(1.53, 1.11, .96), "839f8d")
	a.part(Vector3(0, 2.45, 3.54), Vector3(.57, .57, 5.12), INK)
	a.part(Vector3(0, 2.45, 5.87), Vector3(.82, .82, 1.14), colour)
	a.part(Vector3(0, 2.45, 6.46), Vector3(.56, .56, .09), RUBBER)
	a.part(Vector3(0, 2.45, 5.52), Vector3(.85, .85, .23), GOLD)


func helicopter(a):
	a.part(Vector3(0, 2.04, 1.24), Vector3(3.96, 3.42, 6), GOLD, true)
	a.part(Vector3(0, 2.47, 2.37), Vector3(3.76, 2.48, 4.01), GLASS, true)
	a.part(Vector3(0, 2.61, 2.72), Vector3(.22, 2.27, 3.41), INK, true)
	a.part(Vector3(0, 1.01, 3.32), Vector3(.79, .53, .76), CREAM, true)
	a.part(Vector3(0, 2.24, -3.46), Vector3(.83, .88, 5.27), INK)
	a.part(Vector3(0, 2.96, -5.89), Vector3(.49, 2.79, 1.11), GOLD)
	a.part(Vector3(0, 2.3, -4.75), Vector3(3.46, .19, .76), RED)
	a.part(Vector3.UP * 3.64, Vector3(.57, 1.7, .57), INK)
	for s in [-1, 1]:
		a.part(Vector3(1.44 * s, .73, 1.06), Vector3(.19, 1.71, .41), INK, false, s * .4)
		a.part(Vector3(1.77 * s, -.03, 1.06), Vector3(.23, .25, 5.4), INK)
		a.part(Vector3(1.98 * s, 1.48, .31), Vector3(.69, .83, 2.53), ARMY)


func jet(a):
	a.part(Vector3(0, 2.64, 0), Vector3(2.28, 2.14, 11.5), CHROME, true)
	a.part(Vector3(0, 3.38, 1.73), Vector3(1.51, 1.41, 3.21), GLASS, true)
	a.part(Vector3(0, 2.77, -4.1), Vector3(5.47, .26, 1.38), INK)
	for s in [-1, 1]:
		a.part(Vector3(.88 * s, 3.51, -4.08), Vector3(.37, 2.61, 1.62), BLUE, false, -s * .23)
		a.part(Vector3(.89 * s, 2.51, -2.11), Vector3(1.14, 1.17, 5.43), INK)
		a.part(Vector3(.89 * s, 2.51, -4.88), Vector3(.82, .82, .22), "ff6735")
		a.part(Vector3(3.22 * s, 2.52, -.77), Vector3(3.52, .22, 1.66), CHROME)
		a.part(Vector3(2.39 * s, 2.52, .38), Vector3(2.16, .22, .65), CHROME)
		a.part(Vector3(5.1 * s, 2.52, -.77), Vector3(.38, .32, 1.71), BLUE)


func barricade(a):
	for s in [-1, 1]:
		a.part(Vector3(3.46 * s, .29, 0), Vector3(1.22, .58, 2.39), RUBBER)
		a.part(Vector3(3.46 * s, 1.35, 0), Vector3(.52, 2.57, .49), INK)
		a.part(Vector3(3.46 * s, 2.77, 0), Vector3(.68, .48, .55), GOLD)
	a.part(Vector3.UP * 1.65, Vector3(9.48, 1.29, .54), CREAM)
	for i in range(-3, 4):
		a.part(Vector3(i * 1.31, 1.65, 0), Vector3(.62, 1.34, .59), RED, false, -.42)


func robot(a):
	a.part(Vector3.UP * 6.33, Vector3(5.71, 5.4, 4.02), "4c637e")
	a.part(Vector3.UP * 7.44, Vector3(6, 2.66, 4.44), GOLD)
	a.part(Vector3.UP * 10.53, Vector3(4.38, 3.46, 3.86), INK)
	a.part(Vector3.UP * 12.14, Vector3(4.58, .52, 4.08), GOLD)
	a.part(Vector3(0, 10.86, 1.96), Vector3(3.55, .8, .25), "ff2448")
	a.part(Vector3(0, 7.36, 2.28), Vector3(2.57, 1.92, .36), INK)
	a.part(Vector3(0, 7.36, 2.51), Vector3(1.11, 1.11, .13), SKY, false, PI / 4)
	for s in [-1, 1]:
		a.part(Vector3(1.58 * s, 2.09, 0), Vector3(2.29, 4.14, 2.86), INK)
		a.part(Vector3(1.58 * s, .83, .54), Vector3(2.75, 1.62, 4.14), "4c637e")
		a.part(Vector3(1.58 * s, 2.61, 1.41), Vector3(1.92, 1.29, .57), GOLD)
		a.part(Vector3(4 * s, 6.25, 0), Vector3(1.84, 5.57, 2.74), INK)
		a.part(Vector3(4 * s, 8.03, 0), Vector3(2.89, 2.26, 3.84), "4c637e")
		a.part(Vector3(4 * s, 4.1, .55), Vector3(2.72, 2.91, 3.5), GOLD)
		a.part(Vector3(4 * s, 4.65, .55), Vector3(2.78, .54, 3.59), INK)


func pedestrian(a, node, variant):
	var key = "ped" + str(variant)
	if not a.cache.has(key):
		a.begin()
		person(a, variant, false)
		a.finish(key)
	a.place(node, a.cache[key]).visibility_range_end = 76


func person(a, variant, officer):
	var skin = SKIN[variant % SKIN.size()]
	var coat = HI_VIS if officer else PAINT[variant]
	var hair = INK if officer else HAIR[variant % HAIR.size()]
	for s in [-1, 1]:
		a.part(Vector3(s * .19, .35, 0), Vector3(.29, .69, .32), INK)
		a.part(Vector3(s * .19, .11, .08), Vector3(.33, .21, .51), RUBBER)
		a.part(
			Vector3(s * .49, 1.08, 0), Vector3(.23, .74, .34), INK if officer else coat, false, s * .5
		)
		a.part(Vector3(s * .68, .74, 0), Vector3(.24, .26, .32), skin)
		a.part(Vector3(s * .18, 1.89, .39), Vector3(.11, .13, .07), INK)
	a.part(Vector3.UP * 1.03, Vector3(.75, .91, .56), coat)
	a.part(Vector3.UP * 1.83, Vector3(.76, .75, .76), skin)
	a.part(Vector3.UP * 2.19, Vector3(.83, .3, .83), hair)
	a.part(Vector3(0, 1.94, -.34), Vector3(.83, .5, .19), hair)
	if officer:
		a.part(Vector3.UP * 1.04, Vector3(.78, .21, .59), INK)
		a.part(Vector3.UP * 2.1, Vector3(1, .09, 1), INK)
		a.part(Vector3.UP * 2.38, Vector3(.72, .27, .72), INK)
		a.part(Vector3(0, 2.32, .42), Vector3(.21, .21, .1), GOLD, false, PI / 4)
	elif variant % 2 == 0:
		a.part(Vector3(0, 2.32, .13), Vector3(.89, .22, 1.16), coat)
	else:
		a.part(Vector3.UP * 1.39, Vector3(.82, .25, .66), CREAM)
