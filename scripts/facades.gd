extends RefCounted

# One indexed surface per breakable floor. Window panes, frames and reflections
# are flat decals so a whole row costs about as much as the old box windows.
const INK = "152743"
const IVORY = "ffedcb"
const GLASS = ["257292", "2989a0", "246186", "48b8bd", "226387", "ffc263", "297694"]
const BRICK = ["c95947", "e89353", "aa5044", "c65b42", "d9724d", "b95044", "e38d57"]
const CANOPY = ["d93249", "e85b32", "078b8a", "bd3261", "6652a4", "ca3641", "1672b0"]
const FRONTAGES = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT]


func level(a, kind, colour, paint_id, index, count, title):
	var ground = index == 0
	var roof = index == count - 1
	var signed_front = ground and title != ""
	var clock = roof and title == "Little Ben"
	var glazed = kind in ["Office", "Tower"]
	var shift = (index % 3) * 2 if glazed else 0
	var key = str("level/", kind, colour, ground, roof, signed_front, clock, shift)
	if a.cache.has(key):
		return a.cache[key]
	var wall = BRICK[paint_id] if kind in ["House", "Depot"] else colour
	a.begin()
	a.part(Vector3.UP * 2, Vector3(20, 4, 19), INK if glazed else wall)
	a.part(Vector3.UP * 3.56, Vector3(20.23, .38, 19.23), wall if glazed else "813942")
	a.part(Vector3.UP * 3.87, Vector3(20.63, .26, 19.63), IVORY)
	if ground:
		a.part(Vector3.UP * .31, Vector3(20.34, .62, 19.34), INK)
	for face in 4:
		var n = FRONTAGES[face]
		var right = Vector3.UP.cross(n)
		var half_span = 10.0 if face % 2 == 0 else 9.5
		var origin = n * (19.54 - half_span)
		var entry = ground and face % 2 == 0
		var seed_value = paint_id + face * 2 + int(ground) + int(roof) * 3 + shift
		if entry and kind == "Depot":
			shutters(a, origin, right, n)
		else:
			for bay in range(-2, 3):
				if entry and bay == 0:
					continue
				var center = origin + right * (half_span * .379 * bay) + Vector3.UP * 1.99
				window(a, center, right, n, glazed, (bay + 2 + seed_value) % 7)
			if entry:
				entrance(a, origin, right, n, kind, CANOPY[paint_id])
		if glazed:
			for side in [-1, 1]:
				var post = origin + right * (half_span - .27) * side
				a.quad(post + Vector3.UP * 1.69, right * .52, Vector3.UP * 3.38, wall)
	if signed_front:
		a.part(Vector3(0, 5.19, 10.03), Vector3(19.94, 3.05, .68), INK)
		a.part(Vector3(0, 6.63, 10.09), Vector3(20.18, .19, .85), "ffd062")
		for side in [-1, 1]:
			a.part(Vector3(9.73 * side, 5.18, 10.38), Vector3(.22, 2.63, .1), "ff9950")
	if roof:
		match kind:
			"House":
				gable(a, wall, paint_id)
			"Station", "Depot":
				sheds(a, kind == "Station")
			_:
				flat_roof(a, kind, paint_id, clock)
	return a.finish(key)


func window(a, center, right, n, glazed, variant):
	var up = Vector3.UP
	var w = 3.43 if glazed else 2.27
	var h = 2.76 if glazed else 2.12
	if not glazed:
		a.quad(center, right * (w + .4), up * (h + .42), IVORY)
		a.quad(center + n * .04, right * (w + .13), up * (h + .17), INK)
	if variant == 5:
		a.lit_quad(center + n * .08, right * w, up * h, GLASS[variant])
	else:
		a.quad(center + n * .08, right * w, up * h, GLASS[variant])
	# A dark transom, angled reflection and the occasional lit window.
	var trim = INK if glazed else IVORY
	a.quad(center + n * .12 + up * (h * .24), right * w, up * .14, trim)
	if variant in [0, 1, 3]:
		var shine = "7bd7d9" if variant == 3 else "4ca4b6"
		a.quad(center + n * .1 - right * .29, right * .42, up * h + right * 1.2, shine)
	if not glazed:
		a.quad(center + n * .12, right * .14, up * h, trim)


