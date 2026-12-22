extends Node3D

const ROSTER = [
	preload("res://scripts/barry.gd"),
	preload("res://scripts/granzilla.gd"),
	preload("res://scripts/kong.gd"),
	preload("res://scripts/mega.gd"),
	preload("res://scripts/toddler.gd"),
	preload("res://scripts/mutant.gd")
]
const City = preload("res://scripts/city.gd")
var profile = "user://barry.cfg"
const UPGRADES = ["Strength", "Health", "Speed", "Stamina", "Throw", "Stomp", "Cooldown", "Size"]
const MISSIONS = [
	"20 cars in 60 seconds",
	"Reach a x10 combo",
	"Flatten the council",
	"Destroy five tanks",
	"Bus into an office",
	"Flatten every shop",
	"Beat Big Brenda",
	"Wreck both trains"
]
const WAVES = [
	["Police", "Officer"],
	["Roadblock", "Police"],
	["Truck", "Armour"],
	["Tank", "Helicopter"],
	["Jet", "Armour"],
	["Robot", "Tank"],
	["Rival", "Robot"]
]
var art = preload("res://scripts/art.gd").new()
var fx = preload("res://scripts/effects.gd").new()
var hud = preload("res://scripts/hud.gd").new()
var boom = 0.0
var sun = DirectionalLight3D.new()
var camera = Camera3D.new()
var shadow
var preview = preload("res://scripts/postcard.gd").new()
var hero
var models = {}
var stats
var sandbox_giant = 0
var unlocked_now = false
var spins = 0
var movement = Vector3.ZERO
var city
var save = ConfigFile.new()
var screen = "home"
var mode = ""
var sandbox = [1, 1, 2, 2, 1, 1]
var mission = 0
var yaw = 0.0
var facing = 0.0
var pitch = .46
var time = 0.0
var elapsed = 0.0
var health = 100.0
var stamina = 100.0
var size = 1.0
var held
var throws = preload("res://scripts/throws.gd").new()
var action = ""
var duration = 0.0
var remaining = 0.0
const Momentum = preload("res://scripts/momentum.gd")
var motion = Momentum.new()
var special = 0.0
var punches = 0
var chain_time = 0.0
var queued_punch = false
var shake = 0.0
var freeze = 0.0
var points = 0
var total = 0
var streak = 0
var combo_time = 0.0
var level = 0
var spawn_timer = 0.0
var step_timer = 0.0
var counts = {}
var labels = []
var reward = 0
var won = false
var boss_sent = false
var boss = null
var gravity = 36.0
var move_input = Vector2.ZERO
var sprint = false
var touch = DisplayServer.is_touchscreen_available()
var status = ""
var status_time = 0.0


func setting(key, default_value = 0):
	return save.get_value("player", key, default_value)


func put(key, value):
	save.set_value("player", key, value)


func persist():
	if save.save(profile) != OK:
		notify("Storage unavailable")


func upgrade(i):
	return 0 if mode == "Sandbox" else setting(UPGRADES[i])


func cost(i):
	return 30 * (1 + setting(UPGRADES[i])) ** 2


func buy(i):
	if setting(UPGRADES[i]) < 5 and setting("coins") >= cost(i):
		put("coins", setting("coins") - cost(i))
		put(UPGRADES[i], setting(UPGRADES[i]) + 1)
		persist()
		fx.play("high")


func unlocked(index):
	return ROSTER[index].STATS.name in setting("giants", ["Big Barry"])


func equip(index):
	if hero:
		hero.hide()
	if not models.has(index):
		var model = ROSTER[index].new()
		add_child(model)
		art.drawing_giant = true
		model.build(art)
		art.drawing_giant = false
		models[index] = model
	hero = models[index]
	hero.show()
	hero.hurt = 0
	stats = ROSTER[index].STATS


func select_giant(index):
	if not unlocked(index):
		return
	put("chosen", index)
	sandbox_giant = index
	persist()
	home()


func load_profile():
	save.load(profile)
	load_web_mix()
	var owned = setting("giants", ["Big Barry"])
	var available = [2, 3, 4]
	if setting("Beat Big Brenda", false):
		available.append(5)
	for index in available:
		if ROSTER[index].STATS.name not in owned:
			owned.append(ROSTER[index].STATS.name)
	if setting("best") > 0 and not "Granzilla" in owned:
		owned.append("Granzilla")
	put("giants", owned)
	sandbox_giant = setting("chosen")


