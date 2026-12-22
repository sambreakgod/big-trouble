extends RefCounted

const INK = "1a2d4a"
const RED = "ea3456"
const GOLD = "ffca35"
const WHITE = "fff1ca"
const FACES = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT]
var wheel


func station(a):
	if a.cache.has("forecourt"):
		return a.cache.forecourt
	a.begin()
	a.part(Vector3(0, 2, -6), Vector3(19, 4, 6), WHITE)
	a.part(Vector3(0, 2, -2.9), Vector3(17, 2, .3), INK)
	for i in range(-3, 4):
		a.lit_quad(Vector3(2.3 * i, 2, -2.71), Vector3.RIGHT * 2.05, Vector3.UP * 1.75, "73bcca")
	a.part(Vector3(0, 5.1, 2), Vector3(21, 1.33, 15), RED)
	a.part(Vector3(0, 4.45, 2), Vector3(21.2, .32, 15.2), GOLD)
	a.part(Vector3(0, 5.81, 2), Vector3(21.3, .19, 15.3), WHITE)
	a.paint(Vector3(0, 5.93, 2), Vector3(20.28, 0, 14.4), RED)
	for i in [-1, 0, 1]:
		var x = i * 7
		a.quad(Vector3(x, 6, 2), Vector3.RIGHT * 3, Vector3(3.8, 0, -14.4), GOLD)
		a.part(Vector3(x, 2.3, 1), Vector3(.72, 4.6, .72), INK)
		a.part(Vector3(x, 1.37, 3.5), Vector3(2.2, 2.74, 1.66), RED)
		a.part(Vector3(x, 1.84, 4.35), Vector3(1.75, .8, .16), WHITE)
		a.part(Vector3(x + .97, 1.66, 4.33), Vector3(.28, 1.45, .22), INK)
		a.lit_quad(Vector3(x, 1.84, 4.46), Vector3.RIGHT * 1.51, Vector3.UP * .59, "24506d")
	return a.finish("forecourt")


func clocktower(city, p):
	var a = city.art
	var tower = city.building(p, "Office", "df9650", "Little Ben")
	tower.secret = "Tea Time"
	var top = tower.sections.back()
	if not a.cache.has("clock"):
		a.begin()
		a.part(Vector3.UP * 8.9, Vector3(12, 9.8, 12), INK)
		a.part(Vector3.UP * 4.74, Vector3(12.6, .63, 12.6), GOLD)
		a.part(Vector3.UP * 13.9, Vector3(13.16, .54, 13.16), GOLD)
		for n in FACES:
			var right = Vector3.UP.cross(n)
			var corner = (n + right) * 5.63
			a.part(corner + Vector3.UP * 10, Vector3(1.16, 11.53, 1.16), "d18746")
			a.part(corner + Vector3.UP * 16, Vector3(.73, 1.73, .73), GOLD)
			var base = n * 6.46 + Vector3.UP * 14.17
			triangle(a, base - right * 6.46, Vector3.UP * 22.17, base + right * 6.46, "24847c")
			clock_face(a, n, right)
		a.part(Vector3.UP * 22.5, Vector3(.78, 3.12, .78), GOLD)
		a.finish("clock")
	a.place(top, a.cache.clock)
	tower.height = 40
	return tower


func clock_face(a, n, right):
	# Four o'clock for afternoon tea.
	var center = Vector3.UP * 9.24 + n * 6.08
	disc(a, center, n, 4.24, GOLD)
	disc(a, center + n * .05, n, 3.88, WHITE, true)
	for i in 12:
		var spoke = Vector3.UP.rotated(n, i * TAU / 12)
		a.quad(center + n * .1 + spoke * 3.26, spoke.cross(n) * .27, spoke * .73, INK)
	a.quad(center + n * .15 + Vector3.UP * 1.45, right * .34, Vector3.UP * 3.01, INK)
	var hour = Vector3.UP.rotated(n, -TAU / 3)
	a.quad(center + n * .19 + hour, hour.cross(n) * .45, hour * 2.64, INK)
	disc(a, center + n * .23, n, .41, RED)


