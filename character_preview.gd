extends Control
## Square preview of a character with all current customization options.

var stage
var character_index := -1


func _ready() -> void:
	custom_minimum_size = Vector2(160, 160)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func set_character(index: int) -> void:
	character_index = index
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("20242c"), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color("3b3f4a"), false, 1.0)
	if stage == null or character_index < 0 or character_index >= stage.characters.size():
		return
	var c: Dictionary = stage.characters[character_index]
	var dir: float = -1.0 if float(c.get("dir", 1.0)) < 0.0 else 1.0
	var inner := Rect2(Vector2(10.0, 10.0), size - Vector2(20.0, 20.0))
	if inner.size.x <= 1.0 or inner.size.y <= 1.0:
		return
	var body_tex: Texture2D = stage.texture_for(str(c.get("sprite", "")))
	var body_size: Vector2
	var body_center: Vector2
	var bounds: Rect2
	var accessory := {}
	var hat := {}
	if body_tex != null:
		var h := 112.0
		var w: float = h * float(body_tex.get_width()) / maxf(1.0, float(body_tex.get_height()))
		body_size = Vector2(w, h)
		body_center = Vector2(w * 0.5, h * 0.5)
		bounds = Rect2(Vector2.ZERO, body_size)
		var acc_kind := str(c.get("accessory", ""))
		var acc_tex: Texture2D = stage._accessory_texture(acc_kind) if acc_kind != "" else null
		if acc_tex != null:
			var ps: float = 6.0 * float(c.get("accessory_scale", 1.0))
			var afit: float = stage._cosmetic_draw_scale(acc_tex)
			var acc_size := Vector2(acc_tex.get_width() * ps * afit, acc_tex.get_height() * ps * afit)
			var acc_center := Vector2(
				w * 0.5 + dir * (float(c.get("accessory_x", 0.5)) - 0.5) * w,
				float(c.get("accessory_y", 0.42)) * h
			)
			accessory = {"tex": acc_tex, "center": acc_center, "size": acc_size, "centered": true}
			bounds = bounds.merge(Rect2(acc_center - acc_size * 0.5, acc_size))
		var hat_kind := str(c.get("hat", ""))
		var hat_tex: Texture2D = stage._hat_texture(hat_kind) if hat_kind != "" else null
		if hat_tex != null:
			var ps: float = 6.0 * float(c.get("hat_scale", 1.0))
			var hfit: float = stage._cosmetic_draw_scale(hat_tex)
			var hat_size := Vector2(hat_tex.get_width() * ps * hfit, hat_tex.get_height() * ps * hfit)
			var hat_anchor := Vector2(
				w * 0.5 + dir * (float(c.get("hat_x", 0.5)) - 0.5) * w,
				float(c.get("hat_y", 0.12)) * h
			)
			hat = {"tex": hat_tex, "center": hat_anchor, "size": hat_size, "centered": false}
			bounds = bounds.merge(Rect2(hat_anchor - Vector2(hat_size.x * 0.5, hat_size.y), hat_size))
	else:
		var w: float = stage.SLIME_W * 6.0
		var h: float = stage.SLIME_H * 6.0
		body_tex = stage._slime_texture(c["body"], false, false, false)
		body_size = Vector2(w, h)
		body_center = Vector2(w * 0.5, h * 0.5)
		bounds = Rect2(Vector2.ZERO, body_size)
		var acc_kind := str(c.get("accessory", ""))
		var acc_tex: Texture2D = stage._accessory_texture(acc_kind) if acc_kind != "" else null
		if acc_tex != null:
			var afit: float = stage._cosmetic_draw_scale(acc_tex)
			var acc_size := Vector2(acc_tex.get_width() * 6.0 * afit, acc_tex.get_height() * 6.0 * afit)
			var acc_center := Vector2(w * 0.5, 4.0 * 6.0 + acc_size.y * 0.5)
			accessory = {"tex": acc_tex, "center": acc_center, "size": acc_size, "centered": true}
			bounds = bounds.merge(Rect2(Vector2((w - acc_size.x) * 0.5, 4.0 * 6.0), acc_size))
		var hat_kind := str(c.get("hat", ""))
		var hat_tex: Texture2D = stage._hat_texture(hat_kind) if hat_kind != "" else null
		if hat_tex != null:
			var drop := 3.0
			if hat_kind == "crown":
				drop = 4.0
			elif hat_kind == "gibus":
				drop = 5.0
			var hfit: float = stage._cosmetic_draw_scale(hat_tex)
			var hat_size := Vector2(hat_tex.get_width() * 6.0 * hfit, hat_tex.get_height() * 6.0 * hfit)
			var hat_anchor := Vector2(w * 0.5, drop * 6.0)
			hat = {"tex": hat_tex, "center": hat_anchor, "size": hat_size, "centered": false}
			bounds = bounds.merge(Rect2(Vector2((w - hat_size.x) * 0.5, hat_anchor.y - hat_size.y), hat_size))

	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
		return
	var k: float = minf(inner.size.x / bounds.size.x, inner.size.y / bounds.size.y)
	var origin: Vector2 = inner.get_center() - (bounds.position + bounds.size * 0.5) * k

	# Body
	draw_set_transform(origin + body_center * k, 0.0, Vector2(dir, 1.0))
	draw_texture_rect(body_tex, Rect2(-body_size.x * k * 0.5, -body_size.y * k * 0.5, body_size.x * k, body_size.y * k), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Accessory (under the hat)
	if not accessory.is_empty():
		var a: Dictionary = accessory
		var atex: Texture2D = a["tex"]
		var ac: Vector2 = a["center"]
		var asz: Vector2 = a["size"]
		draw_set_transform(origin + ac * k, 0.0, Vector2(dir, 1.0))
		draw_texture_rect(atex, Rect2(-asz.x * k * 0.5, -asz.y * k * 0.5, asz.x * k, asz.y * k), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Hat
	if not hat.is_empty():
		var hdata: Dictionary = hat
		var htex: Texture2D = hdata["tex"]
		var hc: Vector2 = hdata["center"]
		var hsz: Vector2 = hdata["size"]
		draw_set_transform(origin + hc * k, 0.0, Vector2(dir, 1.0))
		draw_texture_rect(htex, Rect2(-hsz.x * k * 0.5, -hsz.y * k, hsz.x * k, hsz.y * k), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