func _ready():
	load_profile()
	volume()
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_material = ShaderMaterial.new()
	sky_material.shader = preload("res://scripts/sky.gdshader")
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.sky_material = sky_material
	env.sky = sky
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff5f2")
	env.ambient_light_energy = .56
	env.fog_enabled = true
	env.fog_light_color = Color("a3e5fc")
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 34.0
	env.fog_depth_curve = 1.75
	env.fog_density = .86
	env.fog_sky_affect = 0.0
	camera.environment = env
	camera.far = 190
	add_child(camera)

	add_child(sun)
	sun.rotation_degrees = Vector3(-48, -38, 0)
	sun.light_energy = .83
	apply_graphics()
	sun.directional_shadow_max_distance = 90
	add_child(fx)
	fx.build(art)
	var foot = PlaneMesh.new()
	foot.size = Vector2(1.32, 1.46)
	shadow = art.place(self, foot)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.material_override = ShaderMaterial.new()
	shadow.material_override.shader = preload("res://scripts/shadow.gdshader")
	add_child(preview)
	preview.build(City.new(), art)
	get_viewport().size_changed.connect(frame_cover)
	add_child(hud)
	hud.game = self
	home()


func apply_graphics():
	var quality = setting("graphics", 0)
	var fast = quality == 1 or (quality == 0 and (touch or OS.has_feature("web")))
	var viewport = get_viewport()
	viewport.scaling_3d_scale = .72 if fast else 1.0
	camera.far = 143 if fast else 190
	art.far_clip = camera.far
	camera.environment.fog_depth_end = camera.far - 7.0
	sun.shadow_enabled = quality == 2 or (not fast and not OS.has_feature("web"))
	for paint in [art.material, art.character]:
		paint.set_shader_parameter("fast", fast)
		paint.set_shader_parameter("key_dir", sun.basis.z)


# The web filesystem flushes asynchronously. Mirror just the three numeric
# gains synchronously on release so a quick refresh cannot undo a mute.
func save_mix():
	persist()
	if OS.has_feature("web"):
		var gains = [setting("volume", .7), music_level(), setting("effects_gain", 1.0)]
		var values = JSON.stringify(gains)
		JavaScriptBridge.eval(
			(
				"try { localStorage.setItem('big-trouble.mix.v1', %s) } catch (_) {}"
				% JSON.stringify(values)
			)
		)


func load_web_mix():
	if not OS.has_feature("web"):
		return
	var raw = JavaScriptBridge.eval(
		"try { localStorage.getItem('big-trouble.mix.v1') } catch (_) { null }"
	)
	if not raw is String:
		return
	var gains = JSON.parse_string(raw)
	if not gains is Array or gains.size() != 3:
		return
	for value in gains:
		if not value is float or not is_finite(value) or value < 0 or value > 1:
			return
	for i in 3:
		put(hud.CHANNELS[i], gains[i])


func music_level():
	return setting("music_gain", 1.0 if setting("music", true) else 0.0)


func volume():
	fx.music_gain = music_level()
	fx.effects_gain = setting("effects_gain", 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(setting("volume", .7)))


# Lighting updates at 5 Hz. Hold bright daylight around noon, then let
# shop windows glow through the shorter coral dusk and violet night.
func daylight(seconds):
	var phase = .5 - .5 * cos(TAU * seconds / 150.0)
	var night = smoothstep(.63, .97, phase)
	var dusk = smoothstep(.19, .66, phase) * (1 - night)
	var env = camera.environment
	var sky = env.sky.sky_material
	sky.set_shader_parameter("night", night)
	sky.set_shader_parameter("drift", seconds * .013)
	sky.set_shader_parameter("zenith", sky_tint("0571cd", "50469c", "111c52", dusk, night))
	sky.set_shader_parameter("horizon", sky_tint("91ebff", "ffb25b", "6c5897", dusk, night))
	sky.set_shader_parameter("mist", sky_tint("80cfef", "eb7d79", "393f75", dusk, night))
	sky.set_shader_parameter("cloud", sky_tint("fffbe8", "ffdf94", "505785", dusk, night))
	env.fog_light_color = sky_tint("97daff", "ee8d80", "453e78", dusk, night)
	sky.set_shader_parameter("haze", env.fog_light_color)
	env.ambient_light_color = sky_tint("fff5f2", "ffaa99", "bac6ff", dusk, night)
	sun.light_color = sky_tint("ffedc7", "ff8c43", "739eff", dusk, night)
	sun.light_energy = lerpf(.94, .34, night)
	for paint in [art.material, art.character]:
		paint.set_shader_parameter("night", night)
		paint.set_shader_parameter("dusk", dusk)


