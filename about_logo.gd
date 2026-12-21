extends Control
## Pixel-art CRT monitor with a slime on a chroma-green screen.

var slime_texture: Texture2D


func _ready() -> void:
	custom_minimum_size = Vector2(190, 116)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var w := size.x
	var mw := 156.0
	var mh := 94.0
	var mx := (w - mw) * 0.5
	var my := 2.0

	# stand
	draw_rect(Rect2(w * 0.5 - 24.0, my + mh, 48.0, 7.0), Color("808080"), true)
	draw_rect(Rect2(w * 0.5 - 36.0, my + mh + 7.0, 72.0, 7.0), Color("c0c0c0"), true)
	draw_rect(Rect2(w * 0.5 - 36.0, my + mh + 13.0, 72.0, 2.0), Color("808080"), true)

	# case with bevel
	draw_rect(Rect2(mx, my, mw, mh), Color("c0c0c0"), true)
	draw_rect(Rect2(mx, my, mw, 3.0), Color.WHITE, true)
	draw_rect(Rect2(mx, my, 3.0, mh), Color.WHITE, true)
	draw_rect(Rect2(mx, my + mh - 3.0, mw, 3.0), Color("808080"), true)
	draw_rect(Rect2(mx + mw - 3.0, my, 3.0, mh), Color("808080"), true)
	draw_rect(Rect2(mx, my, mw, mh), Color("000000"), false, 1.0)

	# green screen
	var sr := Rect2(mx + 10.0, my + 9.0, mw - 20.0, mh - 25.0)
	draw_rect(sr, Color("00ff00"), true)
	draw_rect(sr, Color("003300"), false, 2.0)
	if slime_texture != null:
		var ih := sr.size.y - 6.0
		var iw := ih * float(slime_texture.get_width()) / float(slime_texture.get_height())
		draw_texture_rect(slime_texture, Rect2(sr.get_center().x - iw * 0.5, sr.end.y - ih - 2.0, iw, ih), false)

	# power LED
	draw_circle(Vector2(mx + mw - 14.0, my + mh - 10.0), 3.0, Color("ff3b3b"))
	draw_circle(Vector2(mx + mw - 15.0, my + mh - 11.0), 1.0, Color("ffc0c0"))
