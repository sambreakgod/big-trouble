extends "res://scripts/giant.gd"

const STATS = {
	"name": "Mega Chav",
	"health": 95,
	"speed": 7,
	"strength": 11,
	"stamina": 110,
	"height": 15,
	"special": "Mega Kick",
	"attack": "kick",
	"button": "KICK"
}
const INK = "172039"
const GOLD = "ffbd29"
const CREAM = "fff6de"
const SKIN = "ef965e"
const RED = "f4294e"
const CRIMSON = "9e1544"
var boxer = false


# Both athletes share the same tracksuit rig. Brenda swaps the cap for a
# headband, ties up her hair and fights with oversized gloves.
func build(a):
	add_child(body)
	var suit = "712778" if boxer else "087e8d"
	var stripe = "ff6fa7" if boxer else "96f643"
	var key = "boxer" if boxer else "runner"
	a.begin()
	a.part(Vector3(0, 2.23, 0), Vector3(6.66, 7.7, 5.4), suit, true)
	a.part(Vector3(0, .05, 0), Vector3(6.35, 2.74, 5.02), INK, true)
	band(a, Vector3(0, .46, 0), Vector3(6.65, .57, 5.4), stripe)
	a.part(Vector3(0, 4.39, -.86), Vector3(6.65, 2.23, 4.07), INK, true)
	a.part(Vector3(0, 4.65, -1.11), Vector3(6.69, 1.82, 3.94), suit, true)
	a.part(Vector3(0, 2.32, 2.48), Vector3(.17, 3.3, .56), CREAM)
	a.part(Vector3(0, 6.45, .28), Vector3(5.14, 5.04, 4.63), SKIN, true)
	a.part(Vector3(0, 6.91, -.87), Vector3(5.32, 4.25, 3.39), INK, true)
	a.part(Vector3(0, 6.04, 2.52), Vector3(.96, .63, .84), "d96949", true)
	a.part(Vector3(0, 5.23, 2.31), Vector3(2.35, .85, .59), INK, true, -.08)
	a.part(Vector3(0, 5.36, 2.6), Vector3(1.66, .33, .18), CREAM, false, -.08)
	for s in [-1, 1]:
		a.part(Vector3(s * 2.41, 6.27, .3), Vector3(.94, 1.29, 1), SKIN, true)
		a.part(Vector3(s * 2.63, 5.84, .77), Vector3(.44, .44, .39), GOLD, true)
		a.part(Vector3(s * .99, 6.62, 2.42), Vector3(1.32, 1.12, .52), CREAM, true)
		a.part(Vector3(s * .87, 6.55, 2.67), Vector3(.51, .62, .2), INK, true)
		a.part(Vector3(s * .87 - .07, 6.69, 2.79), Vector3(.17, .17, .08), CREAM, true)
		a.part(Vector3(s * 1.07, 7.1, 2.53), Vector3(1.66, .36, .55), INK, false, s * .35)
		a.part(Vector3(s * 1.56, 2.38, 2.16), Vector3(2.63, .5, .65), stripe, false, s * .51)
		a.part(Vector3(s * 1.29, 3.44, -2.46), Vector3(3.2, .65, .4), stripe, false, s * .54)
		a.part(Vector3(s * 1.15, 2.49, -2.66), Vector3(2.8, .34, .31), CREAM, false, s * .54)
		for i in 6:
			a.part(
				Vector3(s * (.23 + i * .32), 2.67 + i * .33, 2.94 - i * .15),
				Vector3(.59, .59, .59),
				GOLD,
				true
			)
	# The medallion and cap repeat a crown silhouette.
	var crown = [
		Vector2(-.68, .41), Vector2(-.31, .08), Vector2(0, .54), Vector2(.31, .08),
		Vector2(.68, .41), Vector2(.54, -.38), Vector2(-.54, -.38)
	]
	a.part(Vector3(0, 2.21, 3.07), Vector3(1.75, 1.75, .51), GOLD, true)
	a.part(Vector3(0, 2.21, 3.31), Vector3(1.39, 1.39, .24), INK, true)
	patch(a, Vector3(0, 2.21, 3.47), crown, GOLD, .14)
	if boxer:
		band(a, Vector3.UP * 7.91, Vector3(5.55, .95, 5.44), RED)
		band(a, Vector3.UP * 8.23, Vector3(5.62, .19, 5.47), GOLD)
		a.part(Vector3(0, 8.99, -.38), Vector3(3.71, 2.92, 3.26), INK, true)
		star(a, Vector3(0, 7.91, 2.78), .62, GOLD)
		for i in 3:
			a.part(Vector3(0, 8.92, -1.17 + i * .79), Vector3(3.39, 3.26, .76), "3f254b", true)
	else:
		a.part(Vector3(0, 8.15, .14), Vector3(5.88, 2.87, 5.52), RED, true)
		a.part(Vector3(0, 9.58, .14), Vector3(.81, .4, .81), CRIMSON, true)
		a.part(Vector3(.51, 7.56, 2.42), Vector3(5.84, .46, 4.41), CRIMSON, true, -.09)
		a.part(Vector3(.51, 7.67, 2.42), Vector3(5.78, .48, 4.33), RED, true, -.09)
		patch(a, Vector3(0, 8.46, 2.67), crown, CREAM, .61)
		a.part(Vector3(0, 7.81, -2.43), Vector3(2.36, 1.74, .76), INK, true)
		a.part(Vector3(0, 7.54, -2.76), Vector3(2.62, .5, .35), CREAM)
		for i in 5:
			a.part(Vector3((i - 2) * .41, 7.54, -2.95), Vector3(.21, .21, .07), CRIMSON)
		star(a, Vector3(0, 8.91, -2.33), .69, GOLD, .4)
	a.place(body, a.finish(key))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.49, 0), Vector3(2.49, 5.47, 2.56), suit, true)
		band(a, Vector3(0, -2.76, 0), Vector3(2.62, .71, 2.69), stripe)
		band(a, Vector3(0, -3.16, 0), Vector3(2.66, .32, 2.72), INK)
		star(a, Vector3(0, -1.51, -1.25), .8, stripe)
		for z in [-.29, .29]:
			a.part(Vector3(s * 1.07, -1.31, z), Vector3(.49, 3.05, .29), CREAM, true)
		var fist = 3.76 if boxer else 2.57
		a.part(Vector3(0, -4.37, .64), Vector3.ONE * fist, RED if boxer else SKIN, true)
		a.part(
			Vector3(-s * fist * .42, -4.09, 1.11),
			Vector3.ONE * fist * .49,
			INK if boxer else SKIN,
			true
		)
		if boxer:
			a.part(Vector3(0, -4.1, 2.32), Vector3(2.19, 1.47, .49), CRIMSON, true)
			star(a, Vector3(0, -4.46, 2.41), .84, GOLD, .44)
		else:
			for i in 3:
				a.part(Vector3((i - 1) * .66, -4.64, 1.59), Vector3(.76, 1.27, .76), SKIN, true)
		arms.append(a.place(body, a.finish(key + "arm" + str(s)), Vector3(s * 3.55, 4.54, 0)))
		a.begin()
		a.part(Vector3(0, -1.81, 0), Vector3(2.88, 5.49, 2.74), suit, true)
		for z in [-.29, .29]:
			a.part(Vector3(s * 1.21, -1.99, z), Vector3(.59, 3.55, .35), stripe, true)
		a.part(Vector3(0, -4.34, .81), Vector3(3.19, 2.14, 4.7), CREAM, true)
		a.part(Vector3(0, -4.53, 2.16), Vector3(3.23, 1.39, 2.51), RED, true)
		band(a, Vector3(0, -5.08, .82), Vector3(3.42, .48, 5.32), INK)
		band(a, Vector3(0, -4.9, .82), Vector3(3.45, .25, 5.36), stripe)
		a.part(Vector3(0, -4.19, -1.42), Vector3(1.73, 1.23, .64), RED)
		a.part(Vector3(0, -4.19, -1.77), Vector3(.85, .61, .12), CREAM)
		for i in 2:
			a.part(Vector3(0, -3.51 + .15 * i, 2.19 - .54 * i), Vector3(1.53, .31, .27), INK)
		legs.append(a.place(body, a.finish(key + "leg" + str(s)), Vector3(s * 1.59, -.61, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -5, 1)


func animate(dt, pace, action, progress, carrying):
	super.animate(dt, pace, action, progress, carrying)
	if action == "kick":
		var k = sin(progress * PI)
		body.rotation.x = -.36 * k
		body.rotation.z = .43 * k
		body.position.y += 2 * k
		legs[1].rotation.x = -1.62 * k
		arms[0].rotation.z = -1.6 * k
	elif boxer:
		arms[1].rotation.x = -1.23
		if action == "quake":
			var lift = sin(progress * PI)
			body.position.y += 3 * lift
			body.rotation.x = -.42 * lift
			legs[0].rotation.x = -1.6 * lift
			for i in 2:
				arms[i].rotation.z = (2 * i - 1) * (1 + 1.7 * lift)
		elif action == "dazed":
			body.rotation.x = .48
			body.rotation.z = .21 * sin(clock * 3)
			for arm in arms:
				arm.rotation.x = .15
		elif action == "slam":
			body.position.y += 6 * sin(progress * PI)
			for arm in arms:
				arm.rotation.x = -PI * progress
		elif action != "punch":
			arms[0].rotation.x = -1.31
			body.rotation.y = .23 * sin(clock)
