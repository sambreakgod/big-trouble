extends Control

const TITLE = preload("res://assets/anton-Anton-Regular.ttf")
const FONT = preload("res://assets/barlowcondensed-BarlowCondensed-Bold.ttf")
const INK = Color("0c142d")
const RIM = Color("506c99")
const NAVY = Color("14223e")
const GOLD = Color("ffdc38")
const WHITE = Color("fff8e6")
const RED = Color("f74251")
const MINT = Color("53f3bd")
const OPTIONS = ["Military", "Giant size", "Traffic", "Civilians", "Gravity", "Strength"]
const VALUES = [
	["Off", "On"],
	["Small", "Normal", "Huge", "Massive"],
	["None", "Light", "Normal", "Busy"],
	["None", "Few", "Normal", "Crowded"],
	["Moon", "Normal", "Heavy"],
	["Half", "Normal", "Double", "Absurd"]
]
const CHANNELS = ["volume", "music_gain", "effects_gain"]
var slider = -1
var slider_finger = -1
var game
var roster_start = 0
var radar = []
var radar_time = -1.0
var buttons = []
var w = 1280.0
var hover = Vector2.ZERO
var stick = -1
var look = -1
var aim_id = -1
var aim_start = Vector2.ZERO
var aiming = false
var preview_time = -1.0
var prediction = {}
var punch_id = -1
var run = -1
const PAD = Vector2(149, 561)
var pointer = Vector2.ZERO
var on_pad = false
var scale_ui = 1.0
var poster = preload("res://scripts/poster.gd").new()


func _ready():
	poster.show_behind_parent = true
	poster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	poster.hide()
	add_child(poster)


func box(x, y, width, height, color):
	draw_rect(Rect2(x, y, width, height), color)


func words(t, x, y, size = 26, color = WHITE, font = FONT, align = 0):
	var offset = font.get_string_size(str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * align * .5
	draw_string(font, Vector2(x - offset, y), str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


# Painted slabs share the original rectangular hit targets. Only the
# corners are clipped, so the whole face remains tappable on a phone.
func slab(x, y, width, height, color, cut = 8.0):
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + cut, y), Vector2(x + width, y),
		Vector2(x + width - cut, y + height), Vector2(x, y + height)
	]), color)


func plaque(x, y, width, height, color = NAVY, edge = RIM, cut = 8.0):
	slab(x - 3, y - 3, width + 6, height + 10, INK, cut)
	slab(x - 1, y - 1, width + 2, height + 2, edge, cut)
	slab(x, y + 1, width, height - 1, color, cut)


func button(id, t, x, y, width, height = 54, color = NAVY, fs = 26):
	var rect = Rect2(x, y, width, height)
	buttons.append([rect, id])
	var active = rect.has_point(hover) and not game.touch
	if active:
		y -= 2
	var face = WHITE if active else color
	var text_color = WHITE if face == NAVY else NAVY
	var accent = RIM if face == NAVY else Color("fffef6")
	plaque(x, y, width, height, face, accent)
	if face == GOLD:
		slab(x + 1, y + height - 5, width - 8, 5, Color("ff9a26"), 1)
	elif face == WHITE:
		slab(x + 1, y + height - 4, width - 8, 4, Color("cfced4"), 1)
	var cx = x + width * .5
	var cy = y + height * .5
	if id == "Rampage":
		var mid = Vector2(cx - 127, cy)
		draw_colored_polygon(PackedVector2Array([
			mid + Vector2(-8, -14), mid + Vector2(13, 0), mid + Vector2(-8, 14)
		]), NAVY)
		for i in 3:
			slab(x + width - 50 + i * 12, y + 3, 19, height - 11, Color(1,.48,.05,.43), 12)
		cx += 9
	words(t, cx, cy + fs * .34 - 1, fs, text_color, FONT, 1)


