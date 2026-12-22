extends Control

# The cover never changes between frames. Keep its halftone, lettering and
# ink shadows on a separate canvas item so only resizes rebuild the drawing.
const FACE = preload("res://assets/anton-Anton-Regular.ttf")
const SMALL = preload("res://assets/barlowcondensed-BarlowCondensed-Bold.ttf")
const INK = Color("0c142d")
const PAPER = Color("fff7df")
const YOLK = Color("ffdc38")
const CHERRY = Color("f5374d")
const TEAL = Color("40eece")
var dots_texture: ImageTexture


func fit(x, ratio):
	position = Vector2(x * ratio, (720 - 720 * ratio) * .5)
	scale = Vector2.ONE * ratio


func burst(center, radius, tips, inset, color, twist = 0.0):
	var points = PackedVector2Array()
	for i in tips * 2:
		var direction = Vector2.from_angle(twist + PI * i / tips)
		points.append(center + direction * radius * (inset if i % 2 else 1.0))
	draw_colored_polygon(points, color)


func heading(text, center, size, hue, stretch):
	var span = FACE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var tilt = -.078
	draw_set_transform_matrix(Transform2D(
		Vector2(stretch, tilt * stretch), Vector2(-.09, 1), center
	))
	var p = Vector2(-span / 2, 0)
	for dy in [14, 0]:
		draw_string_outline(FACE, p + Vector2(0, dy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 29, INK)
	draw_string(FACE, p + Vector2(0, 10), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, CHERRY)
	draw_string(FACE, p + Vector2(0, 5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("ff9928"))
	draw_string(FACE, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, hue)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func caption(t, y, size, color):
	draw_string(SMALL, Vector2(-33, y), t, HORIZONTAL_ALIGNMENT_CENTER, 500, size, color)


# One repeating two-column strip replaces more than 1,300 individual dots.
func _ready():
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var tile = Image.create(32, 512, false, Image.FORMAT_RGBA8)
	for y in 512:
		var radius = 4.6 - y * .008
		var dy = (y % 16) - 8
		for x in 32:
			var dx = ((x + (int(y / 16) % 2) * 8) % 16) - 8
			if dx * dx + dy * dy < radius * radius:
				tile.set_pixel(x, y, Color("264274"))
	dots_texture = ImageTexture.create_from_image(tile)


func dots():
	var points = PackedVector2Array([
		Vector2(-600,0), Vector2(523,0), Vector2(478,512), Vector2(-600,512)
	])
	var uvs = PackedVector2Array()
	for point in points:
		uvs.append(point / Vector2(32,512))
	draw_colored_polygon(points, Color.WHITE, uvs, dots_texture)


func _draw():
	# Diagonal trim continues past the viewport on narrow tablets.
	for stripe in [[14, INK], [10, TEAL], [4, INK], [0, Color("192e56")]]:
		var x = stripe[0]
		draw_colored_polygon(PackedVector2Array([
			Vector2(-1000,-720), Vector2(588+x,-720), Vector2(399+x,1440), Vector2(-1000,1440)
		]), stripe[1])
	dots()
	var center = Vector2(220, 215)
	burst(center, Vector2(292, 173), 15, .61, INK, -.12)
	burst(center, Vector2(278, 166), 15, .61, CHERRY, -.12)
	burst(center, Vector2(225, 138), 15, .60, Color("ff7542"), -.12)
	for side in [-1, 1]:
		burst(Vector2(217 + side * 131, 34), Vector2.ONE * 10, 5, .46, YOLK, -PI / 2)
		burst(Vector2(217 + side * 196, 133 - side * 17), Vector2(13, 23), 4, .25, PAPER)
	caption("B R E A K G O D    S T U D I O S", 41, 19, PAPER)
	heading("BIG", Vector2(216, 214), 174, YOLK, 1.32)
	heading("TROUBLE", Vector2(215, 333), 135, PAPER, 1.055)
	draw_set_transform(Vector2(0, 0), -.02)
	draw_colored_polygon(PackedVector2Array([
		Vector2(35, 375), Vector2(381, 375), Vector2(369, 416), Vector2(23, 416)
	]), INK)
	caption("SMALL CITY.   BIG PROBLEM.", 405, 27, TEAL)