func sky_tint(day, sunset, midnight, dusk, night):
	return Color(day).lerp(Color(sunset), dusk).lerp(Color(midnight), night)


func frame_cover():
	if not preview.visible:
		return
	var width = get_viewport().get_visible_rect().size.x
	var extra = clampf((width - 1280.0) / 720.0, -.36, .95)
	camera.fov = 45.0 + maxf(0.0, -extra * 26)
	camera.position = Vector3(-8, 7.8, 25)
	camera.look_at(Vector3(-6.9 - absf(extra) * (6.2 if extra < 0 else 4.0), 7.5, 0))


func home():
	daylight(0)
	equip(setting("chosen"))
	screen = "home"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if city:
		city.queue_free()
		city = null
	shadow.hide()
	preview.show()
	fx.hide()
	hero.position = Vector3.ZERO
	hero.rotation.y = -.4
	hero.scale = Vector3.ONE
	camera.environment.sky.sky_material.set_shader_parameter("cover", true)
	frame_cover()
	labels.clear()


func start(which):
	daylight(0)
	motion = Momentum.new()
	mode = which
	equip(sandbox_giant if mode == "Sandbox" else setting("chosen"))
	unlocked_now = false
	preview.hide()
	camera.environment.sky.sky_material.set_shader_parameter("cover", false)
	shadow.show()
	fx.show()
	fx.reset()
	if city:
		city.queue_free()
	city = City.new()
	add_child(city)
	var free = mode == "Sandbox"
	hud.radar_time = -1
	hud.preview_time = -1
	city.generate(art, sandbox[2] * 24 if free else 54, sandbox[3] * 16 if free else 40)
	if mode == "Challenges" and mission == 0:
		for j in range(-5, 6):
			for side in [-1, 1]:
				city.vehicle("Car", Vector3(side * 5, 0, j * 15))
	size = [.75, 1.0, 1.5, 2.0][sandbox[1]] if free else 1 + .12 * upgrade(7)
	gravity = [15, 36, 66][sandbox[4]] if free else 36
	hero.scale = Vector3.ONE * size
	shadow.scale = Vector3(10, 1, 7) * size
	hero.position = Vector3.ZERO
	if mode == "Challenges" and mission == 7:
		hero.position.x = city.street_life.rail.CENTER
		var trains = city.street_life.rail.trains
		trains[0].node.position.z = -48
		trains[1].node.position.z = 207
		city.vehicle("Bus", hero.position + Vector3.FORWARD * 6)
	hero.rotation.y = PI
	health = stats.health + 25 * upgrade(1)
	stamina = stats.stamina + 20 * upgrade(3)
	held = null
	action = ""
	remaining = 0
	special = 0
	punches = 0
	chain_time = 0
	queued_punch = false
	shake = 0
	freeze = 0
	points = 0
	total = 0
	streak = 0
	combo_time = 0
	level = 0
	spawn_timer = 0
	elapsed = 0
	yaw = 0
	facing = 0
	pitch = .46
	counts.clear()
	labels.clear()
	boss_sent = false
	boss = null
	status_time = 0
	won = false
	reward = 0
	boom = 28 * size
	camera.fov = 66
	resume()
	update_camera()


func resume():
	screen = "play"
	if not touch:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func pause():
	screen = "pause"
	hud.release_all()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func finish(success = false):
	if screen != "play" and screen != "pause":
		return
	won = success
	screen = "result"
	hud.release_all()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if mode in ["Rampage", "Survival"]:
		if points > 0 and not unlocked(1):
			put("giants", setting("giants") + ["Granzilla"])
			unlocked_now = true
		reward = int(points / 160) + total * 2
		put("coins", setting("coins") + reward)
		put("xp", setting("xp") + int(points / 10))
		put("best", max(points, setting("best")))
		put("runs", setting("runs") + 1)
		put("smashed", setting("smashed") + total)
	elif mode == "Challenges" and won:
		put(MISSIONS[mission], true)
		var record = "time_" + MISSIONS[mission]
		if elapsed > 0 and elapsed < setting(record, INF):
			put(record, elapsed)
		if MISSIONS[mission] == "Beat Big Brenda" and not unlocked(5):
			put("giants", setting("giants") + [ROSTER[5].STATS.name])
			unlocked_now = true
	persist()
	action = "dance" if won or health > 0 else "down"
	remaining = 1