# Draw each action as a symbol and a word so changes such as SLAM and
# THROW remain legible without changing the position of the touch target.
func action_key(id, label, x, y, face):
	var rect = Rect2(x, y, 102, 82)
	buttons.append([rect, id])
	var active = (id == "run" and run != -1) or (id == "punch" and punch_id != -1)
	active = active or (id == "grab" and aim_id != -1)
	if active:
		face = MINT
		y += 3
	var tint = NAVY if face != NAVY else WHITE
	plaque(x, y, 102, 82, face, WHITE if face != NAVY else RIM)
	var p = Vector2(x + 51, y + 29)
	match id:
		"punch":
			for i in 4:
				box(p.x - 16 + 8 * i, p.y - 13 + abs(i - 1) * 2, 7, 13, tint)
			box(p.x - 16, p.y, 31, 9, tint)
			box(p.x - 11, p.y + 9, 22, 7, tint)
			slab(p.x - 19, p.y - 4, 18, 9, tint, 4)
		"flop":
			icon(p, [-3,-16, 14,-16, 3,-3, 13,-3, -9,18, -3,3, -14,3], tint)
		"run":
			for i in [-1,1]:
				icon(p + Vector2(i * 9,0), [-12,-14,-2,-14,11,0,-2,14,-12,14,1,0], tint)
		"stomp", "jump":
			var dir = 1 if id == "jump" else -1
			icon(p, [-15,2, 0,-15, 15,2, 6,2, 6,12, -6,12, -6,2], tint, dir)
			box(p.x - 17, p.y + 15, 34, 3, tint)
		"grab":
			if label == "THROW":
				icon(p, [-15,11, 1,-5, -7,-13, 15,-15, 13,7, 6,0, -10,16], tint)
			else:
				for i in [-1,1]:
					draw_arc(p + Vector2(i * 3,0), 15, i * PI / 2 + .45, i * PI / 2 + PI - .45, 10, tint, 5)
				draw_circle(p, 8, tint)
		"trap":
			for i in 3:
				slab(p.x - 18 + 12 * i, p.y - 9, 12, 18, tint, 6)
			box(p.x - 18, p.y + 11, 36, 4, tint)
	words(label, p.x - 2, y + 71, 24, tint, FONT, 1)
	if id == "flop" and game.special > 0:
		var duration = 12.0 - game.upgrade(6) * 1.4
		box(x + 7, y + 76, 81 * (1.0 - game.special / duration), 4, MINT)


func icon(origin, coords, color, dir = 1):
	var points = PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(origin + Vector2(coords[i], coords[i + 1] * dir))
	draw_colored_polygon(points, color)


func _draw():
	if not game:
		return
	buttons.clear()
	var view = get_viewport_rect().size
	scale_ui = minf(1, view.x / 1030.0)
	w = view.x / scale_ui
	draw_set_transform(Vector2(0, (720 - 720 * scale_ui) / 2), 0, Vector2.ONE * scale_ui)
	poster.visible = game.screen == "home"
	match game.screen:
		"home":
			menu()
		"play":
			gameplay()
		_:
			panel()


func menu():
	var x = maxf(44, (w - 1280) * .27 + 122)
	poster.fit(x, scale_ui)
	button("Rampage", "PLAY  RAMPAGE", x, 430, 433, 63, GOLD, 34)
	for i in 3:
		var t = ["Sandbox", "Challenges", "Survival"][i]
		button(t, t.to_upper(), x + i * 148, 510, 137, 51, NAVY, 23)
	for i in 3:
		var t = ["Giants", "Upgrades", "Statistics"][i]
		button(t, t.to_upper(), x + i * 148, 576, 137, 51, NAVY, 23)
	button("Settings", "SETTINGS", x, 643, 211, 42, WHITE, 21)
	button("Credits", "CREDITS", x + 222, 643, 211, 42, WHITE, 21)
	var hero_name = game.stats.get("short", game.stats.name).to_upper()
	plaque(w - 318, 626, 275, 59)
	slab(w - 298, 609, 237, 27, MINT)
	words("L I T T L E   B O T T O M    /    U K", w - 180, 628, 16, NAVY, FONT, 1)
	words(hero_name, w - 180, 675, 35, GOLD, TITLE, 1)


