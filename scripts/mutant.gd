extends "res://scripts/giant.gd"

const STATS = {
	"short": "Abomination",
	"name": "The Abomination",
	"health": 145,
	"speed": 5.5,
	"strength": 13,
	"stamina": 80,
	"height": 15,
	"special": "Mutant Roar",
	"attack": "roar",
	"button": "ROAR"
}
const HIDE = "653994"
const DARK = "261842"
const ACID = "baff39"
const TEETH = "fffadb"
const SCALE = "9647ca"
const VENOM = "16e685"
var jaw


# An open base sits inside the body. A six-sided taper gives each claw,
# spine and fang its own faceted silhouette for just six triangles.
func spike(a, origin, tip, radius, colour):
	var axis = (tip - origin).normalized()
	var u = axis.cross(Vector3.UP if abs(axis.y) < .9 else Vector3.RIGHT).normalized()
	var v = axis.cross(u)
	var base = Color(colour).srgb_to_linear()
	var p = origin + u * radius
	for i in range(1, 7):
		var angle = TAU * i / 6
		var q = origin + (u * cos(angle) + v * sin(angle)) * radius
		var normal = (q - p).cross(tip - p).normalized()
		for point in [p, tip, q]:
			a.surface.set_normal(normal)
			a.surface.set_color(base if point == tip else base.darkened(.23))
			a.surface.add_vertex(point)
		p = q


func build(a):
	add_child(body)
	a.begin()
	a.part(Vector3(0, 2, 0), Vector3(9, 8, 6), HIDE, true)
	a.part(Vector3(0, 5.4, 1), Vector3(7, 6, 6), HIDE, true)
	a.part(Vector3(0, 1.74, 2.04), Vector3(6.15, 5.37, 2.29), SCALE, true)
	a.part(Vector3(0, 6, 3.31), Vector3(4.71, 3.91, 1.97), DARK, true)
	a.part(Vector3(0, 6, 3.6), Vector3(3.7, 3, 1.6), ACID, true)
	a.part(Vector3(0, 6.05, 4.25), Vector3(1.92, 2.43, .53), VENOM, true)
	a.part(Vector3(-.27, 6.53, 4.61), Vector3(.54, .56, .23), TEETH, true)
	a.part(Vector3(0, 6, 4.48), Vector3(.87, 2, .31), DARK, true)
	a.part(Vector3(0, 3.5, 3.29), Vector3(5.27, 2.49, 1.94), DARK, true)
	for tooth in [-1, 0, 1]:
		var x = tooth * .91
		spike(a, Vector3(x, 4.61, 3.94), Vector3(x, 3.94, 4.43), .37, TEETH)
	for i in 5:
		var p = Vector3(0, .74 + i * 1.52, [-2.7, -2.86, -2.51, -1.71, -1.18][i])
		a.part(p, Vector3(2.24, 1.81, 2.19), DARK, true)
		spike(a, p, p + Vector3(0, 1.21, -2.39), 1.04, ACID if i % 2 else VENOM)
	for s in [-1, 1]:
		spike(a, Vector3(s * 2.16, 6.91, 1), Vector3(s * 3.36, 9.74, .42), 1.08, ACID)
		a.part(Vector3(s * 1.37, 7.37, 3.76), Vector3(3.02, .68, .89), DARK, true, s * .45)
		spike(a, Vector3(s * 1.63, 4.47, 3.5), Vector3(s * 1.72, 3.16, 4.78), .57, TEETH)
		for i in 2:
			a.part(Vector3(s * (2.3 + .38 * i), 5.26 + .62 * i, 3.12 - .26 * i),
				Vector3.ONE * (.46 - .12 * i), VENOM, true)
		for i in 3:
			a.part(Vector3(s * 2.17, 1 + i, -2.41), Vector3(2.4, .66, .81), DARK, false, s * .35)
			a.part(Vector3(s * 2.17, 1 + i, -2.81), Vector3(1.81, .24, .19), VENOM, false, s * .35)
	a.place(body, a.finish("mutant"))
	a.begin()
	a.part(Vector3.ZERO, Vector3(5.6, 1.55, 2.4), HIDE, true)
	for s in [-1, 1]:
		spike(a, Vector3(s * .49, .41, .86), Vector3(s * .49, 1.03, 1.32), .29, TEETH)
	a.part(Vector3.ZERO, Vector3(4.68, 1.01, 2.61), SCALE, true)
	jaw = a.place(body, a.finish("jaw"), Vector3(0, 3.35, 3.3))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -2, 0), Vector3(3.7, 7, 3.7), HIDE, true)
		a.part(Vector3(0, 1, 0), Vector3.ONE * 4, DARK, true)
		spike(a, Vector3(s * .57, 2, 0), Vector3(s * 2.44, 4.34, -.4), 1.02, ACID)
		spike(a, Vector3(s * 1.19, 1, 0), Vector3(s * 3.49, 2.08, -.59), .88, VENOM)
		band(a, Vector3(0, -2.83, 0), Vector3(4.04, 1.24, 3.95), DARK)
		band(a, Vector3(0, -2.83, 0), Vector3(4.08, .32, 3.99), VENOM)
		a.part(Vector3(0, -5, .4), Vector3.ONE * 4, HIDE, true)
		for i in 3:
			a.part(Vector3(i - 1, -5.3, 1.57), Vector3(1.34, 2.11, 1.61), SCALE, true)
			spike(a, Vector3(i - 1, -5.48, 2.13), Vector3((i - 1) * 1.27, -7.22, 2.8), .57, ACID)
			a.part(Vector3(i - 1, -5.17, -1.13), Vector3(.66, 1.32, .61), SCALE, true)
		arms.append(a.place(body, a.finish("claw" + str(s)), Vector3(s * 4.32, 3.9, 0)))
		a.begin()
		a.part(Vector3(0, -1.5, 0), Vector3(3.5, 5.5, 3.5), DARK, true)
		a.part(Vector3(0, -4.3, .5), Vector3(3.5, 2.4, 5), HIDE, true)
		for i in 3:
			spike(a, Vector3(i - 1, -4.45, 2.08), Vector3((i - 1) * 1.34, -5.36, 3.54), .59, ACID)
		band(a, Vector3(0, -5.01, .5), Vector3(3.31, .69, 4.67), DARK)
		legs.append(a.place(body, a.finish("mutant_leg"), Vector3(s * 1.86, -.5, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -6, 1)


func animate(dt, pace, action, progress, carrying):
	super.animate(dt, pace, action, progress, carrying)
	var roar = sin(PI * progress) if action == "roar" else 0.
	jaw.position.y = 3.35 - roar * 1.6
	if action == "roar":
		body.rotation.x = -.55 * roar
		body.rotation.y = .13 * sin(progress * TAU * 5)
		arms[0].rotation.z -= roar * 1.6
		if not carrying:
			arms[1].rotation.z += roar * 1.6