func entrance(a, origin, right, n, kind, accent):
	var up = Vector3.UP
	var door = origin + up * 1.86
	a.quad(door + n * .15, right * 3.31, up * 3.28, IVORY)
	a.quad(door + n * .19, right * 2.91, up * 3.25, INK)
	if kind == "House":
		a.quad(door + n * .22, right * 2.39, up * 3.05, accent)
		a.quad(door + n * .26 + up * .66, right * 1.65, up * .88, "8dd7e0")
		a.quad(door + n * .26 - up * .36, right * .96, up * .19, "ffcb41")
	else:
		for s in [-1, 1]:
			a.quad(door + n * .22 + right * .66 * s, right * 1.13, up * 2.65, "346181")
			a.quad(door + n * .26 + right * .23 * s, right * .12, up * .81, "ffcd53")
	if kind == "Shop":
		# Sloped candy-stripe awning and a matching hanging valance.
		for stripe in range(-6, 7):
			var fabric = accent if stripe % 2 == 0 else IVORY
			var start = origin + right * stripe * 1.5
			a.quad(start + up * 3.29 + n * 1.27, right * 1.5, up * .87 - n * 2.54, fabric)
			a.quad(start + up * 2.61 + n * 2.54, right * 1.5, up * .5, fabric)
	else:
		a.part(origin + up * 3.44 + n * .98, Vector3(5.4, .34, 2.11), IVORY)
		a.part(origin + up * 3.21 + n * 1.3, Vector3(5.05, .15, 1.39), accent)


func shutters(a, origin, right, n):
	for s in [-1, 1]:
		var c = origin + right * 4.62 * s + Vector3.UP * 1.88
		a.quad(c + n * .15, right * 7.85, Vector3.UP * 3.3, INK)
		a.quad(c + n * .19, right * 7.24, Vector3.UP * 2.9, "54758d")
		for slot in [-1, 0, 1]:
			a.quad(c + n * .23 + Vector3.UP * slot * .71, right * 7.24, Vector3.UP * .13, INK)
		for i in range(-3, 4):
			a.quad(c + n * .23 - Vector3.UP * 1.26 + right * i, right * .5,
				Vector3.UP * .36 + right * .26, "ffbd35")


func gable(a, wall, variant, distant = false):
	var eaves = 8.0 if distant else 4.0
	var slate = "394367" if variant % 2 else "953d45"
	# End walls and two pitched planes meet along a ridge. Unlike box steps
	# these catch the sun differently on each side of the street.
	for s in [-1, 1]:
		var n = Vector3.BACK * s
		var base = n * 9.51 + Vector3.UP * eaves
		a.surface.set_color(Color(wall).srgb_to_linear())
		a.surface.set_normal(n)
		var end_edge = Vector3.RIGHT * 10 * s
		for point in [base - end_edge, base + Vector3.UP * 4.26, base + end_edge]:
			a.surface.add_vertex(point)
		var pitch = Vector3(10.52 * s, -4.31, 0)
		var top = Vector3.UP * (eaves + 4.23)
		a.quad(top + pitch * .5, pitch, Vector3.FORWARD * s * 20.1, slate)
		if distant:
			continue
		var vent = base + Vector3.UP * 1.55 + n * .05
		a.quad(vent, Vector3.RIGHT * s * 2.81, Vector3.UP * 1.83, IVORY)
		a.quad(vent + n * .05, Vector3.RIGHT * s * 2.3, Vector3.UP * 1.37, INK)
		a.quad(vent + n * .09, Vector3.RIGHT * s * 2.3, Vector3.UP * .18, "ab715e")
		for j in range(1, 4):
			a.quad(top + pitch * j * .25 + Vector3.UP * .045, pitch * .024,
				Vector3.FORWARD * s * 20.1, "30324b" if variant % 2 else "78333c")
		for end in [-1, 1]:
			var fascia = top + pitch * .5 + Vector3.BACK * end * 10
			a.part(fascia, Vector3(11.43, .33, .22), IVORY, false, -s * .39)
	if distant:
		a.part(Vector3(4, 11.49, -4.9), Vector3(2.1, 4.8, 2), wall)
		return
	a.part(Vector3.UP * 8.25, Vector3(.62, .42, 20.22), "bf563c")
	a.part(Vector3(4, 7.49, -4.9), Vector3(2.1, 3.96, 2), wall)
	a.part(Vector3(4, 9.46, -4.9), Vector3(2.44, .38, 2.3), IVORY)
	for s in [-1, 1]:
		a.part(Vector3(4 + .54 * s, 10.02, -4.9), Vector3(.69, .97, .68), "ad4d40")