func panel():
	box(0, -400, w, 1520, Color(0.03, .08, .19, .56))
	var x = w / 2 - 315
	plaque(x, 44, 630, 636, NAVY, RIM, 0)
	box(x, 44, 630, 8, GOLD)
	for side in [-1, 1]:
		for i in 3:
			slab(w / 2 + side * (215 + i * 21) - 12, 80, 23, 40, Color("345483"), 12)
	var name_text = game.screen.to_upper()
	if game.screen == "result":
		name_text = "JOB DONE!" if game.won else "THAT'S YOUR LOT"
	words(name_text, w / 2, 127, 53, GOLD, TITLE, 1)
	match game.screen:
		"Giants":
			for i in range(roster_start, mini(roster_start + 4, game.ROSTER.size())):
				var info = game.ROSTER[i].STATS
				var y = 145 + (i - roster_start) * 111
				box(x + 30, y, 570, 103, Color("26395c"))
				words(info.name.to_upper(), x + 48, y + 33, 26, GOLD, TITLE)
				words(
					(
						"%d HP   /   %d STR   /   %s SPD   /   %d SP"
						% [info.health, info.strength, info.speed, info.stamina]
					),
					x + 48,
					y + 63,
					20
				)
				words(info.special, x + 48, y + 91, 22, MINT)
				if game.unlocked(i):
					var current = i == game.setting("chosen")
					button(
						"pick" + str(i),
						"SELECTED" if current else "CHOOSE",
						x + 405,
						y + 23,
						178,
						51,
						GOLD if current else WHITE
					)
				else:
					var hint = (
						"Bank a score to unlock" if i == 1 else "Beat Big Brenda in Challenges"
					)
					words(hint, x + 585, y + 88, 20, WHITE, FONT, 2)
		"pause":
			button("resume", "RESUME", x + 90, 219, 450, 70, GOLD)
			button("finish", "END SESSION", x + 90, 316, 450, 70, WHITE)
			if game.touch:
				words("Hold the street or stick to move and aim", w / 2, 481, 24, WHITE, FONT, 1)
				words("Drag to steer    /    Lift to stop", w / 2, 520, 24, MINT, FONT, 1)
				words(
					"Swipe the map or use a second finger to look", w / 2, 559, 24, WHITE, FONT, 1
				)
				return
			words(
				"WASD  Move    /    Shift  Sprint    /    Mouse  Look",
				w / 2,
				481,
				24,
				WHITE,
				FONT,
				1
			)
			words("Hold Punch to charge   /   RMB  Grab or throw", w / 2, 520, 24, WHITE, FONT, 1)
			words(
				"E  Jump    /    Space  Stomp or slam    /    Q  " + game.stats.special,
				w / 2,
				559,
				24,
				WHITE,
				FONT,
				1
			)
			return
		"result":
			words(str(game.points) + "  HAVOC", w / 2, 247, 63, WHITE, TITLE, 1)
			var summary = "%d wrecked    /    %d seconds" % [game.total, game.elapsed]
			if game.mode == "Challenges" and game.won:
				summary = (
					"%.2fs   /   Best %.2fs"
					% [game.elapsed, game.setting("time_" + game.MISSIONS[game.mission])]
				)
			words(summary, w / 2, 320, 32, MINT, FONT, 1)
			words(
				(
					"+%d COINS" % game.reward
					if game.mode in ["Rampage", "Survival"]
					else game.mode.to_upper()
				),
				w / 2,
				390,
				35,
				GOLD,
				FONT,
				1
			)
			if game.unlocked_now:
				var reward = "THE ABOMINATION" if game.mode == "Challenges" else "GRANZILLA"
				words(reward + " UNLOCKED!", w / 2, 435, 25, MINT, FONT, 1)
			button("again", "GO AGAIN", x + 100, 462, 430, 68, GOLD)
		"Sandbox":
			for i in 6:
				words(OPTIONS[i], x + 50, 195 + i * 58, 28)
				button(
					"opt" + str(i),
					VALUES[i][game.sandbox[i]],
					x + 316,
					162 + i * 58,
					260,
					43,
					WHITE
				)
			button(
				"switch",
				(
					game.ROSTER[game.sandbox_giant].STATS.get(
						"short", game.ROSTER[game.sandbox_giant].STATS.name
					)
					+ "  >"
				),
				x + 55,
				530,
				212,
				53,
				MINT
			)
			button("free", "START SANDBOX", x + 278, 530, 297, 53, GOLD)
		"Challenges":
			for i in game.MISSIONS.size():
				var task = game.MISSIONS[i]
				var best = game.setting("time_" + task)
				var suffix = "   /   DONE" if game.setting(task, false) else ""
				if best > 0:
					suffix = "   /   %.2fs" % best
				button("job" + str(i), task + suffix, x + 55, 147 + i * 56, 520, 49, WHITE)
		"Upgrades":
			words(str(game.setting("coins")) + " COINS", w / 2, 164, 25, MINT, FONT, 1)
			for i in 8:
				var count = game.setting(game.UPGRADES[i])
				words(game.UPGRADES[i], x + 60, 211 + i * 51, 26)
				words(str(count) + " / 5", x + 272, 211 + i * 51, 26, MINT)
				button(
					"buy" + str(i),
					"MAX" if count == 5 else str(game.cost(i)) + " coins",
					x + 380,
					181 + i * 51,
					187,
					38,
					GOLD if game.setting("coins") >= game.cost(i) else WHITE,
					23
				)
		"Settings":
			button(
				"graphics",
				"Graphics   " + ["Auto", "Fast", "Quality"][game.setting("graphics")],
				x + 55,
				151,
				520,
				57,
				WHITE
			)
			var gains = [
				game.setting("volume", .7), game.music_level(), game.setting("effects_gain", 1.0)
			]
			for i in 3:
				var y = 254 + i * 67
				words(["Master", "Music", "Effects"][i], x + 55, y + 8, 25, WHITE)
				box(x + 184, y - 5, 300, 10, Color("40567a"))
				box(x + 184, y - 5, 300 * gains[i], 10, MINT)
				draw_circle(Vector2(x + 184 + 300 * gains[i], y), 14, GOLD)
				words("%d%%" % roundi(gains[i] * 100), x + 575, y + 8, 23, WHITE, FONT, 2)
			button(
				"shake",
				"Camera shake   " + ("ON" if game.setting("shake", true) else "OFF"),
				x + 55,
				440,
				520,
				57,
				WHITE
			)
			button(
				"sens",
				"Sensitivity   %.1fx" % game.setting("sens", 1.0),
				x + 55,
				519,
				520,
				57,
				WHITE
			)
		_:
			var lines = [
				"BREAKGOD STUDIOS",
				"BIG TROUBLE   /   Beta 0.9",
				"Built with Godot 4.3",
				"Anton & Barlow Condensed   /   OFL"
			]
			if game.screen == "Statistics":
				lines = []
				for key in ["best", "runs", "smashed", "xp", "coins"]:
					lines.append(key.to_upper() + "   /   " + str(game.setting(key)))
			if game.screen == "Statistics":
				lines.append(
					(
						"Secrets   /   %d of 3"
						% (
							int(game.setting("Tea Time", false))
							+ int(game.setting("Wheel Deal", false))
							+ int(game.setting("Off the Rails", false))
						)
					)
				)
			for i in lines.size():
				words(lines[i], w / 2, 235 + i * 69, 32, MINT if i == 0 else WHITE, FONT, 1)
	if game.screen == "Giants":
		button("home", "BACK TO MENU", x + 30, 605, 264, 48, WHITE, 23)
		button(
			"more",
			"MORE GIANTS  >" if roster_start == 0 else "<  FIRST GIANTS",
			x + 310,
			605,
			290,
			48,
			GOLD,
			23
		)
	else:
		button("home", "BACK TO MENU", x + 55, 605, 520, 48, WHITE, 23)


