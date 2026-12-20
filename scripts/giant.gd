extends Node3D

var body = Node3D.new()
var arms = []
var legs = []
var clock = 0.0
var hurt = 0.0
var hand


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
		"cross":
			arms[1].rotation.x = -hit * 1.95
			body.rotation.y = -hit * .88
		"haymaker", "heavy":
			body.rotation.y = hit * 1.23 - .65 * sin(TAU * progress)
			body.position.y += hit * 1.2
			arms[0].rotation.z = -.26 - 1.35 * hit
			arms[0].rotation.x = -hit * 1.49
		"grab":
			arms[1].rotation.x = -2.23 * smoothstep(0, 1, progress)
			body.position.y -= hit * 1.1
		"throw":
			var windup = smoothstep(0, .25, progress)
			var release = smoothstep(.25, .82, progress)
			arms[1].rotation.x = (-2.23 - .76 * windup) * (1 - release)
			body.rotation.y = -.42 * sin(TAU * progress)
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
