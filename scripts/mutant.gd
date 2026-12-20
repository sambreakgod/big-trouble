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
var jaw


func build(a):
	add_child(body)
	a.begin()
	a.part(Vector3(0, 2, 0), Vector3(9, 8, 6), HIDE, true)
	a.part(Vector3(0, 5.4, 1), Vector3(7, 6, 6), HIDE, true)
	a.part(Vector3(0, 6, 3.6), Vector3(3.7, 3, 1.6), ACID, true)
	a.part(Vector3(0, 6, 4.38), Vector3(.87, 2, .31), DARK, true)
	a.part(Vector3(0, 3.9, 3.4), Vector3(5, 2, 1.4), DARK, true)
	for i in 5:
		a.part(Vector3(0, 1 + i * 1.5, -3.1 + i * .24), Vector3(1.4, 1.1, 2.6), ACID, true)
	for s in [-1, 1]:
		a.part(Vector3(s * 2.6, 7.2, .5), Vector3(1.3, 4, 1.6), ACID, true, -s * .61)
		a.part(Vector3(s * 1.6, 4.15, 4), Vector3(.8, 1.4, .7), "fffadb", true)
		for i in 3:
			a.part(Vector3(s * 2, 1 + i, -2.5), Vector3(2, .42, .7), DARK, false, s * .35)
	a.place(body, a.finish("mutant"))
	a.begin()
	a.part(Vector3.ZERO, Vector3(5.6, 1.55, 2.4), HIDE, true)
	for i in 3:
		a.part(Vector3(i - 1, .7, .8), Vector3(.57, .83, .5), "fffadb", true)
	jaw = a.place(body, a.finish("jaw"), Vector3(0, 3.35, 3.3))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -2, 0), Vector3(3.7, 7, 3.7), HIDE, true)
		a.part(Vector3(0, 1, 0), Vector3.ONE * 4, DARK, true)
		a.part(Vector3(0, 2.6, 0), Vector3(1.6, 3, 1.6), ACID, true, -s * .5)
		a.part(Vector3(0, -5, .4), Vector3.ONE * 4, HIDE, true)
		for i in 3:
			a.part(Vector3(i - 1, -5.6, 2), Vector3(.62, 1.8, .85), ACID, true)
		arms.append(a.place(body, a.finish("claw" + str(s)), Vector3(s * 4.32, 3.9, 0)))
		a.begin()
		a.part(Vector3(0, -1.5, 0), Vector3(3.5, 5.5, 3.5), DARK, true)
		a.part(Vector3(0, -4.3, .5), Vector3(3.5, 2.4, 5), HIDE, true)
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