func meter(x, y, ratio, colour, width = 195):
	box(x, y, width, 12, Color("374565"))
	var value = width * clampf(ratio, 0, 1)
	box(x, y, value, 12, colour)
	box(x, y, value, 3, colour.lightened(.35))
	if width == 195:
		for i in range(1, 5):
			box(x + 39 * i, y, 2, 12, NAVY)


func throw_guide():
	var g = game
	if not g.held:
		preview_time = -1
		var vehicle = g.throws.nearest(g)
		if vehicle and g.remaining <= 0:
			# Keep the chevron just above the roof. A bus is almost
			# twice as tall as the car directly in front of Barry.
			var height = {"Car": 2.5, "Police": 2.8, "Tank": 3.3}.get(vehicle.kind, 5.0)
			var top = vehicle.node.position + Vector3.UP * (height + .12 * sin(g.time * 5))
			if not g.camera.is_position_behind(top):
				var pt = project(top)
				draw_polyline(
					PackedVector2Array([pt + Vector2(-13, -10), pt, pt + Vector2(13, -10)]),
					NAVY,
					10
				)
				draw_polyline(
					PackedVector2Array([pt + Vector2(-13, -10), pt, pt + Vector2(13, -10)]), GOLD, 5
				)
		return
	if preview_time < 0 or g.elapsed - preview_time >= .075:
		prediction = g.throws.predict(g)
		preview_time = g.elapsed
	var colour = GOLD if prediction.kind == "Street" else MINT
	for i in prediction.path.size():
		var pos = prediction.path[i]
		if g.camera.is_position_behind(pos):
			continue
		var pt = project(pos)
		if i == prediction.path.size() - 1:
			draw_arc(pt, 19, 0, TAU, 24, NAVY, 9)
			draw_arc(pt, 19, 0, TAU, 24, colour, 5)
		draw_circle(pt, 6, NAVY)
		draw_circle(pt, 3.5, colour)
	if g.remaining <= 0:
		var caption = g.held.kind.to_upper() + "   >   " + prediction.kind.to_upper()
		plaque(20, 140, 269, 42)
		words(caption, 154, 169, 22, colour, FONT, 1)
		if g.touch and not aiming:
			slab(20, 182, 269, 33, NAVY)
			words("Drag THROW to aim", 154, 206, 21, WHITE, FONT, 1)


