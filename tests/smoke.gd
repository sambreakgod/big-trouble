extends SceneTree
var failed = 0


func _initialize():
	run.call_deferred()


func check(condition, title):
	if not condition:
		failed += 1
		push_error(title)
	else:
		print("PASS ", title)


func finger(g, id, pos, pressed = true):
	var event = InputEventScreenTouch.new()
	event.index = id
	event.position = pos
	event.pressed = pressed
	g.hud._input(event)


func drag(g, id, pos, delta):
	var event = InputEventScreenDrag.new()
	event.index = id
	event.position = pos
	event.relative = delta
	g.hud._input(event)


func run():
	var g = load("res://main.tscn").instantiate()
	g.profile = "user://test-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	check(not g.unlocked(1), "Fresh profile starts with Barry")
	check(
		g.hero.arms[0].mesh.surface_get_material(0) == g.art.character
		and g.art.character.next_pass != null and g.art.material.next_pass == null,
		"Only giants get the ink pass"
	)
	var ride = g.preview.backdrop.sights.wheel.ride
	g.preview.tick(.25, 0.0)
	check(
		ride.rotation.z > 0 and is_zero_approx(ride.rotation.z + ride.get_child(0).rotation.z),
		"Title wheel keeps gondolas upright"
	)
	g.sandbox_giant = 1
	g.start("Sandbox")
	check(
		g.stats.name == "Granzilla" and g.stamina == 125, "Sandbox grants early access to Granzilla"
	)
	g.finish()
	g.home()
	g.sandbox_giant = 0
	check(
		g.stats.name == "Big Barry" and not g.unlocked(1),
		"Sandbox leaves campaign selection intact"
	)
	g.start("Rampage")
	check(g.camera.is_position_in_frustum(Vector3.UP * 7), "Camera frames Barry")
	var council = g.city.plots[Vector2i(0, -1)]
	check(
		council.proxy.visibility_range_end < g.camera.far
		and council.proxy.visibility_range_end > council.proxy.visibility_range_begin,
		"Distant buildings cull before camera clipping"
	)
	check(
		council.sections[0].mesh.get_surface_count() == 1
		and g.city.movers[0].node.get_child(0).mesh.get_surface_count() == 1,
		"Facade and car details stay batched"
	)
	g.attack("grab")
	for i in 10:
		g._process(.05)
	check(g.held != null, "Grab vehicle")
	g.attack("grab")
	for i in 40:
		g._process(.05)
	check(g.held == null and g.points >= 25, "Throw and impact")
	g.attack("flop")
	for i in 28:
		g._process(.05)
	check(g.level >= 1 and g.streak >= 2 and g.special > 0, "Flop, combo, emergency response")
	var tower
	for obj in g.city.buildings:
		if obj.kind == "Tower":
			tower = obj
			break
	for stage in range(1, 4):
		g.hit(tower, 22)
		check(tower.stage == stage, "Damage stage " + str(stage))
	g.hit(tower, 50)
	check(not g.city.buildings.has(tower), "Collapse")
	for i in 2500:
		g._process(.05)
		if g.screen == "result":
			break
	check(g.health <= 0 and g.screen == "result", "Rampage ends from enemy damage")
	var coins = g.setting("coins")
	check(coins >= 30, "Rewards")
	check(g.unlocked_now and g.unlocked(1), "Scored run unlocks Granzilla")
	g.buy(0)
	var data = ConfigFile.new()
	data.load(g.profile)
	check(
		(
			data.get_value("player", "Strength", 0) == 1
			and data.get_value("player", "coins") == coins - 30
		),
		"Upgrade persists"
	)
	g.start("Sandbox")
	g.attack("flop")
	for i in 320:
		g._process(.05)
	check(
		g.health == 100 and g.power() == 10 and g.streak == 0,
		"Sandbox isolation, invulnerability and combo timeout"
	)
	g.finish()
	check(g.setting("coins") == coins - 30, "No sandbox earnings")
	g.sandbox = [0, 2, 0, 0, 0, 2]
	g.start("Sandbox")
	g.move_input = Vector2.UP
	g.sprint = true
	for i in 10:
		g._process(.05)
	check(g.hero.position.z < -5 and g.stamina < 100, "Sprint movement")
	g.hud.release_all()
	g.attack("stomp")
	for i in 20:
		g._process(.05)
	check(
		g.total > 0 and g.level == 0 and g.gravity == 15 and g.hero.scale.x == 1.5,
		"Sandbox configuration and stomp"
	)
	var target = g.city.vehicle("Officer", g.hero.position + g.forward() * 6, true)
	g.attack("punch")
	for i in 10:
		g._process(.05)
	check(target.hp <= 0 and g.fx.dolls.size() > 0, "Punch and ragdoll")
	g.start("Survival")
	for i in 7:
		g.elapsed = i * 22
		g.response(1)
		check(g.level == i + 1, "Survival level " + str(i + 1))
	g.start("Challenges")
	g.mission = 2
	g.attack("flop")
	for i in 40:
		g._process(.05)
	check(g.won and g.setting(g.MISSIONS[2], false), "Council challenge")
	g.select_giant(1)
	data.load(g.profile)
	check(
		(
			data.get_value("player", "chosen") == 1
			and "Granzilla" in data.get_value("player", "giants")
		),
		"Selection and unlock persist"
	)
	g.sandbox = [0, 1, 0, 0, 1, 1]
	g.start("Sandbox")
	var office
	for building in g.city.buildings:
		if building.hall:
			office = building
	var a = Vector3(0, 0, -20)
	var b = Vector3(40, 0, -20)
	var streets = g.city.streets
	check(not streets.clear(a, b), "Intact office blocks direct route")
	var unit = g.city.vehicle("Police", a, true)
	var detour = false
	for i in 220:
		streets.advance(unit, b, .5)
		if absf(unit.node.position.z - a.z) > 12:
			detour = true
	check(detour and unit.node.position.distance_to(b) < 1, "Responder routes around office")
	g.hit(unit, 999)
	g.attack("flop")
	for i in 40:
		g._process(.05)
	check(g.spins == 3 and g.special > 0 and office.hp <= 0, "Hurricane delivers three hits")
	check(streets.clear(a, b), "Collapsed office opens shortcut")
	check(g.city.collapse.falling.size() > 0, "Falling floors remain after impact")
	for i in 90:
		g._process(.05)
	check(g.city.collapse.falling.is_empty(), "Floors settle and release")
	g.start("Rampage")
	check(g.health == 85 and g.power() > 9, "Granzilla uses her stats and shared upgrades")
	var tank = g.city.vehicle("Tank", Vector3(0, 0, -20), true)
	tank.cool = 0
	g.movement = Vector3.RIGHT * 6
	g.enemy_step(tank, .05)
	check(tank.warning > 0 and tank.target.x > 0, "Tank leads the player")
	g.hero.position = Vector3(-10, 0, 0)
	g.enemy_step(tank, 1.7)
	check(g.health == 85, "Dodging the marked area avoids damage")
	check(g.unlocked(2), "Kong available alongside Granzilla")
	g.select_giant(2)
	g.start("Rampage")
	check(g.stats.name == "The Kong of Rock and Rubble" and g.health == 115, "Kong takes the stage")
	var behind = g.city.vehicle("Officer", Vector3(0, 0, 12))
	g.attack("flop")
	check(g.action == "chord", "Kong special")
	for i in 30:
		g._process(.05)
	check(g.total >= 2 and g.special > 0 and behind.hp > 0, "Power Chord hits ahead")
	data.load(g.profile)
	check(data.get_value("player", "chosen") == 2, "Kong selection persists")
	g.select_giant(0)
	g.sandbox = [0, 1, 1, 1, 1, 1]
	g.start("Sandbox")
	g.move_input = Vector2.UP
	for i in 10:
		g._process(.1)
	check(is_equal_approx(g.hero.position.z, -7.0), "Barry walks seven metres in one second")
	g.sprint = true
	for i in 20:
		g._process(.05)
	check(is_equal_approx(g.hero.position.z, -22.4), "Barry sprints at 15.4 m/s")
	g.move_input = Vector2.RIGHT
	for i in 20:
		g._process(.05)
	check(g.hero.position.x <= 7.01, "Sprint respects building bounds")
	g.hud.release_all()
	g.hero.position = Vector3(20, 0, 0)
	g.yaw = PI
	g.update_camera(.05)
	var wall_distance = g.camera.position.distance_to(Vector3(20, 8, 0))
	g.hero.position = Vector3.ZERO
	g.update_camera(.05)
	check(
		wall_distance < 15 and g.boom > wall_distance and g.boom < 28,
		"Camera retracts and eases out"
	)
	g.yaw = 0
	var car = g.city.vehicle("Car", Vector3.ZERO)
	var traffic = g.city.street_life
	traffic.register(car, 4, g.city.rng)
	car.node.position = Vector3(3, 0, -17)
	for i in 20:
		traffic.drive(car, .05, 6)
	check(car.speed == 0, "Traffic brakes at junction")
	car.node.position = Vector3(3, 0, -3.1)
	car.turn_in = 1
	traffic.drive(car, .3, 1)
	check(car.heading == 1, "Car takes a left turn")
	var walker = g.city.civilians[0]
	var initial = walker.node.position
	traffic.walk(walker, initial, .1, 0, g.fx)
	check(
		walker.running and walker.node.position.distance_to(initial) > .1,
		"Civilian flees along pavement"
	)
	g.put("graphics", 1)
	g.apply_graphics()
	check(g.camera.far == 143 and not g.sun.shadow_enabled, "Fast graphics")
	g.put("graphics", 2)
	g.apply_graphics()
	check(g.camera.far == 190 and g.sun.shadow_enabled, "Quality graphics")
	check(g.unlocked(4) and not g.unlocked(5), "Toddler available and mutant locked")
	g.sandbox_giant = 5
	g.start("Sandbox")
	check(g.stats.attack == "roar" and not g.unlocked(5), "Sandbox loans mutant")
	g.select_giant(4)
	g.start("Rampage")
	g.attack("flop")
	for i in 48:
		g._process(.05)
	check(g.spins == 4 and g.total > 0 and g.remaining == 0, "Four tantrum impacts")
	g.attack("flop")
	check(g.remaining == 0, "Tantrum cooldown")
	g.select_giant(3)
	g.start("Rampage")
	check(g.stats.name == "Mega Chav", "Mega Chav available")
	var parked
	for vehicle in g.city.movers:
		if vehicle.node.position == Vector3(3, 0, -6):
			parked = vehicle
	g.attack("flop")
	for i in 10:
		g._process(.05)
	check(parked.velocity.z < -60 and g.special > 0, "Mega Kick launches a car")
	g.mission = 6
	g.start("Challenges")
	g._process(.05)
	check(g.boss != null and g.boss.max_hp == 310, "Big Brenda challenge")
	g.boss.node.position = Vector3(0, 0, -8)
	g.boss.cool = 0
	g.enemy_step(g.boss, .05)
	check(g.boss.warning > 0 and g.boss.brain.strike == "hook", "Boss telegraphs hook")
	g.enemy_step(g.boss, 1.3)
	check(g.health == 82, "Hook connects")
	g.hit(g.boss, 165)
	g.boss.cool = 0
	g.enemy_step(g.boss, .05)
	check(g.boss.brain.strike == "slam" and g.boss.range_radius == 10, "Boss switches to area slam")
	g.hero.position.x = 14
	g.enemy_step(g.boss, 1.9)
	check(g.health == 82 and g.boss.cool < 1.2, "Dodge and furious recovery")
	g.hero.position = Vector3.ZERO
	g.boss.cool = 0
	g.enemy_step(g.boss, .05)
	check(
		g.boss.brain.strike == "quake" and g.boss.range_radius == 22, "Third attack warns of quake"
	)
	g.enemy_step(g.boss, 1.7)
	check(g.health == 64 and g.boss.brain.exposed == 0, "Grounded quake deals 18 damage")
	g.boss.brain.rounds = 2
	g.boss.cool = 0
	g.enemy_step(g.boss, .05)
	g.enemy_step(g.boss, .95)
	g.attack("jump")
	for i in 16:
		g._process(.05)
	check(g.health == 64 and g.boss.brain.exposed > 1.8, "Jump clears quake and opens counter")
	var prior_hp = g.boss.hp
	g.hit(g.boss, 10)
	check(g.boss.hp == prior_hp - 20, "Counter doubles damage")
	for i in 42:
		g._process(.05)
	g.hit(g.boss, 10)
	check(g.boss.hp == prior_hp - 30, "Counter expires after two seconds")
	g.hit(g.boss, 999)
	g._process(.1)
	check(
		g.won and g.boss == null and g.setting("Beat Big Brenda", false),
		"Boss challenge victory persists"
	)
	data.load(g.profile)
	var record = g.elapsed
	check(
		is_equal_approx(data.get_value("player", "time_Beat Big Brenda", 0), record),
		"Challenge time saved"
	)
	g.start("Challenges")
	g.elapsed = record + 3
	g.finish(true)
	check(g.setting("time_Beat Big Brenda") == record, "Slower win preserves record")
	g.start("Challenges")
	g.elapsed = record * .5
	g.finish(true)
	check(g.setting("time_Beat Big Brenda") == record * .5, "Faster win improves record")
	g.start("Rampage")
	var petrol = g.city.plots[Vector2i(-1, -2)]
	var victim = g.city.vehicle("Car", petrol.node.position + Vector3.RIGHT * 16)
	g.hit(petrol, 100)
	check(
		victim.hp <= 0 and g.fx.fireballs.any(func(f): return f.life > 0), "Petrol chain reaction"
	)
	g.hit(g.city.sights.wheel, 999)
	g.hit(g.city.plots[Vector2i(1, -2)], 999)
	data.load(g.profile)
	check(
		(
			data.get_value("player", "Wheel Deal", false)
			and data.get_value("player", "Tea Time", false)
		),
		"Landmark secrets persist"
	)
	check(
		g.unlocked(5) and "The Abomination" in data.get_value("player", "giants"),
		"Boss reward saved"
	)
	g.select_giant(5)
	g.start("Challenges")
	g._process(.05)
	g.boss.node.position = Vector3(0, 0, -8)
	g.boss.cool = 0
	g.enemy_step(g.boss, .05)
	g.attack("flop")
	for i in 15:
		g._process(.05)
	check(
		g.boss.hp < 310 and g.boss.warning == 0 and g.boss.cool > 2 and g.total > 0,
		"Roar interrupts boss and damages town"
	)
	data.set_value("player", "giants", ["Big Barry", "Mega Chav"])
	data.set_value("player", "chosen", 3)
	data.save(g.profile)
	g.load_profile()
	check(
		g.unlocked(5) and g.sandbox_giant == 3,
		"Prior Brenda win grants mutant without changing selection"
	)
	g.put("music", false)
	g.volume()
	check(g.fx.music_gain == 0 and g.fx.effects_gain == 1, "Old music mute stays independent")
	g.put("music_gain", .5)
	g.put("effects_gain", 0.)
	g.volume()
	var slot = g.fx.spatial_slot
	var note = g.fx.note
	g.fx.play_at(Vector3.RIGHT, "boom")
	g.fx.music_note("kick", -10)
	check(g.fx.spatial_slot == slot and g.fx.note != note, "Muted crashes leave music playing")
	g.put("effects_gain", .5)
	g.volume()
	g.fx.play_at(Vector3.RIGHT, "boom", -6)
	var speaker = g.fx.speakers[slot]
	check(
		speaker.position == Vector3.RIGHT and absf(speaker.volume_db + 12.02) < .02,
		"Spatial sound position and gain"
	)
	g.sandbox_giant = 0
	g.sandbox = [0, 1, 0, 0, 1, 1]
	g.start("Sandbox")
	g.attack("punch")
	for i in 5:
		g._process(.05)
	g.attack("punch")
	check(g.queued_punch, "Late punch buffers")
	for i in 6:
		g._process(.05)
	check(g.action == "cross" and g.punches == 2, "Cross follows jab")
	for i in 8:
		g._process(.05)
	var edge = g.city.vehicle("Officer", Vector3(0, 0, -21), true)
	g.attack("punch")
	check(g.action == "haymaker", "Third punch winds up")
	for i in 15:
		g._process(.05)
	check(edge.hp <= 0 and g.punches == 0, "Haymaker reaches beyond a jab and resets")
	g.attack("punch")
	for i in 24:
		g._process(.05)
	check(g.punches == 0, "Punch chain expires")
	var pile = g.city.collapse.rubble(g.city, g.art, Vector3.ZERO, 6)
	check(
		pile.mesh.get_surface_count() == 1 and pile.get_child_count() == 0, "Single surface rubble"
	)
	g.start("Sandbox")
	g.attack("jump")
	for i in 14:
		g._process(.05)
	check(
		g.motion.airborne and g.hero.position.y > 10 and g.shadow.position.y < .2,
		"Jump above ground shadow"
	)
	var vertical = g.motion.velocity
	g.attack("jump")
	check(g.motion.velocity == vertical, "No midair jump")
	g.pause()
	var apex = g.hero.position.y
	g._process(.1)
	check(g.hero.position.y == apex, "Pause freezes flight")
	g.resume()
	g.attack("stomp")
	for i in 8:
		g._process(.05)
	check(g.hero.position.y == 0 and g.total > 0 and not g.motion.airborne, "Slam at touchdown")
	g.start("Sandbox")
	g.hero.position = Vector3(0, 0, 20)
	g.sprint = true
	g.move_input = Vector2.RIGHT
	var shop = g.city.plots[Vector2i(0, 0)]
	for i in 20:
		g._process(.05)
	check(shop.hp <= 0 and g.hero.position.x > 10 and g.stamina < 75, "Sprint through a shop")
	g.hud.release_all()
	g.attack("grab")
	check(g.held != null and g.held.kind == "Stone", "Grab a chunk from the shop")
	for i in 11:
		g._process(.05)
	var rock = g.held
	g.attack("grab")
	for i in 35:
		g._process(.05)
	check(rock.hp <= 0 and g.held == null, "Thrown stone shatters")
	g.start("Sandbox")
	var heli = g.city.vehicle("Helicopter", Vector3(0, 14, -9), true)
	heli.warning = 1
	g.attack("grab")
	check(g.held == heli and heli.warning == 0, "Catch a helicopter and cancel its attack")
	for i in 9:
		g._process(.05)
	g.attack("grab")
	for i in 7:
		g._process(.05)
	check(heli.velocity.z < -30, "Toss helicopter")
	g.start("Sandbox")
	g.press_punch()
	for i in 19:
		g._process(.05)
	g.release_punch()
	check(g.action == "heavy", "Hold and release for a heavy punch")
	for i in 16:
		g._process(.05)
	check(g.total > 0, "Charged hit reaches across junction")
	var tanker = g.city.vehicle("Tanker", Vector3.ZERO)
	var bus = g.city.vehicle("Bus", Vector3.RIGHT * 22)
	g.hit(tanker, 50)
	check(bus.hp <= 0 and g.fx.smoke.any(func(c): return c.life > 0), "Tanker blast and smoke")
	var trains = g.city.movers.filter(func(o): return o.kind == "Train")
	var z = trains[0].node.position.z
	var other = trains[1].node.position.z
	g.simulate(.05)
	check(
		trains[0].node.position.z > z and trains[1].node.position.z < other, "Opposing train tracks"
	)
	var site = Vector3(160, 0, 20)
	var close_targets = g.city.targets(site, 12)
	var bridges = close_targets.filter(func(o): return o.kind == "Bridge")
	check(
		bridges.size() == 1 and close_targets.size() < 40, "Local blast query skips distant scenery"
	)
	g.blast(site, 12, 50)
	check(
		bridges[0].hp <= 0 and not g.city.targets(site, 12).has(bridges[0]),
		"Destroyed bridge leaves collision index"
	)
	var squad = g.city.responders
	var armoured = g.city.vehicle("Tank", Vector3.ZERO, true)
	var patrol = g.city.vehicle("Police", Vector3.ZERO, true)
	for i in 12:
		squad.separate(g.city, .05)
	check(
		armoured.node.position.distance_to(patrol.node.position) >= 4.99,
		"Overlapping responders separate"
	)
	patrol.node.position = armoured.node.position
	armoured.warning = 1
	var anchored = armoured.node.position
	squad.separate(g.city, .05)
	check(
		armoured.node.position == anchored and patrol.node.position != anchored,
		"Warnings anchor the attacker"
	)
	patrol.held = true
	var before_push = patrol.node.position
	squad.separate(g.city, .05)
	check(patrol.node.position == before_push, "Separation ignores held vehicles")
	var jet = g.city.vehicle("Jet", Vector3(60, 14, -60), true)
	check(jet.node.position.y >= 45, "Aircraft spawn above Little Ben")
	jet.node.position = Vector3(60, 14, -40)
	var clear_roof = true
	for i in 18:
		squad.fly(g.city, jet.node, Vector3.FORWARD, .05)
		clear_roof = clear_roof and (jet.node.position.z >= -43 or jet.node.position.y >= 45)
	check(clear_roof, "Aircraft wait for clearance")
	for i in 14:
		squad.fly(g.city, jet.node, Vector3.FORWARD, .05)
	check(jet.node.position.z < -45 and jet.node.position.y >= 45, "Climb then cross roof")
	g.hit(g.city.plots[Vector2i(1, -2)], 999)
	squad.fly(g.city, jet.node, Vector3.ZERO, .05)
	check(jet.node.position.y < 45, "Aircraft descend over demolished buildings")
	g.daylight(75)
	check(g.sun.light_energy < .4, "Night lighting")
	check(
		g.art.material.get_shader_parameter("night") == 1.0
		and g.art.character.get_shader_parameter("night") == 1.0,
		"City lights and character shading share the night cycle"
	)
	g.home()
	check(g.sun.light_energy > .8, "Daylight restored at menu")
	g.sandbox_giant = 0
	g.sandbox = [0, 1, 0, 0, 1, 1]
	g.start("Sandbox")
	g.hud.scale_ui = 1
	g.hud.w = 1280
	g.hud.buttons.clear()
	finger(g, 0, Vector2(850, 486))
	g._process(.15)
	check(
		g.hero.position.x > 1 and g.hero.basis.z.dot(Vector3.RIGHT) > .99 and g.yaw == 0,
		"Street touch moves and faces right without camera spin"
	)
	drag(g, 0, Vector2(430, 486), Vector2(-420, 0))
	g._process(.15)
	g._process(.05)
	check(
		g.hero.basis.z.dot(Vector3.LEFT) > .99 and g.movement.x < 0,
		"Drag reverses movement and facing"
	)
	finger(g, 0, Vector2(430, 486), false)
	var stopped = g.hero.position
	g._process(.1)
	check(
		g.hero.position.is_equal_approx(stopped) and g.forward().x < -.99,
		"Release stops movement and retains aim"
	)
	var dummy = g.city.vehicle("Officer", stopped + Vector3.LEFT * 10)
	g.attack("punch")
	for i in 10:
		g._process(.05)
	check(dummy.hp <= 0, "Punch follows last touch heading")
	finger(g, 2, Vector2(149, 561))
	check(g.move_input == Vector2.ZERO, "Joystick centre stays still")
	drag(g, 2, Vector2(149, 637), Vector2(0, 76))
	g._process(.15)
	check(g.movement.z > 6 and g.forward().z > .99, "Joystick turns toward player")
	finger(g, 3, Vector2(750, 245))
	drag(g, 3, Vector2(850, 245), Vector2(100, 0))
	g._process(.1)
	finger(g, 3, Vector2(850, 245), false)
	check(
		g.yaw < -.3 and g.hud.stick == 2 and g.movement.normalized().dot(g.forward()) > .99,
		"Second finger orbits without stealing movement"
	)
	g.pause()
	check(g.hud.stick == -1 and g.move_input == Vector2.ZERO, "Pause clears touch movement")
	g.resume()
	g.yaw = 0
	g.start("Sandbox")
	var car_to_throw = g.city.vehicle("Car", Vector3(2, 0, 0))
	g.attack("grab")
	for i in 10:
		g._process(.05)
	finger(g, 1, Vector2(850, 486))
	g.attack("grab")
	for i in 5:
		g._process(.05)
	check(car_to_throw.velocity.x > 40, "Throw follows touch direction")
	g.hud.release_all()
	g.mission = 4
	g.start("Challenges")
	g.attack("grab")
	for i in 10:
		g._process(.05)
	check(g.held and g.held.kind == "Bus", "Bus challenge prioritises nearby double-decker")
	g.hud.buttons = [[Rect2(1133, 490, 102, 82), "grab"]]
	finger(g, 8, Vector2(1180, 530))
	drag(g, 8, Vector2(940, 290), Vector2(-240, -240))
	check(g.hud.aiming and g.move_input == Vector2.ZERO, "Aim without walking")
	check(g.throws.predict(g).kind == "Office", "Guide predicts council office")
	g.pause()
	g.resume()
	finger(g, 8, Vector2(940, 290), false)
	check(g.action == "" and g.hud.aim_id == -1, "Pause cancels aimed throw")
	finger(g, 9, Vector2(1180, 530))
	drag(g, 9, Vector2(940, 290), Vector2(-240, -240))
	finger(g, 9, Vector2(940, 290), false)
	for i in 25:
		g._process(.05)
	check(g.won and g.counts.has("bus_hit"), "Release scores predicted bus hit")
	g.start("Sandbox")
	var roads = g.city.street_life
	var rail = roads.rail
	var crossing = rail.crossings[0]
	var local = rail.trains[0]
	local.node.position.z = -32
	rail.tick(.8, 0)
	check(
		crossing.closed and crossing.angle == 0 and crossing.gates[0].lamp.visible,
		"Approaching train closes barriers"
	)
	var driver = g.city.vehicle("Bus", Vector3.ZERO)
	roads.register(driver, 1, g.city.rng)
	driver.node.position = Vector3(137, 0, -3)
	driver.turn_in = 3
	for i in 20:
		roads.drive(driver, .05, 6)
	check(driver.speed == 0 and driver.node.position.x < 145, "Barrier stops bus on green")
	g.hit(crossing.gates[0], 20)
	roads.drive(driver, .05, 6)
	check(
		driver.speed > 0 and rail.blocked(Vector3.ZERO, 3) and g.counts.get("Barrier", 0) == 1,
		"Smashed gate frees one approach"
	)
	local.held = true
	rail.tick(.8, 1)
	check(
		not crossing.closed and not crossing.gates[1].lamp.visible,
		"Grabbing train reopens crossing"
	)
	local.held = false
	local.node.position.z = 234
	rail.tick(.8, 2)
	check(rail.crossings[-6].closed, "Crossing anticipates wraparound")
	var merging = g.city.vehicle("Car", Vector3.ZERO)
	roads.register(merging, 0, g.city.rng)
	merging.turn_in = 1
	merging.node.position = Vector3(3, 0, -3.1)
	driver.node.position = Vector3(7, 0, -3)
	roads.scan(g.city.movers, .3)
	roads.drive(merging, .1, 1)
	check(merging.heading == 0 and merging.speed == 0, "Yield to occupied lane")
	driver.node.position.x += 20
	roads.drive(merging, .3, 1)
	check(merging.heading == 1, "Merge after gap opens")
	g.select_giant(0)
	g.mission = 7
	g.start("Challenges")
	check(
		g.hero.position.x == 160 and g.city.street_life.rail.trains.size() == 2,
		"Rail challenge at station"
	)
	for i in 205:
		if i in [49, 169]:
			g.attack("stomp")
		g._process(.05)
	check(
		g.won and g.counts.get("Train", 0) == 2 and g.setting("time_Wreck both trains") > 0,
		"Win rail challenge with two stomps"
	)
	g.start("Challenges")
	g.elapsed = 29.99
	g._process(.05)
	check(not g.won and g.screen == "result", "Rail challenge timeout")
	g.start("Sandbox")
	var track = g.city.street_life.rail
	var engine = track.trains[0]
	engine.node.position.z = -3
	var taxi = g.city.vehicle("Car", Vector3.ZERO)
	g.city.street_life.register(taxi, 1, g.city.rng)
	taxi.node.position = engine.node.position
	track.collisions(g)
	check(g.points == 0 and engine.hp > 0, "Intact crossing cannot award idle points")
	g.hit(track.crossings[0].gates[0], 999)
	taxi.held = true
	track.collisions(g)
	check(engine.hp > 0, "Held traffic cannot trigger a rail crash")
	taxi.held = false
	track.collisions(g)
	check(
		engine.hp <= 0 and taxi.velocity.y > 0 and taxi.velocity.x < 0,
		"Broken gate launches crossing car"
	)
	check(not g.setting("Off the Rails", false), "Sandbox keeps rail discovery out of save")
	g.start("Challenges")
	g.attack("grab")
	for i in 10:
		g._process(.05)
	var trap = g.held
	check(trap != null and trap.kind == "Bus", "Rail mission provides bus")
	g.hud.click("trap", 2)
	check(
		g.held == null and trap.on_track and trap.node.position.x == 154,
		"Block first arriving track"
	)
	for i in 60:
		g._process(.05)
	data.load(g.profile)
	check(
		(
			g.counts.get("Train", 0) == 1
			and trap.hp <= 0
			and g.points >= 1200
			and data.get_value("player", "Off the Rails", false)
		),
		"Rail crash chain and saved secret"
	)
	g.start("Sandbox")
	var remote = g.city.vehicle("Car", Vector3.RIGHT * 3)
	g.attack("grab")
	for i in 9:
		g._process(.05)
	g.attack("trap")
	check(g.held == remote, "Block unavailable away from tracks")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.profile))
	g.queue_free()
	await create_timer(.35).timeout
	await process_frame
	quit(failed)