func notify(words):
	status = words
	status_time = 1.6


func forward():
	return Vector3.FORWARD.rotated(Vector3.UP, facing if touch else yaw)


func camera_forward():
	return Vector3.FORWARD.rotated(Vector3.UP, yaw)


func press_punch():
	if screen != "play":
		return
	attack("punch")
	motion.charging = action in ["punch", "cross"]
	motion.charge = 0


func release_punch():
	if motion.charging and motion.charge >= .75 and screen == "play" and remaining <= 0:
		attack("heavy")
	motion.charging = false
	motion.charge = 0


func attack(what):
	if screen != "play":
		return
	if what == "jump":
		if not motion.charging:
			motion.jump(self)
		return
	if motion.airborne:
		if what == "stomp":
			motion.dive()
		if what != "grab" or motion.diving:
			return
	if remaining > 0:
		if what == "punch" and action in ["punch", "cross"] and remaining <= .18:
			queued_punch = true
		return
	if what == "flop" and special > 0:
		return
	if what != "punch":
		motion.charging = false
	if what == "trap":
		city.street_life.rail.place_vehicle(self)
		return
	if what == "grab":
		if held:
			what = "throw"
		else:
			held = throws.nearest(self)
			if not held:
				held = city.pick_stone(hero.position, 14 * size)
			if not held:
				notify("Get closer to a vehicle or rubble")
				return
			held.held = true
			held.on_track = false
			held.warning = 0
			held.speed = 0
	if what == "flop":
		special = 12 - upgrade(6) * 1.4
		what = stats.attack
		spins = 0
	if what == "punch":
		punches += 1
		chain_time = .95
		if punches == 2 and not held:
			what = "cross"
		elif punches == 3:
			what = "haymaker"
			punches = 0
			chain_time = 0
	else:
		punches = 0
		chain_time = 0
	action = what
	duration = {
		"punch": .38,
		"cross": .36,
		"heavy": .64,
		"haymaker": .57,
		"stomp": .69,
		"grab": .36,
		"throw": .4,
		"flop": 1.03,
		"hurricane": 1.65,
		"chord": 1.16,
		"kick": .88,
		"tantrum": 2.0,
		"roar": 1.32
	}[what]
	remaining = duration


func power():
	return (
		stats.strength
		* size
		* (1 + .32 * upgrade(0))
		* ([.5, 1.0, 2.0, 5.0][sandbox[5]] if mode == "Sandbox" else 1.0)
	)


func impact():
	var p = hero.position
	if action == "throw" and held:
		held.held = false
		held.node.position = throws.origin(self)
		held.velocity = throws.velocity(self)
		held = null
		fx.play("punch")
		return
	if action == "grab":
		return
	if action == "roar":
		var reach = 38 * size
		fx.play("yell", -3, .34)
		fx.play("boom", -2, .7)
		fx.shockwave(p, reach)
		fx.wave.material_override.albedo_color = Color("baff39")
		fx.burst(p + Vector3.UP * 6, 24, 19)
		shake = .88
		blast(p, reach, power() * 3.2, false, true)
		return
	if action == "kick":
		var aim = forward()
		for car in city.movers:
			if (
				car.held
				or car.kind not in ["Car", "Bus", "Police", "Truck", "Tank", "Armour", "Tanker"]
			):
				continue
			var diff = car.node.position - p
			if diff.length() < 16 * size and diff.dot(aim) > 0:
				car.warning = 0
				car.node.position.y = 4 * size
				car.velocity = aim * (66 + upgrade(4) * 7) + Vector3.UP * 9
		p += aim * 14 * size
		fx.shockwave(p, 15 * size)
		fx.play("punch", 0, .68)
		fx.burst(p, 25, 18)
		shake = .9
		blast(p, 15 * size, power() * 5, true)
		return
	if action == "chord":
		p += forward() * 23 * size
		fx.play("chord", 0)
		fx.shockwave(p, 23 * size)
		fx.burst(p + Vector3.UP * 4, 28, 17)
		shake = .96
		blast(p, 23 * size, power() * 5)
		return
	var radius = 7.0
	var damage = power() * 1.7
	match action:
		"punch", "cross":
			p += forward() * 8 * size
		"heavy":
			p += forward() * 14 * size
			radius = 14
			damage *= 3.5
			fx.play("punch", -1, .57)
			notify("WALLOP!")
		"haymaker":
			p += forward() * 12 * size
			radius = 12
			damage *= 2.5
			fx.play("punch", -2, .74)
			notify("HAYMAKER!")
		"stomp":
			radius = 15 + upgrade(5) * 2
			damage *= 1.25
		"flop":
			radius = 32
			damage *= 4
			p += forward() * 4 * size
	fx.play(
		"punch" if action in ["punch", "cross"] else "boom", 0, 1.17 if action == "cross" else 1.0
	)
	fx.burst(p + Vector3.UP * 2, 12, 9)
	shake = .36 if action in ["punch", "cross"] else .85
	if action in ["flop", "stomp", "haymaker", "heavy"]:
		fx.shockwave(p, radius * size)
	blast(p, radius * size, damage)


