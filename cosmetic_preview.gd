extends Control
## Square preview of a selected hat or accessory image.

var texture: Texture2D


func _ready() -> void:
	custom_minimum_size = Vector2(160, 160)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func set_texture(tex: Texture2D) -> void:
	texture = tex
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("20242c"), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color("3b3f4a"), false, 1.0)
	if texture == null:
		return
	var inner := Rect2(Vector2(10.0, 10.0), size - Vector2(20.0, 20.0))
	if inner.size.x <= 1.0 or inner.size.y <= 1.0:
		return
	var tex_size := texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return
	var k: float = minf(inner.size.x / tex_size.x, inner.size.y / tex_size.y)
	var draw_size := tex_size * k
	var pos := inner.get_center() - draw_size * 0.5
	draw_texture_rect(texture, Rect2(pos, draw_size), false)
