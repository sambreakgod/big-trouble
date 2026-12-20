extends "res://scripts/giant.gd"

const STATS = {
	"name": "Toddler Terror",
	"health": 80,
	"speed": 8,
	"strength": 8,
	"stamina": 140,
	"height": 15,
	"special": "Temper Tantrum",
	"attack": "tantrum",
	"button": "FUSS"
}
const SUIT = "0bbac1"
const FACE = "ffb47d"
const INK = "39233e"
const SUN = "ffce25"


func build(a):
	add_child(body)
	a.begin()
	# Starry sleepsuit, hood and bear ears.
	a.part(Vector3(0, 1.5, 0), Vector3(7, 7, 6), SUIT, true)
	a.part(Vector3(0, 1, 2.5), Vector3(4, 4, 1), "fff0c5", true)
	a.part(Vector3(0, 5.3, 0), Vector3(8, 7, 7), SUIT, true)
	a.part(Vector3(0, 5.1, 1.5), Vector3(7, 6, 5), FACE, true)
	for s in [-1, 1]:
		a.part(Vector3(3 * s, 8, 0), Vector3.ONE * 2, SUIT, true)
		a.part(Vector3(3 * s, 8, .6), Vector3.ONE * 1.3, SUN, true)
		a.part(Vector3(1.3 * s, 5.5, 3.77), Vector3(.7, 1, .5), INK, true)
		a.part(Vector3(1.3 * s, 6.25, 3.6), Vector3(1.6, .28, .4), INK, false, s * .32)
		a.part(Vector3(2 * s, 4.6, 3.47), Vector3(1.1, .64, .4), "ff7476", true)
		a.part(Vector3(s * 2, 6, -2.96), Vector3.ONE * .64, SUN, false, .78)
	# Dummy and a gold star on the back.
	a.part(Vector3(0, 4, 4), Vector3(3, 1.9, 1), "fd4860", true)
	a.part(Vector3(0, 4, 4.5), Vector3.ONE * 1.2, SUN, true)
	for i in 5:
		var angle = TAU * i / 5
		a.part(
			Vector3(-sin(angle), 1.4 + cos(angle), -2.89),
			Vector3(1.15, 2.15, .45),
			SUN,
			true,
			angle
		)
	a.place(body, a.finish("cub"))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.5, 0), Vector3(2.5, 5, 2.5), SUIT, true)
		a.part(Vector3(0, -3, 0), Vector3(2.6, .85, 2.6), SUN, true)
		a.part(Vector3(0, -4, .4), Vector3.ONE * 2.6, FACE, true)
		arms.append(a.place(body, a.finish("cub_arm"), Vector3(s * 3.45, 2.6, 0)))
		a.begin()
		a.part(Vector3(0, -1.7, 0), Vector3(3, 5, 3), SUIT, true)
		a.part(Vector3(0, -4, .65), Vector3(3.2, 2, 4.3), SUN, true)
		legs.append(a.place(body, a.finish("cub_leg"), Vector3(s * 1.59, -1, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -4, 1)


func animate(dt, pace, action, progress, carrying):
	super.animate(dt, pace, action, progress, carrying)
	if action == "tantrum":
		var bounce = abs(sin(4 * PI * progress))
		body.position.y += bounce * 3
		body.rotation.z = .18 * sin(4 * PI * progress)
		for i in 2:
			legs[i].rotation.x = (2 * i - 1) * sin(4 * PI * progress)
			if i == 0 or not carrying:
				arms[i].rotation.z = (2 * i - 1) * (.4 + 2.4 * bounce)
	elif action == "":
		body.rotation.z += sin(clock) * pace * .12