func gameplay():
	var g = game
	throw_guide()
	plaque(20, 19, 269, 112)
	for i in 3:
		slab(232 + i * 13, 32, 16, 21, Color("335581"), 7)
	words(g.stats.get("short", g.stats.name).to_upper(), 36, 53, 27, GOLD)
	words("HP", 36, 85, 20)
	meter(73, 72, float(g.health) / (g.stats.health + 25 * g.upgrade(1)), RED)
	words("SP", 36, 113, 20)
	meter(73, 100, float(g.stamina) / (g.stats.stamina + 20 * g.upgrade(3)), MINT)
	plaque(w / 2 - 154, 19, 308, 71, NAVY, GOLD)
	for side in [-1, 1]:
		slab(w / 2 + side * 138 - 6, 34, 13, 41, GOLD, 6)
	var score_size = 34 if g.points >= 100000 else 40
	words(str(g.points) + "  HAVOC", w / 2, 70, score_size, GOLD, TITLE, 1)
	if g.streak > 1:
		var title = "Minor Mayhem"
		if g.streak >= 3:
			title = "Absolute Carnage"
		if g.streak >= 5:
			title = "National Emergency"
		if g.streak >= 10:
			title = "Proper Mental"
		if g.streak >= 20:
			title = "Absolute Unit"
		slab(w / 2 - 154, 96, 308, 48, GOLD)
		words("x%d   %s" % [g.streak, title], w / 2, 130, 27, NAVY, FONT, 1)
		meter(w / 2 - 154, 144, g.combo_time / 5, RED, 308)
	button("pause", "II", w - 80, 19, 58, 51, WHITE)
	var center = Vector2(w - 121, 172)
	draw_circle(center, 89, INK)
	draw_circle(center, 85, RIM)
	draw_circle(center, 82, NAVY)
	draw_circle(center, 78, Color("263d5c"))
	for radius in [34, 65]:
		draw_arc(center, radius, 0, TAU, 48, Color("385978"), 2)
	for i in 8:
		var tick = Vector2.from_angle(i * PI / 4)
		draw_line(center + tick * 76, center + tick * 83, WHITE, 2)
	# Heading wedge, oriented independently of the camera when steering.
	var heading = g.yaw - g.facing if g.touch else 0.0
	draw_arc(center, 84, heading - 2.09, heading - 1.05, 24, MINT, 4)
	if g.elapsed < radar_time or g.elapsed - radar_time > .1:
		radar_time = g.elapsed
		radar.clear()
		for item in g.city.buildings + g.city.movers:
			if (
				item.kind == "Train"
				or item.node.position.distance_squared_to(g.hero.position) < 11025
			):
				radar.append(item)
	for o in radar:
		if o.hp <= 0 or not is_instance_valid(o.node):
			continue
		var d = o.node.position - g.hero.position
		var v = Vector2(d.x, d.z).rotated(g.yaw) * .76
		if o.kind == "Train":
			var marker = center + v.limit_length(74)
			draw_circle(marker, 8, NAVY)
			draw_circle(marker, 6, GOLD)
			continue
		if v.length() > 76:
			continue
		if o.enemy:
			draw_circle(center + v, 4, RED)
		elif o.sections.size():
			draw_rect(Rect2(center + v - Vector2(6, 6), Vector2(12, 12)), Color("93a7bd"))
		elif o.kind in ["Car", "Bus"]:
			draw_circle(center + v, 2, GOLD)
	draw_circle(center, 14, NAVY)
	var arrow = PackedVector2Array()
	for tip in [Vector2(0, -12), Vector2(-8, 8), Vector2(8, 8)]:
		arrow.append(center + tip.rotated(heading))
	draw_colored_polygon(arrow, MINT)
	plaque(w - 280, 19, 190, 51)
	words("RESPONSE    %d / 7" % g.level, w - 183, 47, 23, WHITE, FONT, 1)
	for i in 7:
		slab(w - 266 + i * 23, 54, 21, 8, RED if i < g.level else RIM, 3)
	plaque(w - 227, 263, 212, 34)
	words(g.city.DISTRICTS[g.city.district(g.hero.position)], w - 121, 287, 23, WHITE, FONT, 1)
	if g.boss != null:
		var boss = g.boss
		var state = "FURIOUS" if boss.hp <= boss.max_hp * .5 else "HEAVYWEIGHT"
		if boss.brain.exposed > 0:
			state = "COUNTER x2"
		elif boss.warning > 0:
			state = boss.brain.strike.to_upper() + "!"
		if boss.brain.exposed > 0 or (boss.warning > 0 and boss.brain.strike == "quake"):
			var counter = boss.brain.exposed > 0
			# Leave enough airtime to clear the quake even under heavy gravity.
			var jump_now = boss.warning <= minf(1.3, 45.0 * sqrt(g.size) / g.gravity)
			var cue = "HIT HER!" if counter else ("JUMP NOW!" if jump_now else "GET READY")
			var colour = MINT if counter else (GOLD if jump_now else RED)
			box(w / 2 - 112, 222, 224, 44, colour)
			words(cue, w / 2, 253, 26, NAVY, TITLE, 1)
			meter(
				w / 2 - 112,
				266,
				boss.brain.exposed / 2 if counter else boss.warning / boss.brain.windup,
				colour,
				224
			)
		plaque(w / 2 - 154, 163, 308, 55)
		words("BIG BRENDA   /   " + state, w / 2, 191, 22, GOLD, FONT, 1)
		meter(w / 2 - 140, 199, float(boss.hp) / boss.max_hp, RED, 280)
	for o in g.city.movers:
		if o.warning <= 0:
			continue
		var last
		for j in 25:
			var p = (
				o.target
				+ Vector3.FORWARD.rotated(Vector3.UP, j * TAU / 24) * o.range_radius * g.size
			)
			if g.camera.is_position_behind(p):
				continue
			var pt = project(p)
			if last != null:
				draw_line(last, pt, RED, 5)
			last = pt
		if not g.camera.is_position_behind(o.node.position):
			var pt = project(o.node.position + Vector3.UP * 5)
			draw_circle(pt, 17, RED)
			draw_arc(
				pt,
				22,
				-PI / 2,
				TAU * (1 - o.warning / (o.brain.windup if o.kind == "Rival" else 1.6)) - PI / 2,
				32,
				GOLD,
				4
			)
			words("!", pt.x, pt.y + 9, 28, WHITE, FONT, 1)
	for label in g.labels:
		if g.camera.is_position_behind(label.p):
			continue
		var pt = project(label.p)
		var fs = 30 + roundi(8 * smoothstep(.89, 1.22, label.life))
		var length_px = TITLE.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(TITLE, pt - Vector2(length_px * .5, -2), label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, INK)
		words(label.text, pt.x, pt.y, fs, GOLD, TITLE, 1)
	var objective = {
		"Rampage": "Smash everything. Stay alive.",
		"Survival": "Survive   /   %ds" % g.elapsed,
		"Sandbox": "Free play   /   Infinite health",
		"Challenges": g.MISSIONS[g.mission]
	}[g.mode]
	if g.mode == "Challenges" and g.mission == 0:
		objective = "%d / 20 cars    •    %ds" % [g.counts.get("Car", 0), 60 - g.elapsed]
	if g.status_time > 0:
		objective = g.status
	if g.mode == "Challenges" and g.mission == 7:
		objective = (
			"Wreck trains   %d / 2    •    %ds" % [g.counts.get("Train", 0), ceili(30 - g.elapsed)]
		)
	if g.status_time > 0 and g.status.begins_with("Secret found!"):
		objective = g.status
	var objective_width = maxf(266, FONT.get_string_size(objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 48)
	var objective_y = 644 if g.touch else 599
	plaque((w - objective_width) / 2, objective_y, objective_width, 45)
	words(objective, w / 2, objective_y + 31, 24, WHITE, FONT, 1)
	var cooldown = "%.1fs" % g.special if g.special > 0 else g.stats.button
	var punch = "SMASH" if g.punches == 2 else "PUNCH"
	if g.motion.airborne:
		plaque(w / 2 - 87, 539, 174, 43)
		words("INCOMING!" if g.motion.diving else "SLAM READY", w / 2, 567, 21, GOLD, FONT, 1)
	elif g.motion.charging and g.motion.charge > .38:
		plaque(w / 2 - 87, 539, 174, 43)
		words("RELEASE!" if g.motion.charge >= .75 else "CHARGING", w / 2, 567, 21, GOLD, FONT, 1)
		meter(w / 2 - 87, 579, g.motion.charge / .75, MINT, 174)
	elif g.punches:
		plaque(w / 2 - 87, 539, 174, 43)
		words("HAYMAKER READY" if g.punches == 2 else "PUNCH AGAIN", w / 2, 567, 21, GOLD, FONT, 1)
		meter(w / 2 - 87, 579, g.chain_time / .95, GOLD, 174)
	elif g.motion.run_up >= 5 and g.stamina >= 12:
		plaque(w / 2 - 87, 539, 174, 43)
		words("RAM READY", w / 2, 567, 21, MINT, FONT, 1)
	var stomp = "SLAM" if g.motion.airborne else "STOMP"
	var grab = "THROW" if g.held else "GRAB"
	var spot = g.city.street_life.rail.trap_spot(g) if g.remaining <= 0 else null
	if spot != null:
		if not g.camera.is_position_behind(spot):
			var pt = project(spot)
			draw_arc(pt, 21, 0, TAU, 24, NAVY, 9)
			draw_arc(pt, 21, 0, TAU, 24, MINT, 5)
		if g.touch:
			action_key("trap", "BLOCK", w - 259, 387, MINT)
		else:
			box(w / 2 - 123, 487, 246, 40, NAVY)
			words("R   BLOCK TRACK", w / 2, 515, 24, MINT, FONT, 1)
	if g.touch:
		draw_circle(PAD, 99, Color(.04, .08, .18, .57))
		draw_arc(PAD, 94, 0, TAU, 48, Color(.93, .97, 1, .65), 3, true)
		for i in 4:
			var dir = Vector2.from_angle(i * PI / 2)
			var side = dir.orthogonal() * 12
			draw_colored_polygon(PackedVector2Array([
				PAD + dir * 86, PAD + dir * 74 - side, PAD + dir * 74 + side
			]), WHITE)
		var thumb = PAD + g.move_input * 68
		draw_circle(thumb, 44, NAVY)
		draw_circle(thumb, 38, WHITE)
		draw_arc(thumb, 30, .15, PI - .15, 24, Color("c9ccdb"), 5, true)
		if stick != -1 and not on_pad:
			draw_arc(pointer, 33, 0, TAU, 32, NAVY, 8, true)
			draw_arc(pointer, 33, 0, TAU, 32, GOLD, 4, true)
		for i in 6:
			var x = w - [147, 259, 147, 259, 375, 147][i]
			var y = [595, 595, 490, 490, 490, 387][i]
			var face = NAVY
			if i == 0 or (i == 1 and g.motion.airborne):
				face = GOLD
			elif (i == 3 and g.special <= 0) or (i == 2 and g.held):
				face = MINT
			action_key(
				["punch", "stomp", "grab", "flop", "run", "jump"][i],
				[punch, stomp, grab, cooldown, "RUN", "JUMP"][i], x, y, face
			)
	else:
		var keys = ["WASD", "SHIFT", "LMB", "RMB", "E", "SPACE", "Q"]
		var names = ["MOVE", "RUN", punch, grab, "JUMP", stomp, cooldown]
		plaque(w / 2 - 446, 657, 892, 43)
		var pos = w / 2 - 428
		for i in keys.size():
			var key_width = FONT.get_string_size(keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 15
			slab(pos, 664, key_width, 29, GOLD, 4)
			words(keys[i], pos + key_width * .5, 685, 19, NAVY, FONT, 1)
			words(names[i], pos + key_width + 6, 686, 21, WHITE)
			pos += [136, 125, 134, 133, 95, 148, 96][i]


func project(pos):
	return local_point(game.camera.unproject_position(pos))


func local_point(pos):
	return (pos - Vector2(0, (720 - 720 * scale_ui) / 2)) / scale_ui


func click(id, index):
	var g = game
	var i = int(id.right(1))
	if id.begins_with("pick"):
		g.select_giant(i)
	elif id == "more":
		roster_start = 4 if roster_start == 0 else 0
	elif id == "Giants":
		roster_start = 4 if g.setting("chosen") >= 4 else 0
		g.screen = id
	elif id == "switch":
		g.sandbox_giant = (g.sandbox_giant + 1) % g.ROSTER.size()
	elif id.begins_with("opt"):
		g.sandbox[i] = (g.sandbox[i] + 1) % VALUES[i].size()
	elif id.begins_with("buy"):
		g.buy(i)
	elif id.begins_with("job"):
		g.mission = i
		g.start("Challenges")
	elif id in ["graphics", "shake", "sens"]:
		match id:
			"graphics":
				g.put("graphics", (g.setting("graphics") + 1) % 3)
				g.apply_graphics()
			"shake":
				g.put("shake", not g.setting("shake", true))
			"sens":
				g.put("sens", .5 + fmod(g.setting("sens", 1.0), 2))
		g.persist()
	else:
		match id:
			"home":
				g.home()
			"Rampage", "Survival":
				g.start(id)
			"free":
				g.start("Sandbox")
			"again":
				g.start(g.mode)
			"pause":
				g.pause()
			"resume":
				g.resume()
			"finish":
				g.finish()
			"run":
				run = index
				g.sprint = true
			"punch":
				punch_id = index
				g.press_punch()
			"jump", "grab", "flop", "stomp", "trap":
				g.attack(id)
			_:
				g.screen = id


func release_all():
	aim_id = -1
	aiming = false
	punch_id = -1
	game.motion.charging = false
	stick = -1
	look = -1
	run = -1
	game.sprint = false
	game.move_input = Vector2.ZERO


# Use the unshaken camera so footsteps and jumps cannot reverse the controls.
func street_direction(point):
	var distance = maxf(2.0, game.boom / game.size)
	var pitch = game.pitch
	var depth = distance + 8.0 * sin(pitch)
	var height = distance * sin(pitch) + 8.0
	var focal = 360.0 / (scale_ui * tan(deg_to_rad(game.camera.fov * .5)))
	var feet = minf(360 + 8 * cos(pitch) * focal / depth, 570)
	var offset = point - Vector2(w * .5, feet)
	# Perspective foreshortens forward movement more than lateral movement.
	return [offset, Vector2(offset.x * height / depth, offset.y)]


func steer():
	var offset = pointer - PAD
	var direction = offset
	if not on_pad:
		var street = street_direction(pointer)
		offset = street[0]
		direction = street[1]
	var deadzone = 8.0 if on_pad else 18.0
	var speed = clampf((offset.length() - deadzone) / (68.0 - deadzone), 0, 1)
	game.move_input = direction.normalized() * speed
	if speed > 0 and not aiming and game.action != "throw":
		game.facing = game.yaw + atan2(-direction.x, -direction.y)


func turn(delta):
	game.yaw -= delta.x * .004 * game.setting("sens", 1.0)
	game.pitch = clampf(game.pitch + delta.y * .003 * game.setting("sens", 1.0), .12, 1.04)


func adjust_gain(x):
	var gain = clampf(roundf((x - (w / 2 - 131)) / 15) / 20, 0, 1)
	game.put(CHANNELS[slider], gain)
	game.volume()


func mix_input(e):
	var mouse = e is InputEventMouseButton or e is InputEventMouseMotion
	if not mouse and not (e is InputEventScreenTouch or e is InputEventScreenDrag):
		return false
	if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT:
		return false
	var idx = -2 if mouse else e.index
	var p = local_point(e.position)
	var motion = e is InputEventMouseMotion or e is InputEventScreenDrag
	if slider == -1:
		if motion or not e.pressed or p.x < w / 2 - 156 or p.x > w / 2 + 194:
			return false
		var row = roundi((p.y - 254) / 67)
		if row < 0 or row > 2 or absf(p.y - 254 - row * 67) > 30:
			return false
		slider = row
		slider_finger = idx
	elif idx != slider_finger:
		return true
	adjust_gain(p.x)
	if not motion and not e.pressed:
		game.save_mix()
		if slider == 1:
			game.fx.music_note("high", -15)
		else:
			game.fx.play("punch", -10)
		slider = -1
	return true


func _input(e):
	if not game:
		return
	if game.screen == "Settings" and mix_input(e):
		return
	var play = game.screen == "play"
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE, KEY_P:
				if play:
					game.pause()
				elif game.screen == "pause":
					game.resume()
			KEY_R:
				game.attack("trap")
			KEY_E:
				game.attack("jump")
			KEY_SPACE:
				game.attack("stomp")
			KEY_Q:
				game.attack("flop")
	elif e is InputEventMouseMotion:
		hover = local_point(e.position)
		if play and not game.touch:
			turn(e.relative)
	elif e is InputEventScreenDrag:
		if e.index == aim_id and play and game.held:
			var point = local_point(e.position)
			if point.distance_to(aim_start) > 24:
				aiming = true
			var direction = street_direction(point)[1]
			if aiming and direction.length() > 18:
				game.facing = game.yaw + atan2(-direction.x, -direction.y)
		if e.index == stick:
			pointer = local_point(e.position)
			steer()
		if e.index == look:
			turn(e.relative)
	elif e is InputEventScreenTouch or e is InputEventMouseButton:
		var finger = e is InputEventScreenTouch
		var idx = e.index if finger else -2
		if finger:
			game.touch = true
		if not e.pressed:
			if finger and idx == aim_id:
				aim_id = -1
				aiming = false
				if play and game.held and not e.canceled:
					game.attack("grab")
				return
			if idx == punch_id and (finger or e.button_index == MOUSE_BUTTON_LEFT):
				punch_id = -1
				game.release_punch()
			if idx == stick:
				stick = -1
				game.move_input = Vector2.ZERO
			if idx == look:
				look = -1
			if idx == run:
				run = -1
				game.sprint = false
			return
		var p = local_point(e.position)
		if not play or finger or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			for b in buttons:
				if b[0].has_point(p):
					if finger and b[1] == "grab" and game.held:
						if aim_id == -1:
							aim_id = idx
							aim_start = p
							aiming = false
						return
					click(b[1], idx)
					return
		if play:
			if not finger and not game.touch and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				game.resume()
			if finger:
				var map_touch = p.distance_to(Vector2(w - 121, 172)) <= 87
				if stick == -1 and not map_touch:
					stick = idx
					pointer = p
					on_pad = p.distance_to(PAD) <= 110
					steer()
				elif look == -1:
					look = idx
			elif e.button_index == MOUSE_BUTTON_LEFT:
				click("punch", idx)
			elif e.button_index == MOUSE_BUTTON_RIGHT:
				game.attack("grab")