func blast(p, radius, damage, skip_flying = false, interrupt = false):
	for o in city.targets(p, radius):
		if o.hp <= 0 or o.held or (skip_flying and o.velocity != Vector3.ZERO):
			continue
		var delta = o.node.position - p
		delta.y = maxf(0, abs(delta.y) - 12 * size)
		if delta.length() < radius + o.radius:
			if interrupt and o.enemy:
				o.warning = 0
				o.cool = maxf(2.5, o.cool)
			hit(o, damage, delta)


func hit(o, damage, impulse = Vector3.ZERO):
	if o.hp <= 0:
		return
	if o.kind == "Rival" and o.brain.exposed > 0:
		damage *= 2
	o.hp -= damage
	var n = o.node
	var p = n.position
	if action != "" and freeze <= 0:
		freeze = .028
	if o.hp > 0:
		o.stage = clampi(ceili(3 * (1.0 - float(o.hp) / o.max_hp)), 1, 3)
		if o.sections.size():
			n.rotation.z = o.stage * .053
			for i in o.sections.size():
				var floor_piece = o.sections[i]
				floor_piece.position.x = sin(i * 3.5) * o.stage * 1.2
				floor_piece.position.y = i * (4 - .64 * o.stage)
				floor_piece.visible = o.stage < 3 or i < ceili(o.sections.size() * .6)
			if o.sections.size() == 1:
				n.scale.y = 1 - .21 * o.stage
		fx.burst(p + Vector3.UP * 5, 9, 10)
		return
	city.remove_target(o)
	if o.kind == "Stone":
		fx.burst(p, 14, 11)
		n.queue_free()
		return
	if o.kind == "Rival":
		boss = null
		notify("Brenda has left the ring!")
	if o.sections.size():
		city.collapse.release(city, o.sections, impulse)
		city.buildings.erase(o)
		city.plots.erase(city.block_id(p))
		city.buildings_near.erase(o)
		city.streets.mark(p, false)
		city.collapse.rubble(city, art, p, o.sections.size())
		fx.play_at(p, "boom", -3, randf_range(.7, 1.2))
	else:
		fx.play_at(p, "crash", -8, randf_range(.8, 1.4))
	fx.burst(p + Vector3.UP * 3, 22, 14)
	n.queue_free()
	streak = mini(streak + 1, 20)
	combo_time = 5
	total += 1
	var gain = City.POINTS[o.kind] * streak
	if o.has("secret"):
		gain += 1000
		notify("Secret found!  " + o.secret + "   +1000")
		if mode != "Sandbox" and not setting(o.secret, false):
			put(o.secret, true)
			persist()
	points += gain
	counts[o.kind] = counts.get(o.kind, 0) + 1
	if o.get("hall", false):
		counts.hall = true
	labels.append({"p": p + Vector3.UP * 6, "text": "+" + str(gain), "life": 1.24})
	shake = .65
	if o.kind == "Train":
		fx.explode(p, 9)
		fx.play_at(p, "boom", -5, .8)
	if o.kind in ["Rival", "Robot", "Officer"]:
		fx.tumble(p, 1.1 if o.kind == "Officer" else 5.0)
	if o.kind in ["Petrol", "Tanker", "Helicopter", "Tank", "Bus", "Car", "Truck", "Robot"]:
		if o.kind in ["Petrol", "Tanker"]:
			fx.explode(p, 18)
			fx.play_at(p, "boom", -1, .61)
			fx.shockwave(p, 30)
			fx.burst(p + Vector3.UP * 3, 45, 24)
			blast(p, 30, 60)
		else:
			fx.explode(p, 5 if o.kind == "Car" else 8)
			blast(p, 8, 23)