func big_wheel(city, p):
	var a = city.art
	wheel = city.create("Wheel", p, 10, 65)
	wheel.secret = "Wheel Deal"
	wheel.height = 26
	var n = wheel.node
	if not a.cache.has("ride"):
		a.begin()
		for s in [-1, 1]:
			a.part(Vector3(s * 3.6, 7, -1.2), Vector3(1.36, 16, 1.8), INK, false, s * .49)
			a.part(Vector3(0, 3 + s * 1.41, 3.75), Vector3(19.15, .21, .33), GOLD)
			for j in 4:
				var bulb = Vector3((6.46 + .79 * j) * s, 3, 3.89)
				a.lit_quad(bulb, Vector3.RIGHT * .39, Vector3.UP * .39, WHITE)
		a.part(Vector3(0, 3, 3.55), Vector3(19, 3, .55), RED)
		a.part(Vector3(0, .68, .97), Vector3(19.43, 1.23, 6.78), INK)
		a.finish("supports")
		a.begin()
		for i in 16:
			var angle = TAU * i / 16
			var dir = Vector3(cos(angle), sin(angle), 0)
			a.part(dir * 10, Vector3(.65, 4.25, .68), WHITE, false, angle)
			a.part(dir * 5, Vector3(10, .21, .28), GOLD, false, angle)
			a.part(dir * 7.75, Vector3(.32, 3.3, .37), RED, false, angle)
			a.lit_quad(dir * 7.75 + Vector3.BACK * .26, Vector3.RIGHT * .39, Vector3.UP * .39, WHITE)
		a.part(Vector3.ZERO, Vector3(4, 4, 3.2), GOLD, true)
		disc(a, Vector3.BACK * 1.62, Vector3.BACK, 1.31, RED)
		disc(a, Vector3.BACK * 1.66, Vector3.BACK, .87, WHITE, true)
		a.finish("ride")
		for colour in [RED, "27c7d5"]:
			a.begin()
			a.part(Vector3.DOWN * 1.25, Vector3(3, 1.13, 2.52), colour)
			a.part(Vector3.DOWN * .14, Vector3(2.7, 1.14, 2.34), INK)
			a.part(Vector3.DOWN * .14, Vector3(.18, 1.14, 2.39), WHITE)
			a.part(Vector3.UP * .58, Vector3(3.08, .35, 2.56), colour)
			a.part(Vector3.DOWN * 1.69, Vector3(3.04, .18, 2.55), GOLD)
			a.finish("cab" + colour)
	a.place(n, a.cache.supports)
	a.sign_text(n, "Bottoms Up!", Vector3(0, 3, 3.89), 2.4)
	wheel.ride = a.place(n, a.cache.ride, Vector3.UP * 14)
	for i in 8:
		var pivot = Vector3.RIGHT.rotated(Vector3.BACK, i * TAU / 8) * 10 + Vector3.BACK * 1.71
		a.place(wheel.ride, a.cache["cab" + (RED if i % 2 else "27c7d5")], pivot)


func tick(dt):
	if wheel != null and wheel.hp > 0:
		wheel.ride.rotation.z += dt * .22
		# A hinged gondola stays vertical as its attachment moves around the rim.
		for cabin in wheel.ride.get_children():
			cabin.rotation.z = -wheel.ride.rotation.z


func disc(a, p, normal, radius, colour, lit = false):
	var tint = Color(colour)
	if lit:
		tint.a = 0.0
	for i in 20:
		var r = Vector3.UP.rotated(normal, TAU * i / 20)
		var s = Vector3.UP.rotated(normal, TAU * (i + 1) / 20)
		triangle(a, p, p + s * radius, p + r * radius, tint)


