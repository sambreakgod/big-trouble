extends "res://scripts/giant.gd"

const STATS = {
	"attack": "chord",
	"button": "RIFF",
	"name": "The Kong of Rock and Rubble",
	"short": "The Kong",
	"health": 115,
	"strength": 12,
	"speed": 4.5,
	"stamina": 90,
	"height": 15,
	"special": "Power Chord"
}
const WHITE = "fff8ea"
const GOLD = "ffba24"
const FIRE = "ec2449"
const FUR = "703a2a"
const MUZZLE = "ffc485"
const BLACK = "231a31"
const GEM = "0bd9ef"
var tail
var guitar


func build(a):
	add_child(body)
	a.begin()
	# Flared stage suit, raised lapels and a gold belt.
	a.part(Vector3(0, 2, 0), Vector3(7.1, 8.5, 5.1), WHITE, true)
	a.part(Vector3(0, 3.72, 1.8), Vector3(3.55, 4.45, 1.75), FUR, true)
	a.part(Vector3(0, .23, 0), Vector3(6.95, 1.87, 5.23), GOLD, true)
	a.part(Vector3(0, .23, 2.59), Vector3(2.3, 1.34, .46), GOLD)
	a.part(Vector3(0, .23, 2.88), Vector3(.83, .83, .22), FIRE, false, PI / 4)
	for side in [-1, 1]:
		a.part(Vector3(side * 2.8, 5, 0), Vector3(1.3, 3.22, 3.24), WHITE, false, -side * .6)
		a.part(Vector3(side * 1.46, 3.33, 2.26), Vector3(1, 4.82, .63), WHITE, false, -side * .45)
		for j in 5:
			a.part(
				Vector3(side * (.56 + j * .45), 1.57 + .88 * j, 2.62),
				Vector3(.38, .38, .16),
				GOLD if j % 2 else FIRE,
				false,
				PI / 4
			)
			a.part(
				Vector3(side * (.68 + j * .49), 1.15 + .62 * j, -2.55 + .17 * j),
				Vector3(.46, .46, .24),
				GEM if j % 2 else GOLD,
				false,
				PI / 4
			)
	# Sharp embroidered flash and contrast piping on the back.
	var bolt = PackedVector2Array([
		Vector2(-.24, 1.65), Vector2(1.43, 1.65), Vector2(.36, .28),
		Vector2(1.3, .28), Vector2(-1.16, -1.91), Vector2(-.42, -.29),
		Vector2(-1.45, -.29)
	])
	patch(a, Vector3(0, 3.39, -2.43), bolt, BLACK, .59)
	for i in bolt.size():
		bolt[i] *= .79
	patch(a, Vector3(0, 3.39, -2.76), bolt, FIRE, .14)
	band(a, Vector3(0, .09, 0), Vector3(7.1, .62, 5.33), GOLD)
	for side in [-1, 1]:
		a.part(Vector3(side * 2.8, 5, -1.62), Vector3(.34, 3.22, .22), GOLD, false, -side * .6)
	# Round monkey ears, a broad muzzle, shades and a swept-up quiff.
	a.part(Vector3(0, 6.38, .4), Vector3(5.69, 5.08, 4.69), FUR, true)
	for s in [-1, 1]:
		a.part(Vector3(s * 2.94, 6.58, .4), Vector3(2.52, 2.63, 1.47), FUR, true)
		a.part(Vector3(s * 3.07, 6.6, .9), Vector3(1.61, 1.69, .78), "f79668", true)
		a.part(Vector3(s * 1.08, 6.93, 2.08), Vector3(2.62, 2.67, 1.63), MUZZLE, true)
		a.part(Vector3(s * 1.21, 6.87, 2.88), Vector3(2.47, 1.78, .53), GOLD, true)
		a.part(Vector3(s * 1.21, 6.87, 3.02), Vector3(2.17, 1.52, .54), BLACK, true)
		a.part(Vector3(s * 1.21 - .27, 7.08, 3.29), Vector3(.22, .65, .05), GEM, false, -.55)
		a.part(Vector3(s * 1.21 + .09, 7.08, 3.29), Vector3(.11, .65, .05), WHITE, false, -.55)
	a.part(Vector3(0, 6.96, 3), Vector3(1, .28, .26), GOLD)
	a.part(Vector3(0, 5.61, 2.49), Vector3(4.05, 2.48, 2.25), MUZZLE, true)
	a.part(Vector3(0, 6.12, 3.44), Vector3(1.31, .73, .67), BLACK, true)
	a.part(Vector3(0, 5.32, 3.49), Vector3(2.55, .83, .36), BLACK, true, .13)
	a.part(Vector3(0, 5.47, 3.64), Vector3(1.85, .32, .14), WHITE, false, .13)
	a.part(Vector3(0, 8.03, -.03), Vector3(5.82, 2.9, 4.45), BLACK, true)
	a.part(Vector3(.42, 8.55, 1.49), Vector3(5.35, 2.47, 3.2), BLACK, true, .18)
	a.part(Vector3(.79, 8.94, 2.93), Vector3(2.45, .23, .34), "584463", true, .18)
	a.place(body, a.finish("kong"))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.51, 0), Vector3(2.91, 5.72, 2.94), WHITE, true)
		band(a, Vector3(0, -3.16, 0), Vector3(2.91, 1.08, 2.91), GOLD)
		band(a, Vector3(0, -3.31, 0), Vector3(2.97, .26, 2.97), FIRE)
		star(a, Vector3(0, -1.39, -1.52), 1.18, FIRE, .32)
		star(a, Vector3(0, -1.39, -1.72), .72, GOLD, .24)
		a.part(Vector3(0, -4.59, .31), Vector3(2.84, 2.98, 3.21), FUR, true)
		a.part(Vector3(-s * .97, -4.36, 1.25), Vector3(1.18, 1.36, 1.41), MUZZLE, true)
		for j in 4:
			a.part(
				Vector3(0, -j * .74, 1.32),
				Vector3(.48, .48, .39),
				FIRE if j % 2 else GEM,
				false,
				PI / 4
			)
			a.part(Vector3(s * 1.19, -j * .7, -.72), Vector3(.51, .48, .48), GOLD)
		arms.append(a.place(body, a.finish("kong-arm" + str(s)), Vector3(s * 3.86, 4.37, 0)))
		a.begin()
		a.part(Vector3(0, -1.95, 0), Vector3(2.65, 5.1, 2.88), WHITE, true)
		for j in 4:
			a.part(
				Vector3(0, -2.63 - j * .51, 0),
				Vector3(2.35 + j * .29, .61, 2.6 + j * .28),
				WHITE if j < 3 else GOLD
			)
			a.part(
				Vector3(s * (1.19 + j * .145), -2.63 - j * .51, 0),
				Vector3(.18, .62, .62 + j * .32),
				FIRE
			)
		a.part(Vector3(0, -4.82, .64), Vector3(3.12, 1.6, 4.5), GOLD, true)
		band(a, Vector3(0, -5.42, .53), Vector3(3.31, .36, 4.89), BLACK)
		legs.append(a.place(body, a.finish("bell-bottom" + str(s)), Vector3(s * 1.77, -.38, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -5.6, 1)
	a.begin()
	for j in 21:
		var t = j * .244
		var r = 3 - .083 * j
		a.part(
			Vector3(3 - r * cos(t), -r * sin(t), -minf(2, t * 2)),
			Vector3(.96, 1.07, 1),
			FUR if j < 18 else MUZZLE,
			true
		)
	tail = a.place(body, a.finish("curl"), Vector3(0, -.63, -1.84))
	a.begin()
	a.part(Vector3(1.43, 0, 0), Vector3(8, .74, .38), BLACK)
	a.part(Vector3(5.45, 0, 0), Vector3(1.72, 1.28, .57), GOLD)
	for s in [-1, 1]:
		a.part(Vector3(-2, s * .9, -.13), Vector3(4.39, 1.75, .8), BLACK, false, -s * .52)
		a.part(Vector3(-2, s * .9, 0), Vector3(4.23, 1.55, .87), FIRE, false, -s * .52)
		star(a, Vector3(-3.03, s * 1.55, .48), .49, WHITE, .17)
		for i in 3:
			a.part(Vector3(4.82 + i * .57, s * .7, 0), Vector3(.29, .53, .41), WHITE)
	for i in 8:
		a.part(Vector3(.37 + .52 * i, 0, .23), Vector3(.08, .72, .11), WHITE)
	a.part(Vector3(-.29, 0, .39), Vector3(.31, 1.07, .24), GOLD)
	a.part(Vector3(-1.45, 0, .47), Vector3(1.5, 1.1, .14), WHITE)
	for j in 3:
		a.part(Vector3(1.51, .18 * (j - 1), .59), Vector3(6.34, .07, .07), GOLD)
	guitar = a.place(body, a.finish("axe"), Vector3(-.3, 1.34, 3.38))


func animate(dt, pace, action, progress, carrying):
	super.animate(dt, pace, action, progress, carrying)
	tail.rotation.y = .33 * sin(clock * .64)
	body.rotation.z += .07 * sin(clock * 1.7)
	guitar.rotation.z = .38 + .06 * sin(clock)
	if action == "chord":
		var beat = sin(progress * PI)
		guitar.rotation.z += .32 * beat
		arms[0].rotation = Vector3(-.87 + .45 * cos(progress * TAU * 2), .4, -.15)
		if not carrying:
			arms[1].rotation = Vector3(-1.35, 0, .25)
		body.rotation.x = -.48 * beat
		body.position.y += 1.5 * beat
