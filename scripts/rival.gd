extends RefCounted

var actor
var rounds = 0
var slam = false
var windup = 0.0


func build(art, unit):
	actor = preload("res://scripts/mega.gd").new()
	actor.boxer = true
	unit.node.add_child(actor)
	actor.build(art)
	actor.scale = Vector3.ONE * 1.24
	unit.hp = 310
	unit.max_hp = 310
	unit.radius = 5
	unit.cool = .6


func tick(g, o, dt):
	var n = o.node
	var angry = o.hp <= o.max_hp * .5
	var delta = g.hero.position - n.position
	o.cool -= dt
	if o.warning > 0:
		o.warning = maxf(0, o.warning - dt)
		actor.animate(dt, 0, "slam" if slam else "punch", 1 - o.warning / windup, false)
		if o.warning <= 0:
			if g.hero.position.distance_to(o.target) < o.range_radius * g.size:
				g.hero.hurt = .34
				if g.mode != "Sandbox":
					g.health -= 23 if slam else 13
			g.shake = .95 if slam else .56
			g.fx.burst(o.target, 24, 16)
			g.fx.play_at(o.target, "boom" if slam else "punch")
			g.fx.shockwave(o.target, o.range_radius * g.size)
			o.cool = 1.05 if angry else 1.85
		return
	var pursuing = delta.length() > 12 or not g.city.streets.clear(n.position, g.hero.position)
	actor.animate(dt, 1 if pursuing else 0, "", 0, false)
	if pursuing:
		g.city.streets.advance(o, g.hero.position, (12 if angry else 9) * dt)
		return
	n.rotation.y = atan2(delta.x, delta.z)
	if o.cool > 0:
		return
	rounds += 1
	slam = rounds % 2 == 0
	o.range_radius = 10 if slam else 5
	windup = 1.8 if slam else 1.2
	o.warning = windup
	o.target = g.hero.position + Vector3.UP * .3 + g.movement * (.55 if angry else .15)
	o.target.y = .3
