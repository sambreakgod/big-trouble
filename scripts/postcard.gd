extends Node3D

# The title is a live miniature of Little Bottom. Use the actual destructible
# architecture and the selected giant, framed by the two secret landmarks.
var rooftop
var backdrop


func build(city, art):
	backdrop = city
	add_child(city)
	city.art = art
	for i in range(-4, 5):
		var tower = city.building(
			Vector3(20 * i, -23 - abs(i % 3) * 3, -53),
			"Tower" if i % 3 else "Office", city.PALETTE[abs(i + 2) % 7]
		)
		tower.node.rotation.y = -.17 * signi(i)
	# The middle distance stays low around the face.
	for i in range(-4, 5):
		var b = city.building(
			Vector3(11 * i, -2, -20 - abs(i % 2) * 6),
			"Shop" if i % 2 else "Office", city.PALETTE[abs(i + 4) % 7]
		)
		b.node.scale = Vector3.ONE * .5
		b.node.rotation.y = .21
	city.sights.clocktower(city, Vector3(-7.4, -2.7, -11))
	var clock = city.buildings.back().node
	clock.scale = Vector3.ONE * .51
	clock.rotation.y = .33
	city.sights.big_wheel(city, Vector3(13.7, -1, -13))
	city.sights.wheel.node.scale = Vector3.ONE * .68
	city.sights.wheel.node.rotation.y = -.44
	for i in range(-4, 5):
		var b = city.building(
			Vector3(i * 6.5, -.2 + .4 * (i % 3), 6 + abs(i % 2) * 2),
			"House" if i % 2 else "Shop", city.PALETTE[abs(i + 3) % 7]
		)
		b.node.scale = Vector3.ONE * .30
		b.node.rotation.y = -.17 if i % 2 else .14
		if i == 0:
			rooftop = b.node
	for i in [-3, -2, -1, 0, 1, 2]:
		var tree = city.prop("Tree", Vector3(i * 6.45 + 3.2, -.8, 10))
		tree.node.scale = Vector3.ONE * .38


func tick(dt, swing):
	backdrop.sights.tick(dt)
	rooftop.rotation.z = .34 * sin(PI * clampf((swing - .44) * 2, 0, 1))
