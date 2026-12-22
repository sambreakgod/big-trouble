extends Node3D

var pool = []
var cursor = 0
var sounds = {}
var voices = []
var slot = 0
var speakers = []
var spatial_slot = 0
var band = []
var note = 0
var music_gain = 1.0
var effects_gain = 1.0
var beat = 0
var timer = 0.0


func build(a):
	build_wave(a)
	build_fire(a)
	var random = RandomNumberGenerator.new()
	random.seed = 43
	for i in 124:
		var n = a.block(
			self,
			Vector3.ZERO,
			Vector3.ONE,
			["ffb83a", "bc6350", "46516a", "fff3d3", "dad3c6"][i % 5],
			i % 5 == 4
		)
		n.hide()
		if i >= 100:
			spare.append({"node": n})
			continue
		pool.append({"node": n, "life": 0.0, "v": Vector3.ZERO, "dust": i % 5 == 4})
	for bank in [voices, band]:
		for i in 6:
			var speaker = AudioStreamPlayer.new()
			add_child(speaker)
			bank.append(speaker)
	for i in 10:
		var speaker = AudioStreamPlayer3D.new()
		speaker.unit_size = 32
		speaker.max_distance = 150
		speaker.max_db = -3
		speaker.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		add_child(speaker)
		speakers.append(speaker)
	for key in [
		"step",
		"punch",
		"crash",
		"boom",
		"siren",
		"yell",
		"kick",
		"bass",
		"high",
		"hat",
		"chord",
		"horn"
	]:
		var wav = AudioStreamWAV.new()
		wav.mix_rate = 22050
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		var duration = (
			{
				"horn": .88,
				"chord": 1.36,
				"boom": .85,
				"crash": .55,
				"siren": 1.2,
				"yell": .46,
				"step": .19
			}
			. get(key, .25)
		)
		var data = PackedByteArray()
		var count = int(duration * wav.mix_rate)
		data.resize(count * 2)
		var phase = 0.0
		for j in count:
			var t = float(j) / count
			var hz = {
				"step": 75,
				"punch": 210,
				"boom": 62,
				"crash": 130,
				"siren": 620 + 210 * sin(t * 14),
				"yell": 730 + 130 * sin(t * 5),
				"kick": 100,
				"bass": 110,
				"high": 440,
				"chord": 110,
				"horn": 277,
				"hat": 900
			}[key]
			if key in ["step", "punch", "boom", "kick"]:
				hz *= 1.6 - t * 1.5
			phase += TAU * hz / wav.mix_rate
			var noise = {"crash": .85, "boom": .47, "step": .18, "punch": .27, "hat": 1.0}.get(
				key, 0
			)
			var sample = lerpf(sin(phase) + .23 * sin(phase * 2), random.randf_range(-1, 1), noise)
			if key == "horn":
				sample = .5 * sin(phase) + .34 * sin(phase * 1.26) + .16 * sin(phase * 2)
			if key == "chord":
				# Root, fifth and octave through soft clipping.
				sample = tanh(2 * (sin(phase) + .82 * sin(1.5 * phase) + .52 * sin(2 * phase)))
			data.encode_s16(j * 2, int(24000 * sample * (1 - t) * (1 - t) * min(1, t * 80)))
		wav.data = data
		sounds[key] = wav


func play_at(p, key, db = -6, pitch = 1.0):
	if effects_gain <= 0:
		return
	var s = speakers[spatial_slot]
	spatial_slot = (spatial_slot + 1) % speakers.size()
	s.position = p
	s.stream = sounds[key]
	s.volume_db = db + linear_to_db(effects_gain)
	s.pitch_scale = pitch
	s.play()


func music_note(key, db, pitch = 1.0):
	if music_gain <= 0:
		return
	var s = band[note]
	note = (note + 1) % band.size()
	s.stream = sounds[key]
	s.volume_db = db + linear_to_db(music_gain)
	s.pitch_scale = pitch
	s.play()


func play(key, db = -6, pitch = 1.0):
	if effects_gain <= 0:
		return
	var s = voices[slot]
	slot = (slot + 1) % voices.size()
	s.stream = sounds[key]
	s.volume_db = db + linear_to_db(effects_gain)
	s.pitch_scale = pitch
	s.play()


func burst(p, amount, force):
	for i in amount:
		var b = pool[cursor]
		cursor = (cursor + 1) % 100
		b.life = randf_range(.56, 1.35)
		b.node.position = p
		b.node.scale = Vector3.ONE * randf_range(.48, 1.8)
		b.v = Vector3(randf_range(-1, 1), randf_range(.3, 1.5), randf_range(-1, 1)) * force
		b.node.show()


