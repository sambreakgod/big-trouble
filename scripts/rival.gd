extends RefCounted

var actor
var rounds = 0
var strike = "hook"
var exposed = 0.0
var windup = 0.0


func build(art, unit):
	actor = preload("res://scripts/mega.gd").new()
	actor.boxer = true
	unit.node.add_child(actor)
	art.drawing_giant = true
	actor.build(art)
	art.drawing_giant = false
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
	if exposed > 0:
		exposed = maxf(0, exposed - dt)
		actor.animate(dt, 0, "dazed", exposed / 2, false)
		return
	if o.warning > 0:
		o.warning = maxf(0, o.warning - dt)
		actor.animate(dt, 0, "punch" if strike == "hook" else strike, 1 - o.warning / windup, false)
		if o.warning <= 0:
			impact(g, o, angry)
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
	strike = ["hook", "slam", "quake"][(rounds - 1) % 3]
	o.range_radius = {"hook": 5, "slam": 10, "quake": 22}[strike]
	windup = {"hook": 1.2, "slam": 1.8, "quake": 1.65}[strike]
	o.warning = windup
	if strike == "quake":
		o.target = n.position
		g.fx.play_at(n.position, "siren", -8, .72)
	else:
		o.target = g.hero.position + g.movement * (.55 if angry else .15)
	o.target.y = .3


func impact(g, o, angry):
	var radius = o.range_radius * g.size
	var offset = g.hero.position - o.target
	var connects = offset.length() < radius
	o.cool = 1.05 if angry else 1.85
	if strike == "quake":
		var inside = Vector2(offset.x, offset.z).length() < radius
		var cleared = g.hero.position.y >= 2 * g.size
		connects = inside and not cleared
		if inside and cleared:
			exposed = 2.0
			o.cool = exposed
			g.notify("COUNTER!   Double damage")
	if connects:
		g.hero.hurt = .34
		if g.mode != "Sandbox":
			g.health -= {"hook": 13, "slam": 23, "quake": 18}[strike]
	g.shake = .56 if strike == "hook" else .95
	g.fx.burst(o.target, 24, 16)
	g.fx.play_at(o.target, "punch" if strike == "hook" else "boom")
	g.fx.shockwave(o.target, radius)
	if strike == "quake":
		g.fx.wave.material_override.albedo_color = Color("ff476c")
