extends "res://scripts/giant.gd"

const STATS = {
	"attack": "flop",
	"button": "FLOP",
	"name": "Big Barry",
	"health": 100,
	"strength": 10,
	"speed": 7,
	"stamina": 100,
	"height": 15,
	"special": "Belly Flop"
}
const SKIN = "ffac73"
const HAIR = "522336"
const WHITE = "fff7dc"
const BLUE = "16378b"
const RED = "ed2445"
const INK = "271b39"


# Barry's sailor tattoo faces the chase camera.
func tattoo(a):
	var heart = PackedVector2Array([
		Vector2(0, 1.02), Vector2(.56, 1.46), Vector2(1.16, 1.46),
		Vector2(1.69, 1.05), Vector2(1.77, .38), Vector2(1.46, -.29),
		Vector2(0, -1.63), Vector2(-1.46, -.29), Vector2(-1.77, .38),
		Vector2(-1.69, 1.05), Vector2(-1.16, 1.46), Vector2(-.56, 1.46)
	])
	patch(a, Vector3(0, 3.24, -2.74), heart, INK, .62)
	for i in heart.size():
		heart[i] *= .88
	patch(a, Vector3(0, 3.24, -3.06), heart, RED, .07)
	a.part(Vector3(0, 3.17, -3.11), Vector3(3.8, 1.07, .18), INK)
	a.part(Vector3(0, 3.17, -3.22), Vector3(3.57, .86, .08), WHITE)
	for side in [-1, 1]:
		# Block lettering, with the two Ms flanking the U.
		var x = .98 * side
		for s in [-1, 1]:
			a.part(Vector3(x + s * .33, 3.17, -3.28), Vector3(.17, .64, .08), INK)
			a.part(Vector3(x + s * .16, 3.25, -3.28), Vector3(.16, .46, .08), INK, false, -s * .69)
		a.part(Vector3(.26 * side, 3.17, -3.28), Vector3(.17, .64, .08), INK)
	a.part(Vector3(0, 2.93, -3.28), Vector3(.62, .16, .08), INK)


