extends Node3D

const STATS = {
	"name": "Big Barry",
	"health": 100,
	"strength": 10,
	"speed": 5,
	"stamina": 100,
	"height": 15,
	"special": "Belly Flop"
}
const SKIN = "ffac78"
const HAIR = "572932"
const WHITE = "fff7dc"
const BLUE = "2956af"
var body = Node3D.new()
var arms = []
var legs = []
var clock = 0.0
var hurt = 0.0
var hand


func build(a):
	add_child(body)
	body.position.y = 6
	a.begin()
	a.part(Vector3(0, 3, 0), Vector3(7.5, 7, 5.9), SKIN, true)
	a.part(Vector3(0, 2, 0.85), Vector3(8, 6.1, 6.5), SKIN, true)
	a.part(Vector3(0, 1.7, 4.08), Vector3(.32, .26, .15), "b45145", true)
	a.part(Vector3(0, -.15, .26), Vector3(7.6, 3.7, 6.3), WHITE, true)
	a.part(Vector3(0, .34, .26), Vector3(7.85, 2, 6.55), BLUE, true)
	a.part(Vector3(0, .59, .26), Vector3(7.92, 1.65, 6.6), WHITE, true)
	a.part(Vector3(0, 6.8, .44), Vector3(5.2, 4.7, 4.45), SKIN, true)
	a.part(Vector3(0, 5.69, 1.6), Vector3(4.35, 2.35, 3.1), "f89564", true)
	a.part(Vector3(0, 7.24, -.68), Vector3(5.4, 2.96, 3.29), HAIR, true)
	a.part(Vector3(0, 6.73, 2.8), Vector3(1.26, .89, .96), "fc8057", true)
	a.part(Vector3(0, 5.6, 3.12), Vector3(1.8, .62, .28), "421e30", true)
	a.part(Vector3(0, 5.72, 3.26), Vector3(1.14, .23, .08), WHITE)
	for s in [-1, 1]:
		a.part(Vector3(s * 2.48, 6.63, .37), Vector3(1, 1.42, 1), "fc865b", true)
		a.part(Vector3(s * 2.26, 7.48, .68), Vector3(.52, 1.45, 1.36), HAIR, true)
		a.part(Vector3(s * .94, 7.05, 2.47), Vector3(1, .99, .53), WHITE, true)
		a.part(Vector3(s * .8, 7.03, 2.72), Vector3(.38, .57, .2), "172039", true)
		a.part(Vector3(s * 1.03, 7.59, 2.54), Vector3(1.45, .35, .33), HAIR, false, s * .31)
		a.part(Vector3(s * .74, 6.16, 3), Vector3(1.94, .66, .57), HAIR, true, -s * .24)
		for i in 3:
			a.part(
				Vector3(s * (1.03 + i * .26), 5.4 + i * .12, 2.88 - i * .12),
				Vector3(.09, .21, .12),
				HAIR
			)
	a.place(body, a.finish("torso"))
	for s in [-1, 1]:
		a.begin()
		a.part(Vector3(0, -1.35, 0), Vector3(2.55, 5.25, 2.64), SKIN, true)
		a.part(Vector3(0, -3.78, .37), Vector3(2.76, 2.85, 2.83), SKIN, true)
		a.part(Vector3(-s * .99, -3.4, 1), Vector3(1, 1.4, 1.1), "f38d60", true)
		var arm = a.place(body, a.finish(str("arm", s)), Vector3(s * 3.62, 4.48, 0))
		arms.append(arm)
		a.begin()
		a.part(Vector3(0, -1.4, 0), Vector3(2.92, 4.66, 3), SKIN, true)
		a.part(Vector3(0, -3.46, 0), Vector3(2.38, 3.59, 2.46), WHITE, true)
		a.part(Vector3(0, -2.63, 0), Vector3(2.43, 1.52, 2.52), BLUE, true)
		a.part(Vector3(0, -2.88, 0), Vector3(2.52, 1.25, 2.62), WHITE, true)
		a.part(Vector3(0, -4.34, .73), Vector3(2.67, 1.91, 4.31), WHITE, true)
		a.part(Vector3(0, -4.34, 2), Vector3(2.3, 1.6, 1.95), "ee4945", true)
		legs.append(a.place(body, a.finish("leg"), Vector3(s * 1.79, -.66, 0)))
	hand = Node3D.new()
	arms[1].add_child(hand)
	hand.position = Vector3(0, -5, 1)


func animate(dt, pace, action, progress, carrying):
	clock += dt * (2.5 + pace * 6)
	hurt = max(0, hurt - dt)
	var swing = sin(clock) * pace * .52
	var hit = sin(PI * progress)
	body.position.y = 6 + .16 * sin(clock) + abs(swing) * .72
	body.rotation = Vector3(-hurt, 0, swing * .12)
	for i in 2:
		var side = 2 * i - 1
		legs[i].rotation.x = side * swing
		arms[i].rotation = Vector3(-side * swing, 0, side * (.26 + .05 * sin(clock)))
	if carrying:
		arms[1].rotation.x = -2.23
	match action:
		"punch":
			arms[0].rotation.x = -hit * 1.82
			body.rotation.y = hit * .76
		"grab", "throw":
			arms[1].rotation.x = -hit * 2.5
		"stomp":
			legs[0].rotation.x = -hit * 1.36
			body.position.y -= .85 * hit
		"flop":
			body.position.y += 4 * sin(TAU * progress)
			body.rotation.x = 1.5 * hit
		"down":
			body.rotation.z = 1.5 * progress
			body.position.y -= 2 * progress
		"dance":
			arms[0].rotation.z = -2.5 + swing
			arms[1].rotation.z = 2.5 + swing
			body.rotation.z = .24 * sin(clock)