func tick(dt, gravity, level):
	step_wave(dt)
	fire_tick(dt)
	update_dolls(dt, gravity)
	timer -= dt
	if timer <= 0 and music_gain > 0:
		timer = .16 - level * .006
		if beat % 4 == 0:
			music_note("kick", -14)
		if beat % 2 == 0:
			music_note("bass", -18, [1.0, 1.0, 1.19, 1.5, .75, .75, .89, 1.19][beat / 2])
		if beat % 4 == 2 or level >= 3:
			music_note("hat", -23)
		if level >= 2 and beat % 3 == 0:
			music_note("high", -24, [1.0, 1.19, 1.5, 2.0][beat % 4])
		beat = (beat + 1) % 16
	for b in pool:
		if b.life <= 0:
			continue
		b.life -= dt
		var n = b.node
		n.position += b.v * dt
		if b.dust:
			b.v *= exp(-dt * 3)
			n.scale += Vector3.ONE * dt * 4
		else:
			b.v.y -= gravity * dt
			n.rotation += Vector3(4, 7, 1) * dt
			if n.position.y < .5:
				n.position.y = .5
				b.v.y = abs(b.v.y) * .4
		if b.life < .25:
			n.scale *= maxf(0, 1 - 9 * dt)
		if b.life <= 0:
			n.hide()


# Small jointed ragdolls use position constraints and a floor instead of a physics server.
var dolls = []
var spare = []
const BONES = [[0, 1], [0, 2], [0, 3], [0, 4], [0, 5]]


func tumble(p, scale_factor):
	if dolls.size() >= 4:
		return
	var doll = {"parts": [], "life": 1.65, "size": scale_factor}
	var launch = Vector3(randf_range(-9, 9), 12, randf_range(-9, 9))
	for offset in [
		Vector3.ZERO,
		Vector3.UP,
		Vector3.LEFT,
		Vector3.RIGHT,
		Vector3(-.6, -.8, 0),
		Vector3(.6, -.8, 0)
	]:
		var part = spare.pop_back()
		part.node.show()
		part.node.position = p + Vector3.UP * scale_factor * 2 + offset * scale_factor
		part.node.scale = Vector3.ONE * scale_factor * .68
		doll.parts.append(
			{"piece": part, "speed": launch + Vector3(randf_range(-5, 5), randf_range(-5, 5), 0)}
		)
	dolls.append(doll)


func update_dolls(dt, gravity):
	if dt <= 0:
		return
	for doll in dolls.duplicate():
		doll.life -= dt
		var parts = doll.parts
		var old = []
		for limb in parts:
			var n = limb.piece.node
			old.append(n.position)
			limb.speed.y -= gravity * dt
			n.position += limb.speed * dt
		for iteration in 3:
			for bone in BONES:
				var a = parts[bone[0]].piece.node
				var b = parts[bone[1]].piece.node
				var delta = b.position - a.position
				var correction = delta.normalized() * (delta.length() - doll.size) * .5
				a.position += correction
				b.position -= correction
		for i in parts.size():
			var limb = parts[i]
			var n = limb.piece.node
			n.position.y = maxf(n.position.y, doll.size * .34)
			limb.speed = (n.position - old[i]) / dt * .98
			if doll.life <= 0:
				n.hide()
				spare.append(limb.piece)
		if doll.life <= 0:
			dolls.erase(doll)


# Reuse a single shockwave surface. Separate arcs taper towards the trailing edge.
var wave
var wave_time = 0.0
var wave_radius = 0.0


func build_wave(art):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		if i % 16 > 12:
			continue
		var a = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 48)
		var b = Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 1) / 48)
		var width = .025 + .006 * (i % 16)
		for point in [a, b, a * (1 - width), b, b * (1 - width), a * (1 - width)]:
			st.add_vertex(point)
		# A torn inner edge and a shorter echo on the same surface.
		if i % 3 == 1:
			st.add_vertex(a * .98)
			st.add_vertex(b * .98)
			st.add_vertex((a + b) * .33 + Vector3.UP * .06)
		if i % 16 < 8:
			for point in [a * .78, b * .78, a * .75, b * .78, b * .75, a * .75]:
				st.add_vertex(point)
	wave = MeshInstance3D.new()
	art.cache["shockwave"] = st.commit()
	wave.mesh = art.cache["shockwave"]
	var colour = StandardMaterial3D.new()
	colour.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	colour.cull_mode = BaseMaterial3D.CULL_DISABLED
	colour.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wave.material_override = colour
	add_child(wave)
	wave.hide()


