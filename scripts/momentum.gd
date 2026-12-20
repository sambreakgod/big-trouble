extends RefCounted

var airborne = false
var diving = false
var velocity = 0.0
var run_up = 0.0
var charging = false
var charge = 0.0


func jump(g):
	if airborne or g.remaining > 0 or g.stamina < 15:
		return
	g.stamina -= 15
	airborne = true
	run_up = 0
	velocity = 28 * sqrt(g.size)
	g.fx.burst(g.hero.position, 9, 8)
	g.fx.play("step", -4, 1.6)


func dive():
	diving = true
	velocity = minf(velocity, -47)


func lift(g, dt):
	if not airborne:
		return
	var p = g.hero.position
	p.y += velocity * dt - .5 * g.gravity * dt * dt
	velocity -= g.gravity * dt
	if p.y > 0:
		g.hero.position = p
		return
	p.y = 0
	g.hero.position = p
	airborne = false
	if diving:
		var radius = (24 + g.upgrade(5) * 2) * g.size
		g.fx.shockwave(p, radius)
		g.fx.burst(p, 36, 22)
		g.fx.play("boom", -1, .75)
		g.blast(p, radius, g.power() * 4.4)
		g.shake = 1.05
		g.notify("GROUND SLAM!")
	else:
		g.fx.play("step", -3, .77)
		g.fx.burst(p, 10, 9)
	diving = false
	velocity = 0


func ram(g, building, direction):
	if run_up < 5 or g.stamina < 12 or building.kind not in ["House", "Shop", "Petrol"]:
		return false
	run_up = 0
	g.stamina -= 12
	g.hit(building, g.power() * 4.5, direction)
	g.fx.play("punch", -2, .72)
	if building.hp <= 0:
		g.notify("NO DOOR? NO PROBLEM.")
		return true
	return false


func pose(hero, carrying):
	if airborne:
		hero.body.rotation.x = .4 if diving else -.17
		hero.legs[0].rotation.x = -.5 if diving else -1.35
		hero.legs[1].rotation.x = .5
		hero.arms[0].rotation.x = -1.2 if diving else -2.6
		if not carrying:
			hero.arms[1].rotation.x = hero.arms[0].rotation.x
	elif charging and charge > .38:
		hero.body.rotation.y = -minf(1, charge)
		hero.arms[0].rotation.x = .95
