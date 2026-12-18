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


func run():
	var g = load("res://main.tscn").instantiate()
	g.profile = "user://test-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start("Rampage")
	check(g.camera.is_position_in_frustum(Vector3.UP * 7), "Camera frames Barry")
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
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.profile))
	g.queue_free()
	await create_timer(.35).timeout
	await process_frame
	quit(failed)