# Bake each street prop into one mesh and keep the same destructible root.
func furniture(a, kind):
	if a.cache.has(kind):
		return a.cache[kind]
	a.begin()
	match kind:
		"Tree":
			a.part(Vector3.UP * 2, Vector3(.89, 4, .92), "6c3d39")
			a.part(Vector3(0, .53, 0), Vector3(2.23, .54, 2.22), "247664")
			for s in [-1, 1]:
				a.part(Vector3(s * .89, 3.24, 0), Vector3(.45, 2.61, .51), "754735", false, s * -.81)
			crown(a, Vector3(0, 5.73, 0), Vector3(4.59, 5.62, 4.29), "41ae6a")
			crown(a, Vector3(-1.5, 4.54, .48), Vector3(3.28, 3.42, 3.18), "248d6a")
			crown(a, Vector3(1.21, 5.01, .32), Vector3(3.62, 3.63, 3.2), "79ca55")
		"Lamp":
			a.part(Vector3.UP * 3, Vector3(.31, 6, .31), INK)
			a.part(Vector3.UP * 1, Vector3(.69, 1.78, .69), INK)
			a.part(Vector3.UP * 1.86, Vector3(.73, .25, .73), GOLD)
			a.part(Vector3(0, 6, .88), Vector3(.39, .38, 2.11), INK)
			a.part(Vector3(0, 6, 1.92), Vector3(1.43, .46, 2.01), INK)
			for n in FACES:
				var depth = 1.01 if n.z else .72
				a.lit_quad(Vector3(0, 5.91, 1.92) + n * depth,
					Vector3.UP.cross(n) * (1.42 if n.z else 2), Vector3.UP * .25, WHITE)
			a.lit_quad(Vector3(0, 5.76, 1.92), Vector3.RIGHT * 1.4, Vector3.BACK * 2, WHITE)
		"Stop":
			a.part(Vector3.UP * 2.4, Vector3(.27, 4.8, .27), INK)
			a.part(Vector3.UP * 2.03, Vector3(1.07, 1.58, .34), RED)
			a.part(Vector3(0, 1.95, .18), Vector3(.88, 1.17, .09), WHITE)
			for i in 3:
				a.quad(Vector3(0, 1.7 + .24 * i, .25), Vector3.RIGHT * .66, Vector3.UP * .1, INK)
			disc(a, Vector3(0, 4.65, .16), Vector3.BACK, 1.32, RED)
			disc(a, Vector3(0, 4.65, -.16), Vector3.FORWARD, 1.32, RED)
			disc(a, Vector3(0, 4.65, .21), Vector3.BACK, .91, WHITE)
			a.part(Vector3(0, 4.65, .19), Vector3(3.41, 1, .28), INK)
		"Billboard":
			a.part(Vector3.UP * 1.83, Vector3(.46, 3.43, .45), INK)
			a.part(Vector3.UP * 4.41, Vector3(5.31, 4.87, .44), INK)
			a.part(Vector3(0, 4.41, .24), Vector3(4.98, 4.51, .12), RED)
			for s in [-1, 1]:
				a.part(Vector3(0, 4.35 + s * 1.75, .34), Vector3(4.23, .22, .13), GOLD)
		"Statue":
			a.part(Vector3.UP * 1.86, Vector3(4.23, 3.71, 4.23), "827c79")
			a.part(Vector3.UP * 3.87, Vector3(5.06, .56, 5.06), WHITE)
			a.part(Vector3(0, 2, 2.14), Vector3(2.68, 1.49, .13), GOLD)
			a.part(Vector3.UP * 5, Vector3(4.5, 3.11, 3), "28696b", true)
			a.part(Vector3.UP * 6.93, Vector3(3, 3.65, 2.91), "499591", true)
			a.part(Vector3(0, 6.94, 1.43), Vector3(.66, .93, .57), "337575")
			for s in [-1, 1]:
				a.part(Vector3(s * .58, 7.41, 1.29), Vector3(.4, .26, .17), INK)
			# The local students have donated a traffic cone.
			a.part(Vector3.UP * 8.48, Vector3(2.33, .28, 2.33), "f65525")
			for i in 3:
				var w = 1.71 - i * .47
				a.part(Vector3.UP * (8.98 + i * .73), Vector3(w, .74, w), WHITE if i == 1 else "f65525")
		"Bridge":
			a.part(Vector3.UP * 6, Vector3(26, 1.4, 4), "ed5546")
			for s in [-1, 1]:
				a.part(Vector3(11 * s, 3, 0), Vector3(2, 6, 4), WHITE)
				a.part(Vector3(11 * s, 4.75, 0), Vector3(2.42, 1.18, 4.2), INK)
				a.part(Vector3(0, 6.64, 2 * s), Vector3(26, .35, .31), GOLD)
				a.part(Vector3(0, 8.09, 2 * s), Vector3(26, .33, .31), RED)
				for i in range(-8, 8):
					a.part(Vector3(i * 1.62 + .81, 7.38, 2 * s), Vector3(.24, 2.13, .26),
						RED, false, .85 if i % 2 else -.85)
	return a.finish(kind)


func triangle(a, p, q, r, colour):
	a.surface.set_color(Color(colour).srgb_to_linear())
	a.surface.set_normal((r - p).cross(q - p).normalized())
	for v in [p, q, r]:
		a.surface.add_vertex(v)


# Angular clumps with a sunlit crown. Three of these still use fewer triangles
# than a single regular sphere, and the different faces pick up the sunset.
func crown(a, p, size, colour):
	for i in 7:
		var r = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 7)
		var s = Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / 7)
		var top = p + Vector3.UP * size.y * .25
		var mid = top + (r + s) * .25 * size - Vector3.UP * size.y * .25
		triangle(a, top + r * .5 * size, p + Vector3.UP * size.y * .5, top + s * .5 * size, colour)
		a.quad(mid, (s - r) * .5 * size, Vector3.UP * size.y * .5, colour)
		var bottom = p - Vector3.UP * size.y * .25
		triangle(a, bottom + s * .5 * size, p - Vector3.UP * size.y * .5, bottom + r * .5 * size, colour)