func summon_boss():
	boss_sent = true
	var pos = city.streets.spawn(hero.position + camera_forward() * 25)
	if pos.distance_to(hero.position) < 15:
		pos = city.streets.spawn(hero.position - camera_forward() * 25)
	boss = city.vehicle("Rival", pos, true)
	notify("Big Brenda wants a word!")


func response(dt):
	if mode == "Challenges" and mission == 6:
		if not boss_sent:
			summon_boss()
		return
	if mode == "Sandbox" and not sandbox[0]:
		return
	var next = 0
	for minimum in [1, 5, 12, 22, 36, 55, 80]:
		if total >= minimum:
			next += 1
	if mode == "Survival":
		next = maxi(next, mini(7, 1 + int(elapsed / 22)))
	if mode == "Challenges" and mission == 3:
		next = 4
	if next > level:
		level = next
		spawn_timer = 0
		fx.play("siren", -9)
		notify("Response %d   /   %s inbound!" % [level, WAVES[level - 1][0]])
	if level == 7 and not boss_sent:
		summon_boss()
	if not level or boss != null:
		return
	spawn_timer -= dt
	if spawn_timer > 0:
		return
	spawn_timer = maxf(2.4, 6 - level * .53)
	var active = 0
	for o in city.movers:
		if o.enemy:
			active += 1
	for kind in WAVES[level - 1]:
		if active >= (10 if boss_sent else 9):
			break
		if kind == "Rival":
			continue
		var pos = hero.position + camera_forward().rotated(Vector3.UP, randf_range(-1.7, 1.7)) * 32
		if kind in ["Jet", "Helicopter"]:
			pos.y = 14
		else:
			pos = city.streets.spawn(pos)
		city.vehicle(kind, pos, true)
		active += 1


func enemy_step(o, dt):
	if o.kind == "Rival":
		o.brain.tick(self, o, dt)
		return
	var n = o.node
	var delta = hero.position - n.position
	delta.y = 0
	var melee = o.kind in ["Robot", "Rival", "Officer"]
	var flying = o.kind in ["Jet", "Helicopter"]
	var reach = {"Tank": 27, "Armour": 22, "Jet": 32, "Helicopter": 25}.get(
		o.kind, 10 if melee else 18
	)
	var direction = delta.normalized()
	var speed = 6 + level
	if o.warning > 0:
		o.warning -= dt
		if o.warning <= 0:
			fx.burst(o.target, 8, 9)
			fx.play_at(o.target, "punch", -9)
			if hero.position.distance_to(o.target) < o.range_radius * size:
				hero.hurt = .24
				shake = .46
				if mode != "Sandbox":
					health -= 4 + level
			o.cool = {"Officer": 2.6, "Tank": 4.4, "Jet": 3.7}.get(o.kind, 3.4)
			if o.kind == "Jet":
				o.flyby = 1.45
		return
	n.rotation.y = atan2(delta.x, delta.z)
	o.cool -= dt
	if flying:
		if o.get("flyby", 0) > 0:
			if city.responders.fly(city, n, o.heading * dt * 30, dt):
				o.flyby -= dt
			n.rotation.y = atan2(o.heading.x, o.heading.z)
			return
		var step = Vector3.ZERO
		if delta.length() > reach:
			step = direction * dt * 17
		elif o.cool > 0:
			step = (
				(
					direction.rotated(Vector3.UP, o.orbit * PI / 2) * 8
					+ direction * (delta.length() - 18)
				)
				* dt
			)
		city.responders.fly(city, n, step, dt)
	elif delta.length() > reach or not city.streets.clear(n.position, hero.position):
		city.streets.advance(o, hero.position, speed * dt)
		return
	if delta.length() <= reach and o.cool <= 0:
		o.warning = 1.6
		var lead = {"Jet": .85, "Tank": .55, "Rival": .4}.get(o.kind, 0)
		o.target = hero.position + movement * lead + Vector3.UP * .3
		o.target.y = .3
		o.heading = direction


