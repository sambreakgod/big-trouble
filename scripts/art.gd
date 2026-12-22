extends RefCounted

# Bake many coloured primitives into a single reusable surface.
var cache = {}
var surface: SurfaceTool
var material = ShaderMaterial.new()
var character = ShaderMaterial.new()
var drawing_giant = false
var far_clip = 190.0
var cube = BoxMesh.new()
var ball = SphereMesh.new()


func _init():
	material.shader = preload("res://scripts/paint.gdshader")
	character.shader = material.shader
	character.set_shader_parameter("character", true)
	var ink = ShaderMaterial.new()
	ink.shader = preload("res://scripts/ink.gdshader")
	character.next_pass = ink
	ball.radial_segments = 12
	ball.rings = 7
	for mesh in [cube, ball]:
		cache[mesh] = mesh.surface_get_arrays(0)


func begin():
	surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(character if drawing_giant else material)


func part(p, size, colour, round_shape = false, tilt = 0.0):
	var a = cache[ball if round_shape else cube]
	var rot = Basis(Vector3.BACK, tilt)
	var col = Color(colour).srgb_to_linear()
	for i in a[Mesh.ARRAY_INDEX]:
		surface.set_color(col)
		surface.set_normal(rot * (a[Mesh.ARRAY_NORMAL][i] / size).normalized())
		surface.add_vertex(p + rot * (a[Mesh.ARRAY_VERTEX][i] * size))


func finish(key):
	surface.index()
	cache[key] = surface.commit()
	return cache[key]


func place(parent, mesh, pos = Vector3.ZERO):
	var n = MeshInstance3D.new()
	n.mesh = mesh
	parent.add_child(n)
	n.position = pos
	return n


func block(parent, p, size, colour, rounded = false):
	var key = str(colour, rounded, drawing_giant)
	if not cache.has(key):
		begin()
		part(Vector3.ZERO, Vector3.ONE, colour, rounded)
		finish(key)
	var n = place(parent, cache[key], p)
	n.scale = size
	return n


func sign_text(parent, words, p, height, colour = "ffffff"):
	var label = Label3D.new()
	label.text = words
	label.font = preload("res://assets/barlowcondensed-BarlowCondensed-Bold.ttf")
	label.font_size = 64
	label.pixel_size = height / 64.0
	label.outline_size = 0
	label.modulate = Color(colour)
	parent.add_child(label)
	label.position = p
	return label


# Paint is two triangles. Closed boxes for the stripes alone cost over 26k triangles.
func paint(p, size, colour):
	var col = Color(colour).srgb_to_linear()
	var x = Vector3.RIGHT * size.x * .5
	var z = Vector3.BACK * size.z * .5
	for point in [p - x - z, p + x - z, p + x + z, p - x - z, p + x + z, p - x + z]:
		surface.set_color(col)
		surface.set_normal(Vector3.UP)
		surface.add_vertex(point)


# Right and up are full edge vectors. Keep trim, panes and paint on the
# building's opaque surface, even when the lights come on at dusk.
func quad(p, right, up, colour):
	_face(p, right, up, Color(colour).srgb_to_linear())


func lit_quad(p, right, up, colour):
	var col = Color(colour).srgb_to_linear()
	col.a = 0.0
	_face(p, right, up, col)


func _face(p, right, up, col):
	var normal = right.cross(up).normalized()
	var x = right * .5
	var y = up * .5
	for point in [p - x - y, p - x + y, p + x + y, p - x - y, p + x + y, p + x - y]:
		surface.set_color(col)
		surface.set_normal(normal)
		surface.add_vertex(point)


# Keep the shadow surface in the same cache as the other meshes. Its
# material belongs to the mesh and survives instance teardown on Godot 4.3.
func contact_shadow():
	var shade = ShaderMaterial.new()
	shade.shader = preload("res://scripts/shadow.gdshader")
	begin()
	surface.set_material(shade)
	for uv in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]:
		surface.set_uv(uv)
		surface.set_normal(Vector3.UP)
		surface.add_vertex(Vector3((uv.x - .5) * 1.32, 0, (uv.y - .5) * 1.46))
	return finish("contact_shadow")