func build(a):
	add_child(body)
	body.position.y = 6
	a.begin()
	a.part(Vector3(0, 3, 0), Vector3(7.5, 7, 5.9), SKIN, true)
	a.part(Vector3(0, 2, 0.85), Vector3(8, 6.1, 6.5), SKIN, true)
	a.part(Vector3(0, 1.7, 4.08), Vector3(.32, .26, .15), "b45145", true)
	a.part(Vector3(0, -.15, .26), Vector3(7.6, 3.7, 6.3), WHITE, true)
	band(a, Vector3(0, .15, .26), Vector3(7.88, .69, 6.7), BLUE)
	band(a, Vector3(0, .46, .26), Vector3(7.92, .16, 6.74), RED)
	star(a, Vector3(0, .05, 3.59), .63, WHITE)
	tattoo(a)
	a.part(Vector3(0, 6.8, .44), Vector3(5.2, 4.7, 4.45), SKIN, true)
	a.part(Vector3(0, 8.33, 0), Vector3(4.84, 2.25, 4.33), SKIN, true)
	a.part(Vector3(0, 5.69, 1.6), Vector3(4.35, 2.35, 3.1), "f89564", true)
	a.part(Vector3(0, 7.24, -.68), Vector3(5.4, 2.96, 3.29), HAIR, true)
	# Tri-colour terry headband, tied in a knot at the back.
	band(a, Vector3(0, 8.18, .07), Vector3(5.08, .87, 4.7), WHITE, -.055)
	band(a, Vector3(0, 8.21, .07), Vector3(5.13, .42, 4.77), RED, -.055)
	band(a, Vector3(0, 8.56, .07), Vector3(5.18, .21, 4.81), BLUE, -.055)
	a.part(Vector3(-1.39, 8.19, -2.04), Vector3(1.13, 1.11, 1.15), RED, true)
	for i in 2:
		var z = -2.08 - .27 * i
		var angle = .65 - .72 * i
		a.part(Vector3(-2.43, 7.56 + .72 * i, z), Vector3(2.4, .69, .22), RED, false, angle)
		a.part(Vector3(-3.16 - .22 * i, 6.99 + 1.36 * i, z), Vector3(.23, .69, .24), WHITE, false, angle)
	a.part(Vector3(0, 6.73, 2.8), Vector3(1.26, .89, .96), "fc8057", true)
	a.part(Vector3(0, 5.53, 3.12), Vector3(2.32, .87, .35), INK, true, -.08)
	a.part(Vector3(.24, 5.23, 3.24), Vector3(1.02, .25, .12), RED, true, -.08)
	a.part(Vector3(-.12, 5.68, 3.31), Vector3(1.59, .33, .09), WHITE, false, -.08)
	for s in [-1, 1]:
		a.part(Vector3(s * 2.48, 6.63, .37), Vector3(1, 1.42, 1), "fc865b", true)
		a.part(Vector3(s * 2.26, 7.48, .68), Vector3(.52, 1.45, 1.36), HAIR, true)
		a.part(Vector3(s * .94, 7.05, 2.47), Vector3(1.25, 1.21, .64), WHITE, true)
		a.part(Vector3(s * .78, 7.03, 2.78), Vector3(.52, .68, .25), INK, true)
		a.part(Vector3(s * .78 - .07, 7.17, 2.915), Vector3(.16, .18, .06), WHITE, true)
		a.part(Vector3(s * 1.03, 7.59, 2.7), Vector3(1.63, .36, .34), HAIR, false, s * .31)
		a.part(Vector3(s * .74, 6.16, 3), Vector3(2.06, .79, .73), HAIR, true, -s * .24)
		a.part(Vector3(s * 1.67, 6.01, 2.93), Vector3(1.01, .43, .42), HAIR, true, s * .39)
		a.part(Vector3(s * .94, 6.28, 3.31), Vector3(.8, .12, .09), "8c4036", true, -s * .28)
		for i in 3:
			a.part(
				Vector3(s * (1.03 + i * .26), 5.4 + i * .12, 2.88 - i * .12),
				Vector3(.09, .21, .12),
				HAIR
			)
	a.place(body, a.finish("torso"))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.28, 0), Vector3(2.98, 5.33, 2.94), SKIN, true)
		band(a, Vector3(0, -2.25, .08), Vector3(3.01, 1.12, 3.15), BLUE)
		band(a, Vector3(0, -2.25, .08), Vector3(3.05, .69, 3.19), WHITE)
		band(a, Vector3(0, -2.25, .08), Vector3(3.09, .36, 3.23), RED)
		a.part(Vector3(0, -3.78, .37), Vector3(2.76, 2.85, 2.83), SKIN, true)
		a.part(Vector3(-s * .99, -3.4, 1), Vector3(1, 1.4, 1.1), "f38d60", true)
		for i in 3:
			a.part(Vector3((i - 1) * .71, -4.18, 1.35), Vector3(.82, 1.25, .86), SKIN, true)
		var arm = a.place(body, a.finish(str("arm", s)), Vector3(s * 3.62, 4.48, 0))
		arms.append(arm)
		a.begin()
		a.part(Vector3(0, -1.4, 0), Vector3(2.92, 4.66, 3), SKIN, true)
		a.part(Vector3(0, -3.46, 0), Vector3(2.38, 3.59, 2.46), WHITE, true)
		band(a, Vector3(0, -2.53, 0), Vector3(2.98, .69, 3.03), WHITE)
		band(a, Vector3(0, -2.48, 0), Vector3(3.03, .23, 3.07), BLUE)
		a.part(Vector3(0, -4.34, .73), Vector3(2.67, 1.91, 4.31), WHITE, true)
		a.part(Vector3(0, -4.38, 1.91), Vector3(2.5, 1.65, 2.52), RED, true)
		band(a, Vector3(0, -5, .77), Vector3(2.79, .48, 4.68), BLUE)
		band(a, Vector3(0, -4.87, .77), Vector3(2.82, .19, 4.7), WHITE)
		a.part(Vector3(0, -4.16, -1.12), Vector3(1.36, 1.08, .51), RED)
		a.part(Vector3(0, -4.1, -1.41), Vector3(.35, 1.07, .15), WHITE)
		for i in 2:
			a.part(Vector3(0, -3.51 + .03 * i, 1.48 + .5 * i), Vector3(1.36, .29, .21), WHITE)
		legs.append(a.place(body, a.finish("leg"), Vector3(s * 1.79, -.66, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -5, 1)
