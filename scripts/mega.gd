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
	a.part(Vector3(0, .46, 0), Vector3(6.65, 1.47, 5.4), stripe, true)
	a.part(Vector3(0, 2.47, 2.66), Vector3(.17, 4.52, .18), CREAM)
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
		a.part(Vector3(s * 1.07, 7.1, 2.65), Vector3(1.66, .36, .3), INK, false, s * .35)
		a.part(Vector3(s * 1.29, 3.44, -2.46), Vector3(3.2, .65, .4), stripe, false, s * .54)
		a.part(Vector3(s * 1.15, 2.49, -2.66), Vector3(2.8, .34, .31), CREAM, false, s * .54)
		for i in 6:
			a.part(
				Vector3(s * (.23 + i * .32), 2.67 + i * .33, 2.94 - i * .15),
				Vector3(.59, .59, .59),
				GOLD,
				true
			)
	if boxer:
		a.part(Vector3.UP * 7.77, Vector3(5.66, 1.97, 5.55), RED, true)
		a.part(Vector3(0, 8.99, -.38), Vector3(3.71, 2.92, 3.26), INK, true)
		a.part(Vector3(0, 7.77, 2.78), Vector3(1.25, .81, .27), GOLD)
	else:
		a.part(Vector3(0, 8.15, .14), Vector3(5.88, 2.87, 5.52), RED, true)
		a.part(Vector3(.51, 7.67, 2.42), Vector3(5.78, .48, 4.33), RED, true, -.09)
		a.part(Vector3(0, 8.55, 2.77), Vector3(.91, .91, .22), CREAM, false, .78)
	a.place(body, a.finish(key))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.49, 0), Vector3(2.49, 5.47, 2.56), suit, true)
		a.part(Vector3(0, -3.08, 0), Vector3(2.46, 1.09, 2.54), stripe, true)
		for z in [-.29, .29]:
			a.part(Vector3(s * 1.13, -1.13, z), Vector3(.24, 3.83, .24), CREAM)
		var fist = 3.76 if boxer else 2.57
		a.part(Vector3(0, -4.37, .64), Vector3.ONE * fist, RED if boxer else SKIN, true)
		a.part(
			Vector3(-s * fist * .42, -4.09, 1.11),
			Vector3.ONE * fist * .49,
			INK if boxer else SKIN,
			true
		)
		arms.append(a.place(body, a.finish(key + "arm" + str(s)), Vector3(s * 3.55, 4.54, 0)))
		a.begin()
		a.part(Vector3(0, -1.81, 0), Vector3(2.88, 5.49, 2.74), suit, true)
		for z in [-.29, .29]:
			a.part(Vector3(s * 1.33, -1.99, z), Vector3(.29, 3.67, .24), stripe)
		a.part(Vector3(0, -4.34, .81), Vector3(3.19, 2.14, 4.7), CREAM, true)
		a.part(Vector3(0, -5.06, .82), Vector3(3.13, .54, 4.47), INK)
		a.part(Vector3(0, -4.42, 2.12), Vector3(3.16, .75, 1.16), RED)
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
