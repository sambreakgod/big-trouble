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
const CREAM = "fff0c5"
const PIPING = "086684"
const ROSE = "fa4059"


func build(a):
	add_child(body)
	a.begin()
	# Starry sleepsuit, hood and bear ears.
	a.part(Vector3(0, 1.5, 0), Vector3(7, 7, 6), SUIT, true)
	a.part(Vector3(0, 1, 2.5), Vector3(4.63, 4.47, 1.44), CREAM, true)
	for i in 3:
		a.part(Vector3(0, .25 + .72 * i, 3.21), Vector3(.38, .38, .22), PIPING, true)
	a.part(Vector3(0, 5.3, 0), Vector3(8, 7, 7), SUIT, true)
	a.part(Vector3(0, 5.13, 1.2), Vector3(7.64, 6.38, 4.8), PIPING, true)
	a.part(Vector3(0, 5.1, 1.5), Vector3(7, 6, 5), FACE, true)
	for s in [-1, 1]:
		a.part(Vector3(3 * s, 8, 0), Vector3(2.58, 2.61, 1.98), SUIT, true)
		a.part(Vector3(3 * s, 8, .37), Vector3(1.97, 1.96, 1.74), PIPING, true)
		a.part(Vector3(3 * s, 8, .9), Vector3(1.5, 1.45, .94), SUN, true)
		a.part(Vector3(1.3 * s, 5.5, 3.77), Vector3(.7, 1, .5), INK, true)
		a.part(Vector3(1.3 * s - .12, 5.68, 4.01), Vector3(.27, .27, .14), CREAM, true)
		a.part(Vector3(1.3 * s, 6.25, 3.6), Vector3(1.6, .28, .4), INK, false, s * .32)
		a.part(Vector3(2 * s, 4.6, 3.47), Vector3(1.1, .64, .4), "ff7476", true)
		star(a, Vector3(s * 2.62, 6.09, -2.45), .53, CREAM)
	# Strawberry curl, dummy and a three-dimensional ring.
	a.part(Vector3(-.24, 7.47, 2.88), Vector3(1.61, .84, 1.15), "d5552b", true, .33)
	a.part(Vector3(.39, 7.63, 2.96), Vector3(1.25, .62, .94), "ff8138", true, .82)
	a.part(Vector3(0, 4, 4), Vector3(3, 1.9, 1), ROSE, true)
	a.part(Vector3(0, 4, 4.5), Vector3.ONE * 1.2, SUN, true)
	for i in 12:
		var angle = TAU * i / 12
		a.part(Vector3(-.69 * sin(angle), 3.29 + .69 * cos(angle), 4.89),
			Vector3(.44, .25, .31), CREAM, false, angle)
	# Sewn star on the back of the hood and a fluffy tail.
	star(a, Vector3(0, 5.41, -3.18), 2.42, PIPING, 1.06)
	star(a, Vector3(0, 5.41, -3.69), 2.12, SUN, .26)
	for s in [-1, 1]:
		a.part(Vector3(s * .48, 5.57, -3.87), Vector3(.22, .49, .22), INK, true)
		a.part(Vector3(s * .64, 5.17, -3.87), Vector3(.48, .21, .16), ROSE, true)
		a.part(Vector3(s * 1.85, 1, -2.51), Vector3(.49, .49, .42), CREAM, false, .78)
	a.part(Vector3(0, .24, -2.77), Vector3.ONE * 2.01, CREAM, true)
	a.place(body, a.finish("cub"))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.5, 0), Vector3(2.5, 5, 2.5), SUIT, true)
		band(a, Vector3(0, -2.81, 0), Vector3(2.57, .83, 2.57), SUN)
		band(a, Vector3(0, -2.64, 0), Vector3(2.61, .2, 2.61), PIPING)
		star(a, Vector3(0, -1.24, -1.23), .68, CREAM)
		a.part(Vector3(-s * .88, -3.94, 1.31), Vector3.ONE * 1.09, FACE, true)
		a.part(Vector3(0, -4, .4), Vector3.ONE * 2.6, FACE, true)
		arms.append(a.place(body, a.finish("cub_arm"), Vector3(s * 3.45, 2.6, 0)))
		a.begin()
		a.part(Vector3(0, -1.7, 0), Vector3(3, 5, 3), SUIT, true)
		a.part(Vector3(0, -4, .65), Vector3(3.2, 2, 4.3), SUN, true)
		band(a, Vector3(0, -4.73, .65), Vector3(3, .45, 4.15), PIPING)
		for toe in 3:
			a.part(Vector3((toe - 1) * .75, -3.88, 2.25), Vector3(.87, 1.09, 1.04), CREAM, true)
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