# Substep high-speed throws so a fast bus cannot skip through a small target.
func fly_vehicle(o, dt):
	var n = o.node
	var steps = maxi(1, ceili(o.velocity.length() * dt / 1.5))
	var step = dt / steps
	for i in steps:
		o.velocity.y -= gravity * step
		n.position += o.velocity * step
		n.rotation.x += step * 8
		var collision = n.position.y < 1
		var target = throws.contact(n.position, o, city.targets(n.position, 2))
		if target:
			if target.kind == "Office" and o.kind == "Bus":
				counts.bus_hit = true
			var mass = 1.45 if o.kind in ["Tank", "Bus", "Train", "Stone", "Tanker"] else 1.0
			hit(target, mass * o.velocity.length() * 2.4, o.velocity)
			collision = true
		if collision:
			if o.hp > 0:
				blast(n.position, 12, 100)
				if o.hp > 0:
					hit(o, 999)
			break


func simulate(dt):
	response(dt)
	city.sights.tick(dt)
	for landing in city.collapse.tick(dt, gravity, fx):
		blast(landing.p, 12, landing.damage)
	city.street_life.rail.tick(dt, elapsed, self)
	city.street_life.scan(city.movers, dt)
	for o in city.movers.duplicate():
		if o.kind == "Helicopter":
			o.rotor.rotation.y += dt * 16
		if o.hp <= 0 or o.held:
			continue
		var n = o.node
		if o.velocity != Vector3.ZERO:
			fly_vehicle(o, dt)
		elif o.enemy:
			enemy_step(o, dt)
		elif o.get("on_track", false):
			continue
		elif o.has("cruise"):
			city.street_life.drive(o, dt, elapsed)
		elif o.speed:
			n.position += n.basis.z * o.speed * dt
			n.position.x = wrapf(n.position.x, -245, 245)
			n.position.z = wrapf(n.position.z, -245, 245)
	city.street_life.rail.collisions(self)
	city.responders.separate(city, dt)
	for person in city.civilians:
		if person.node.position.distance_squared_to(hero.position) < 12544:
			city.street_life.walk(person, hero.position, dt, time, fx)


func update_camera(dt = 0.0):
	var pivot = hero.position + Vector3.UP * 8 * size
	pivot.y -= hero.position.y * .32
	var offset = (-camera_forward() * cos(pitch) + Vector3.UP * sin(pitch)) * 28 * size
	# Shorten the boom before it crosses an intact building.
	var distance = offset.length()
	for o in city.nearby(hero.position):
		if o.node.position.distance_squared_to(hero.position) > 6400:
			continue
		var box = AABB(
			o.node.position - Vector3(10, 0, 10),
			Vector3(20, o.get("height", o.sections.size() * 4 + 3), 20)
		)
		var wall = box.intersects_segment(pivot, pivot + offset)
		if wall != null:
			distance = minf(distance, pivot.distance_to(wall) - 1)
	# Pull in immediately at a wall, then ease back without snapping.
	boom = minf(distance, lerpf(boom, distance, 1 - exp(-dt * 9)))
	camera.position = pivot + offset.normalized() * maxf(2, boom)
	hero.visible = boom > 6 * size
	if setting("shake", true):
		camera.position += Vector3(randf() - .5, randf() - .5, 0) * shake
	camera.look_at(pivot)


func _process(delta):
	# Break a slow frame into short movement steps so timing stays consistent.
	var left = minf(.15, delta)
	while left > 0:
		var step = minf(.05, left)
		advance(step)
		left -= step
	hud.queue_redraw()