func sheds(a, station):
	var steel = "246d75" if station else "43516a"
	a.part(Vector3.UP * 4.33, Vector3(20.2, .73, 19.2), steel)
	for i in [-1, 0, 1]:
		var p = Vector3(6.45 * i, 4.28, 0)
		a.part(p, Vector3(5.5, 2.24, 18.8), INK)
		a.part(p + Vector3.UP * 1.36, Vector3(6.51, .42, 19.34), steel, false, -.22)
		var roof = p + Vector3.UP * 1.36 + Vector3.UP.rotated(Vector3.BACK, -.22) * .25
		var pitch = Vector3.RIGHT.rotated(Vector3.BACK, -.22) * 4.97
		for j in range(-2, 3):
			a.quad(roof + Vector3.BACK * j * 3.57, pitch, Vector3.FORWARD * 3.25,
				"52aec0" if station else "8099a9")


func flat_roof(a, kind, variant, clock):
	a.part(Vector3.UP * 4.09, Vector3(20.31, .33, 19.28), "3c4d67")
	a.paint(Vector3.UP * 4.28, Vector3(17.6, 0, 16.54), "627789")
	for s in [-1, 1]:
		a.part(Vector3(s * 9.85, 4.35, 0), Vector3(.54, .57, 19.3), IVORY)
		a.part(Vector3(0, 4.35, s * 9.42), Vector3(19.22, .57, .46), IVORY)
	if clock:
		return
	# Air-con with a dark footprint, twin fans and trunking visible from above.
	a.paint(Vector3(-4.42, 4.32, -4.37), Vector3(7.76, 0, 4.57), INK)
	a.part(Vector3(-5, 5.05, -4), Vector3(6.15, 1.67, 3.44), "b1c6ca")
	a.part(Vector3(-5, 5.89, -4), Vector3(6.41, .19, 3.71), IVORY)
	for x in [-6.43, -3.57]:
		a.paint(Vector3(x, 6.03, -4), Vector3(2.4, 0, 2.43), INK)
		for i in [-1, 0, 1]:
			a.paint(Vector3(x, 6.07, -4 + i * .57), Vector3(2.37, 0, .24), "74889a")
	a.part(Vector3(-6, 4.7, .36), Vector3(1.29, .77, 6.22), "9baaac")
	if kind == "Tower":
		a.part(Vector3(2, 5.63, 2), Vector3(10.69, 3.12, 8.92), INK)
		a.part(Vector3(2, 6, 2), Vector3(10.85, 1.18, 9.07), "39aec2")
		a.part(Vector3(2, 7.24, 2), Vector3(11, .4, 9.23), IVORY)
	if kind != "Shop" or variant % 2 == 0:
		var foot = Vector3(4.7, 7.46 if kind == "Tower" else 4.27, 2)
		a.part(foot + Vector3.UP * .68, Vector3(2.34, 1.4, 2.34), INK)
		a.part(foot + Vector3.UP * 3.71, Vector3(.38, 6.19, .38), "cf4146")
		for i in [2, 4, 6]:
			a.part(foot + Vector3.UP * i, Vector3(.4, .91, .4), IVORY)
		a.part(foot + Vector3.UP * 7.02, Vector3(.79, .65, .79), "ff3e43")


# Keep the windows and roofline visible through the switch to a single distant mesh.
func silhouette(a, kind, colour, paint_id, floors):
	var key = "far/" + kind + colour
	if a.cache.has(key):
		return a.cache[key]
	var glazed = kind in ["Tower", "Office"]
	var wall = BRICK[paint_id] if kind in ["House", "Depot"] else colour
	var height = 4 * floors
	a.begin()
	a.part(Vector3.UP * height * .5, Vector3(20, height, 19), wall)
	for i in floors:
		for n in FRONTAGES:
			var right = Vector3.UP.cross(n)
			var depth = 10.05 if n.x != 0 else 9.55
			var center = n * depth + Vector3.UP * (i * 4 + 2)
			a.quad(center, right * 18.33, Vector3.UP * (3.1 if glazed else 2.2), "245974")
			a.quad(center + Vector3.UP * 1.85, right * 19.8, Vector3.UP * .3, IVORY)
	if kind == "House":
		gable(a, wall, paint_id, true)
	else:
		a.part(Vector3.UP * (height + .24), Vector3(20.6, .49, 19.6), "466073")
		if glazed:
			a.part(Vector3.UP * (height + 1.74), Vector3(8, 3, 6), INK)
			a.part(Vector3.UP * (height + 5), Vector3(.5, 5, .5), IVORY)
	return a.finish(key)
