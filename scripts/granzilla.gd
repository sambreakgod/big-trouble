extends "res://scripts/giant.gd"

const STATS = {
	"attack": "hurricane",
	"button": "SPIN",
	"name": "Granzilla",
	"health": 85,
	"strength": 9,
	"speed": 6,
	"stamina": 125,
	"height": 15,
	"special": "Handbag Hurricane"
}
const ROBE = "7230a2"
const TRIM = "ff5493"
const WOOL = "fff1e2"
const SKIN = "ffb78c"
const FRAME = "432048"
const GOLD = "ffbc22"
const JAM = "a41754"
var bag


func build(a):
	add_child(body)
	body.position.y = 6
	a.begin()
	a.part(Vector3(0, 1, 0), Vector3(7, 9, 5.6), ROBE, true)
	a.part(Vector3(0, -1.5, 0), Vector3(7.7, 4.5, 6), ROBE, true)
	band(a, Vector3(0, .15, 0), Vector3(7.31, .66, 5.99), TRIM)
	band(a, Vector3(0, -.16, 0), Vector3(7.32, .14, 6.01), JAM)
	a.part(Vector3(0, .1, 2.8), Vector3(.52, 5.1, .45), TRIM)
	a.part(Vector3(0, 6, .55), Vector3(5.1, 4.8, 4.5), SKIN, true)
	a.part(Vector3(0, 6.62, -.46), Vector3(5.77, 5.0, 4.45), WOOL, true)
	# Two crossed knitting needles pin the bun.
	a.part(Vector3(0, 7.87, -1.72), Vector3(3.68, 3.26, 3.49), WOOL, true)
	for s in [-1, 1]:
		a.part(Vector3(s * .53, 8.16, -2.32), Vector3(.19, 5.41, .19), FRAME, false, -s * .93)
		a.part(Vector3(s * 2.69, 9.76, -2.32), Vector3.ONE * .63, GOLD, true)
		a.part(Vector3(s * 1.03, .36, -3), Vector3(2.17, 1.19, .88), TRIM, true, s * .32)
		a.part(Vector3(s * .66, -.66, -2.98), Vector3(.57, 2.36, .31), TRIM, false, s * .47)
	a.part(Vector3(0, .17, -3.39), Vector3.ONE * 1.08, JAM, true)
	for i in 6:
		var angle = TAU * i / 6
		a.part(Vector3(sin(angle) * .72, 7.8 + cos(angle) * .72, -3.32),
			Vector3(.91, 1.34, .51), TRIM, true, -angle)
	a.part(Vector3(0, 7.8, -3.63), Vector3.ONE * .94, GOLD, true)
	a.part(Vector3(0, 5.96, 2.8), Vector3(1, .23, .3), FRAME)
	a.part(Vector3(0, 5.4, 2.94), Vector3(.97, .84, 1.16), "fe846a", true)
	a.part(Vector3(0, 2.16, 2.96), Vector3(1.43, 1.43, .31), GOLD, true)
	a.part(Vector3(0, 2.16, 3.16), Vector3(.73, .73, .18), JAM, false, PI / 4)
	a.part(Vector3(0, 4.68, 2.42), Vector3(1.15, .51, .53), "b31d54", true)
	for s in [-1, 1]:
		a.part(Vector3(s * 1.15, 3.33, 2.12), Vector3(1.1, 4.35, 1), TRIM, false, -s * .52)
		a.part(Vector3(s * 2.35, 5, .95), Vector3(.68, .88, .68), "ffcf35", true)
		a.part(Vector3(s * 1.1, 6, 2.55), Vector3(2.24, 1.94, .64), FRAME, true)
		a.part(Vector3(s * 1.1, 6, 2.75), Vector3(1.88, 1.52, .61), "d7fffd", true)
		a.part(Vector3(s * .92, 5.93, 3.05), Vector3(.52, .75, .19), FRAME, true)
		a.part(Vector3(s * .92 - .1, 6.12, 3.15), Vector3(.19, .23, .1), WOOL, true)
		a.part(Vector3(s * 1.93, 6.61, 2.65), Vector3(.89, .47, .36), FRAME, false, s * .68)
		a.part(Vector3(s * 1.08, 6.64, 3), Vector3(1.69, .29, .24), FRAME, false, s * .36)
		for i in 4:
			var angle = s * (.25 + i * .54)
			a.part(
				Vector3(sin(angle) * 2.34, 6.2 + cos(angle) * 1.86, 1.38),
				Vector3(1.52, 1.46, 1.4),
				WOOL,
				true
			)
			if i < 3:
				a.part(Vector3(s * 2.22, i * .88 + 1.16, -2.01), Vector3(.46, .46, .48), TRIM, true)
	a.place(body, a.finish("gran"))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.4, 0), Vector3(2.6, 5.3, 2.6), ROBE, true)
		band(a, Vector3(0, -2.9, 0), Vector3(2.6, 1.04, 2.6), TRIM)
		band(a, Vector3(0, -3.11, 0), Vector3(2.65, .22, 2.65), WOOL)
		a.part(Vector3(s * .63, -3.93, .93), Vector3(.64, .64, .64), GOLD, true)
		a.part(Vector3(0, -3.95, .25), Vector3(2.01, 2.14, 2), SKIN, true)
		arms.append(a.place(body, a.finish("sleeve"), Vector3(s * 3.37, 4, 0)))
		a.begin()
		a.part(Vector3(0, -2.6, 0), Vector3(1.88, 5, 1.94), WOOL, true)
		a.part(Vector3(0, -4.92, .65), Vector3(3.25, 1.98, 4.47), TRIM, true)
		band(a, Vector3(0, -5.64, .65), Vector3(3.05, .38, 4.32), JAM)
		a.part(Vector3(0, -4.33, 1.75), Vector3(1.51, 1.45, 1.5), WOOL, true)
		legs.append(a.place(body, a.finish("slipper"), Vector3(s * 1.66, 0, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -5, 1)
	a.begin()
	for s in [-1, 1]:
		a.part(Vector3(s * .81, -1, 0), Vector3(.32, 2, .33), FRAME)
	a.part(Vector3(0, -2.65, 0), Vector3(4.66, 3.09, 2.11), "b42152")
	a.part(Vector3(0, -1.62, 0), Vector3(4.92, .93, 2.35), "ed3a69")
	a.part(Vector3(0, -2, 0), Vector3(1.07, .93, 2.61), GOLD)
	a.part(Vector3(0, -2, 0), Vector3(.4, .4, 2.72), FRAME, false, PI / 4)
	for side in [-1, 1]:
		a.part(Vector3(side * 1.85, -2.71, 0), Vector3(.24, 2.96, 2.25), FRAME)
		a.part(Vector3(side * 1.84, -3.78, 0), Vector3(.88, .69, 2.38), GOLD)
		a.part(Vector3(side * .81, -1.12, 0), Vector3(.58, .42, .72), GOLD)
	bag = a.place(arms[0], a.finish("handbag"), Vector3(0, -4.1, .24))


func animate(dt, pace, action, progress, carrying):
	super.animate(dt, pace, action, progress, carrying)
	body.rotation.x += .1
	bag.rotation.x = .25 * sin(clock)
	if action == "hurricane":
		body.rotation.y = TAU * 3 * progress
		body.rotation.z = .14 * sin(TAU * progress)
		arms[0].rotation = Vector3(0, 0, -1.55)
		if not carrying:
			arms[1].rotation.z = 1.36
		bag.rotation.x = 0