func advance(dt):
	time += dt
	if preview.visible:
		hero.show()
		var swing = clampf((fmod(time, 8) - 6) * 1.4, 0, 1)
		hero.animate(dt, 0, "punch", swing, false)
		preview.tick(dt, swing)
		hero.rotation.y = -.39 + .12 * sin(time)
		return
	if screen == "result":
		remaining = maxf(0, remaining - dt)
		hero.animate(dt, 1, action, 1 - remaining, false)
		return
	if screen != "play":
		return
	if freeze > 0:
		var stop = minf(dt, freeze)
		freeze -= stop
		dt -= stop
		if dt <= 0:
			return
	if mode == "Challenges" and mission == 7:
		dt = minf(dt, 30.0 - elapsed)
	if int((elapsed + dt) * 5) != int(elapsed * 5):
		daylight(elapsed + dt)
	elapsed += dt
	status_time -= dt
	shake = maxf(0, shake - 2 * dt)
	special = maxf(0, special - dt)
	chain_time = maxf(0, chain_time - dt)
	if chain_time == 0:
		punches = 0
	combo_time -= dt
	if combo_time <= 0:
		streak = 0
	if touch and hud.stick != -1:
		hud.steer()
	var axis = (
		move_input
		+ Vector2(
			int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
		)
	)
	if motion.charging:
		motion.charge = minf(.75, motion.charge + dt)
	motion.lift(self, dt)
	var pace = axis.limit_length().length()
	var running = pace > 0 and (sprint or Input.is_key_pressed(KEY_SHIFT)) and stamina > 1
	if running:
		pace *= 2.2
		stamina -= dt * 16
	else:
		stamina = minf(stats.stamina + 20 * upgrade(3), stamina + dt * 12)
	var pos = (
		hero.position
		+ (
			Vector3(axis.x, 0, axis.y).normalized().rotated(Vector3.UP, yaw)
			* dt
			* pace
			* (stats.speed + upgrade(2))
		)
	)
	if not running or motion.airborne:
		motion.run_up = 0
	for o in city.nearby(pos):
		var diff = pos - o.node.position
		if abs(diff.x) < 10 + 3 * size and abs(diff.z) < 9.5 + 3 * size:
			# A ram can invalidate the nearby list. Footprints never overlap.
			if motion.ram(self, o, pos - hero.position):
				break
			if abs(diff.x) > abs(diff.z):
				pos.x = o.node.position.x + sign(diff.x) * (10 + 3 * size)
			else:
				pos.z = o.node.position.z + sign(diff.z) * (9.5 + 3 * size)
	var prior = hero.position
	hero.position = pos.clamp(Vector3(-247, 0, -247), Vector3(247, 100, 247))
	movement = (hero.position - prior) / maxf(dt, .001)
	if running and not motion.airborne:
		motion.run_up = minf(5, motion.run_up + hero.position.distance_to(prior))
	shadow.position = Vector3(pos.x, .15, pos.z)
	if touch:
		hero.rotation.y = rotate_toward(hero.rotation.y, facing + PI, dt * 21.0)
	else:
		hero.rotation.y = yaw + PI
	step_timer -= dt * pace
	if step_timer <= 0 and pace > 0 and not motion.airborne:
		step_timer = .42
		fx.play("step", -8)
		fx.burst(pos, 2, 3)
	if remaining > 0:
		var contact = duration * (.25 if action in ["stomp", "flop"] else .52)
		if action == "tantrum":
			if spins < 4 and duration - remaining + dt >= (spins + 1) * duration / 4 - .04:
				spins += 1
				var radius = (30 if spins == 4 else 21) * size
				fx.play("boom", -2, 1.55 - spins * .2)
				fx.shockwave(hero.position, radius)
				fx.burst(hero.position, 14, 12)
				shake = .68
				blast(hero.position, radius, power() * (4 if spins == 4 else 2))
		elif action == "hurricane":
			if spins < 3 and duration - remaining + dt >= (spins + .5) * duration / 3:
				spins += 1
				fx.play("punch", -2, .75 + spins * .15)
				shake = .57
				fx.burst(hero.position + Vector3.UP * 6, 16, 15)
				fx.shockwave(hero.position, (17 + 3 * spins) * size, true)
				blast(hero.position, (17 + 3 * spins) * size, power() * 2.4)
		elif remaining > contact and remaining - dt <= contact:
			impact()
		remaining = maxf(0, remaining - dt)
		if remaining <= 0:
			action = ""
			if queued_punch:
				queued_punch = false
				attack("punch")
	hero.animate(dt, pace, action, 1 - remaining / maxf(.01, duration), held != null)
	if action == "":
		motion.pose(hero, held != null)
	if held:
		held.node.position = hero.hand.global_position
		held.node.rotation = Vector3(0, hero.rotation.y - PI / 2, 0)
	simulate(dt)
	fx.tick(dt, gravity, level)
	update_camera(dt)
	for label in labels.duplicate():
		label.life -= dt
		label.p.y += dt * 6
		if label.life <= 0:
			labels.erase(label)
	if health <= 0:
		finish()
	elif mode == "Challenges":
		var done = [
			counts.get("Car", 0) >= 20,
			streak >= 10,
			counts.has("hall"),
			counts.get("Tank", 0) >= 5,
			counts.has("bus_hit"),
			counts.get("Shop", 0) >= city.shop_count,
			counts.has("Rival"),
			counts.get("Train", 0) >= 2
		]
		if done[mission]:
			finish(true)
		elif (mission == 0 and elapsed >= 60) or (mission == 7 and elapsed >= 30):
			finish()