func shockwave(p, radius, hurricane = false):
	wave.position = p + Vector3.UP * .43
	wave.material_override.albedo_color = Color("ff91e9" if hurricane else "ffed92")
	wave_time = .43
	wave_radius = radius
	wave.scale = Vector3.ONE
	wave.show()


func step_wave(dt):
	if wave_time <= 0:
		return
	wave_time -= dt
	if wave_time <= 0:
		wave.hide()
		return
	var progress = 1 - wave_time / .43
	wave.scale = Vector3.ONE * wave_radius * lerpf(.15, 1, sqrt(progress))
	wave.rotation.y = progress * PI
	wave.material_override.albedo_color.a = 1 - progress * progress


func reset():
	fire_tick(2)
	wave_time = 0
	wave.hide()
	for piece in pool:
		piece.node.hide()
		piece.life = 0
	for doll in dolls:
		for limb in doll.parts:
			limb.piece.node.hide()
			spare.append(limb.piece)
	dolls.clear()


# One reusable mesh per fireball, regardless of how many vehicles chain together.
var smoke = []
var fireballs = []
var next_fire = 0


func build_fire(art):
	# Hot cores and tapered streaks stay bright after sunset. The five
	# billows that outlive them use the same lighting as the surrounding city.
	art.begin()
	for i in 5:
		var d = Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 5)
		var p = d * .35 + Vector3.UP * (.18 if i % 2 else -.09)
		art.part(p, Vector3.ONE * (.81 + .12 * (i % 3)), "42445b" if i % 2 else "625267", true)
	var plume = art.finish("smoke")
	art.begin()
	for i in 7:
		var d = Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 7)
		art.part(d * .49 + Vector3.UP * (i % 3) * .1, Vector3.ONE, "ff4c1e" if i % 2 else "ffa615", true)
	art.part(Vector3.UP * .39, Vector3.ONE * 1.44, "ffeb6a", true)
	art.part(Vector3.UP * .63, Vector3.ONE * 1.12, "fff7c6", true)
	for i in 17:
		var d = Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 17)
		var ray = (d + Vector3.UP * (.19 + (i % 4) * .35)).normalized()
		var side = d.cross(Vector3.UP) * .15
		var tip = ray * (1.22 + (i % 3) * .27)
		for point in [ray * .6 - side, ray * .6 + side, tip]:
			art.surface.set_normal(Vector3.UP)
			art.surface.set_color(Color("ff6b14" if i % 2 else "ffdc38").srgb_to_linear())
			art.surface.add_vertex(point)
	var mesh = art.finish("fire")
	var flame = StandardMaterial3D.new()
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame.vertex_color_use_as_albedo = true
	flame.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0, flame)
	for i in 6:
		var n = art.place(self, mesh)
		n.hide()
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cloud = art.place(self, plume)
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cloud.hide()
		smoke.append({"node": cloud, "life": 0.0, "power": 0.0})
		fireballs.append({"node": n, "life": 0.0, "power": 0.0})


func explode(p, power):
	var cloud = smoke[next_fire]
	cloud.life = 1.8
	cloud.power = power
	cloud.node.position = p + Vector3.UP * 2
	cloud.node.scale = Vector3.ONE
	cloud.node.show()
	var f = fireballs[next_fire]
	next_fire = (next_fire + 1) % fireballs.size()
	f.node.position = p + Vector3.UP * 1.3
	f.power = power
	f.life = .65
	f.node.scale = Vector3.ONE
	f.node.show()


func fire_tick(dt):
	for cloud in smoke:
		if cloud.life <= 0:
			continue
		cloud.life -= dt
		if cloud.life <= 0:
			cloud.node.hide()
			continue
		cloud.node.position += Vector3(2, 7, 0) * dt
		cloud.node.rotation.y += dt * .72
		cloud.node.scale = Vector3(1, 1.35, 1) * cloud.power * .63 * sin(PI * cloud.life / 1.8)
	for f in fireballs:
		if f.life <= 0:
			continue
		f.life -= dt
		if f.life <= 0:
			f.node.hide()
			continue
		var progress = 1 - f.life / .65
		f.node.position.y += dt * f.power
		f.node.rotation.y += dt * 3
		f.node.scale = Vector3.ONE * f.power * maxf(.01, sin(PI * sqrt(progress)))
