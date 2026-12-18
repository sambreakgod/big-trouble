extends RefCounted

const INK = "1a2d4a"
const RED = "ea3456"
const GOLD = "ffca35"
const WHITE = "fff1ca"
var wheel


func station(art):
	if art.cache.has("forecourt"):
		return art.cache.forecourt
	art.begin()
	art.part(Vector3(0, 2, -6), Vector3(19, 4, 6), WHITE)
	art.part(Vector3(0, 2, -2.9), Vector3(17, 2, .3), INK)
	art.part(Vector3(0, 5, 2), Vector3(21, 1, 15), RED)
	art.part(Vector3(0, 4.56, 2), Vector3(21.2, .32, 15.2), GOLD)
	for x in [-7, 0, 7]:
		art.part(Vector3(x, 2.3, 1), Vector3(.72, 4.6, .72), INK)
		art.part(Vector3(x, 1.37, 3.5), Vector3(2.2, 2.74, 1.66), RED)
		art.part(Vector3(x, 1.84, 4.35), Vector3(1.75, .8, .16), WHITE)
		art.part(Vector3(x + .97, 1.66, 4.33), Vector3(.28, 1.45, .22), INK)
	return art.finish("forecourt")


func clocktower(city, p):
	var a = city.art
	var tower = city.building(p, "Office", "df9650", "Little Ben")
	tower.secret = "Tea Time"
	var top = tower.sections.back()
	if not a.cache.has("clock"):
		a.begin()
		a.part(Vector3.UP * 8, Vector3(12, 9, 12), INK)
		for i in 6:
			a.part(Vector3.UP * (13 + i * 1.26), Vector3(14 - i * 2, 1.35, 14 - i * 2), "318683")
		a.part(Vector3.UP * 21, Vector3(1, 5, 1), GOLD)
		for s in [-1, 1]:
			a.part(Vector3(0, 8, 6 * s), Vector3(8, 8, .75), WHITE, true)
			a.part(Vector3(0, 9.26, 6.43 * s), Vector3(.44, 3, .2), INK)
			a.part(Vector3(1, 8, 6.43 * s), Vector3(2.5, .44, .2), INK)
			a.part(Vector3(6 * s, 8, 0), Vector3(.75, 8, 8), WHITE, true)
			a.part(Vector3(6.43 * s, 9.26, 0), Vector3(.2, 3, .44), INK)
			a.part(Vector3(6.43 * s, 8, 1), Vector3(.2, .44, 2.5), INK)
		a.finish("clock")
	a.place(top, a.cache.clock)
	tower.height = 40
	return tower


func big_wheel(city, p):
	var a = city.art
	wheel = city.create("Wheel", p, 10, 65)
	wheel.secret = "Wheel Deal"
	wheel.height = 26
	var n = wheel.node
	for s in [-1, 1]:
		var support = a.block(n, Vector3(s * 3.6, 7, -1.2), Vector3(1.36, 16, 1.8), INK)
		support.rotation.z = s * .49
	a.block(n, Vector3(0, 3, 2), Vector3(19, 3, .55), RED)
	a.sign_text(n, "Bottoms Up!", Vector3(0, 3, 2.34), 2.4)
	if not a.cache.has("ride"):
		a.begin()
		for i in 16:
			var angle = TAU * i / 16
			var dir = Vector3(cos(angle), sin(angle), 0)
			a.part(dir * 10, Vector3(.65, 4.25, .68), WHITE, false, angle)
			a.part(dir * 5, Vector3(10, .21, .28), GOLD, false, angle)
			if i % 2 == 0:
				a.part(dir * 10, Vector3(2.8, 2.74, 2.5), RED if i % 4 == 0 else "22c6db", true)
		a.part(Vector3.ZERO, Vector3(4, 4, 4), GOLD, true)
		a.finish("ride")
	wheel.ride = a.place(n, a.cache.ride, Vector3.UP * 14)


func tick(dt):
	if wheel != null and wheel.hp > 0:
		wheel.ride.rotation.z += dt * .22
