extends Node2D

# World rendering for the stage. main.gd's root viewport draws only the
# background and the window UI; this node lives inside StageViewport, which is
# both displayed in the window and published as the stream output.

var stage
const OUTLINE_OFFSETS: Array[Vector2] = [
	Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), Vector2(0.0, 1.0),
	Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0),
]


func _draw() -> void:
	if stage == null:
		return
	var size := get_viewport_rect().size
	if stage.party_mode_active:
		_draw_party_lights(size)
	var ground_y := size.y - 26.0
	for box in stage.boxes:
		_draw_box(box, ground_y)
	var sorted_indices: Array[int] = []
	for i in stage.characters.size():
		sorted_indices.append(i)
	sorted_indices.sort_custom(func(a, b): return stage._character_scale(stage.characters[a]) < stage._character_scale(stage.characters[b]))
	for i in sorted_indices:
		_draw_shadow(stage.characters[i], ground_y)
	for b in stage.balls:
		_draw_ball_shadow(b, ground_y)
	var tops_by_index: Array[float] = []
	tops_by_index.resize(stage.characters.size())
	for i in sorted_indices:
		tops_by_index[i] = _draw_character(stage.characters[i], ground_y)
	for b in stage.balls:
		_draw_ball(b, ground_y)
	if stage.show_tags:
		for i in sorted_indices:
			var c: Dictionary = stage.characters[i]
			_draw_name_tag(c, float(c["x"]), tops_by_index[i], stage.tag_scale)
	_draw_overlays(tops_by_index)
	if stage.party_mode_active:
		_draw_party_confetti()


func _draw_party_lights(size: Vector2) -> void:
	var count: int = stage.PARTY_LIGHT_COLORS.size()
	for i in count:
		var col: Color = stage.PARTY_LIGHT_COLORS[i]
		var sx: float = size.x * (float(i) + 0.5) / float(count)
		var sway: float = sin(stage.party_time * 0.9 + float(i) * 1.3) * 55.0
		var bx: float = sx + sway
		var bottom_y: float = size.y + 10.0
		var bottom_half: float = 95.0 + 20.0 * sin(float(i) * 1.9 + 0.8)
		var top_half := 7.0
		var beam := PackedVector2Array([
			Vector2(sx - top_half, 0.0),
			Vector2(sx + top_half, 0.0),
			Vector2(bx + bottom_half, bottom_y),
			Vector2(bx - bottom_half, bottom_y),
		])
		draw_colored_polygon(beam, Color(col.r, col.g, col.b, 0.85))
		var core := PackedVector2Array([
			Vector2(sx - top_half * 0.45, 0.0),
			Vector2(sx + top_half * 0.45, 0.0),
			Vector2(bx + bottom_half * 0.38, bottom_y),
			Vector2(bx - bottom_half * 0.38, bottom_y),
		])
		draw_colored_polygon(core, Color(1.0, 1.0, 1.0, 0.22))
		draw_rect(Rect2(sx - 11.0, 0.0, 22.0, 7.0), Color("24242a"), true)
		draw_circle(Vector2(sx, 6.0), 4.0, col, true, -1.0, true)


func _draw_party_confetti() -> void:
	for p in stage.party_confetti:
		var sz: float = float(p["size"])
		var flip: float = 0.35 + 0.65 * absf(sin(stage.party_time * 4.0 + float(p["phase"])))
		draw_set_transform(Vector2(float(p["x"]), float(p["y"])), float(p["rot"]), Vector2(1.0, flip))
		draw_rect(Rect2(-sz * 0.5, -sz * 0.5, sz, sz), p["color"], true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _overlay_alpha(ev: Dictionary) -> float:
	var age: float = float(ev["age"])
	var life: float = float(ev["life"])
	if life <= 0.0:
		return 0.0
	var fade_in: float = clampf(age / minf(0.12, life * 0.4), 0.0, 1.0)
	var fade_out: float = clampf((life - age) / minf(0.35, life * 0.5), 0.0, 1.0)
	return minf(fade_in, fade_out)


func _draw_announce_overlay(ev: Dictionary, rise: float, a: float) -> void:
	var text: String = str(ev["text"])
	if text == "":
		return
	var fs: int = int(ev["font_size"])
	var ts: Vector2 = stage.tag_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var anchor: Vector2 = ev["anchor"]
	var pos := Vector2(anchor.x - ts.x * 0.5, anchor.y - rise)
	var col: Color = ev["color"]
	draw_string_outline(stage.tag_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(4, int(fs * 0.13)), Color(0.0, 0.0, 0.0, a))
	draw_string(stage.tag_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col.r, col.g, col.b, a))


func _draw_speech_bubble(font: Font, ax: float, ay: float, text: String, ts: Vector2, fs: int, a: float, bubble_scale: float) -> void:
	var pad_x: float = 9.0 * bubble_scale
	var pad_y: float = 5.0 * bubble_scale
	var tail_half: float = 6.0 * bubble_scale
	var tail_len: float = 6.0 * bubble_scale
	var bw: float = ts.x + pad_x * 2.0
	var bh: float = ts.y + pad_y * 2.0
	var bx: float = ax - bw * 0.5
	var by: float = ay - bh - tail_len
	var white := Color(1.0, 1.0, 1.0, a)
	var black := Color(0.0, 0.0, 0.0, a)
	draw_rect(Rect2(bx, by, bw, bh), white, true)
	var ty: float = by + bh
	var tail := PackedVector2Array([Vector2(ax - tail_half, ty), Vector2(ax + tail_half, ty), Vector2(ax, ty + tail_len)])
	draw_colored_polygon(tail, white)
	var outline := PackedVector2Array([
		Vector2(bx, by),
		Vector2(bx + bw, by),
		Vector2(bx + bw, ty),
		Vector2(ax + tail_half, ty),
		Vector2(ax, ty + tail_len),
		Vector2(ax - tail_half, ty),
		Vector2(bx, ty),
		Vector2(bx, by),
	])
	draw_polyline(outline, black, 1.0, true)
	var text_pos := Vector2(bx + pad_x, by + pad_y + ts.y * 0.82)
	draw_string(font, text_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, black)


func _character_overlay_top(c: Dictionary, sprite_top: float) -> float:
	if not stage.show_tags:
		return sprite_top
	var nm: String = str(c["name"])
	if nm == "":
		return sprite_top
	var fs: int = int(round(26.0 * stage.tag_scale))
	var tag_size: Vector2 = stage.tag_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	return sprite_top - 16.0 * stage.tag_scale - tag_size.y - 2.0


func _draw_overlays(tops_by_index: Array[float]) -> void:
	if stage.overlay_events.is_empty():
		return
	var stack: Dictionary = {}
	for ev in stage.overlay_events:
		var a: float = _overlay_alpha(ev)
		if a <= 0.0:
			continue
		var t: float = clampf(float(ev["age"]) / float(ev["life"]), 0.0, 1.0)
		var rise: float = float(ev["rise"]) * (1.0 - pow(1.0 - t, 2.0))
		if str(ev["kind"]) == "announce":
			_draw_announce_overlay(ev, rise, a)
			continue
		var idx: int = int(ev["char_index"])
		if idx < 0 or idx >= stage.characters.size() or idx >= tops_by_index.size():
			continue
		var c: Dictionary = stage.characters[idx]
		var offset: Vector2 = ev["offset"]
		var ax: float = float(c["x"]) + offset.x
		var base_top: float = _character_overlay_top(c, tops_by_index[idx])
		var extra: float = float(stack.get(idx, 0.0))
		var ay: float = base_top + offset.y - rise - extra
		var event_h: float = 0.0
		if ev["texture"] != null:
			var tex: Texture2D = ev["texture"]
			var ih: float = float(ev["image_height"])
			var iw: float = ih * float(tex.get_width()) / float(tex.get_height())
			draw_texture_rect(tex, Rect2(ax - iw * 0.5, ay - ih, iw, ih), false, Color(1.0, 1.0, 1.0, a))
			event_h = ih
		else:
			var text: String = str(ev["text"])
			if text == "":
				continue
			var font: Font = stage.speech_font if stage.speech_font != null else stage.tag_font
			var bubble: bool = bool(ev["bubble"])
			var bubble_scale: float = float(ev.get("bubble_scale", 1.0)) if bubble else 1.0
			var fs: int = int(ev["font_size"])
			if bubble:
				fs = maxi(6, int(round(float(fs) * bubble_scale)))
			var ts: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
			if bubble:
				_draw_speech_bubble(font, ax, ay, text, ts, fs, a, bubble_scale)
				event_h = ts.y + 10.0 * bubble_scale + 6.0 * bubble_scale
			else:
				var col: Color = ev["color"]
				var pos := Vector2(ax - ts.x * 0.5, ay)
				draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0.0, 0.0, 0.0, a))
				draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col.r, col.g, col.b, a))
				event_h = ts.y
		stack[idx] = extra + event_h + 6.0


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------


func _draw_character_texture(tex: Texture2D, rect: Rect2, origin: Vector2, xform_scale: Vector2, style: Dictionary) -> void:
	if tex == null:
		return
	var alpha: float = float(style.get("alpha", 1.0))
	var gold_mix: float = float(style.get("gold_mix", 0.0))
	var outline_color: Color = style.get("outline", Color(0.0, 0.0, 0.0, 0.0))
	var outline_size: float = float(style.get("outline_size", 0.0))
	var draw_tex: Texture2D = tex
	if gold_mix > 0.001 and stage != null:
		draw_tex = stage._afterimage_texture(tex, gold_mix)
	if alpha <= 0.0:
		return
	draw_set_transform(origin, 0.0, xform_scale)
	if outline_size > 0.0 and outline_color.a > 0.0:
		var ocol := Color(outline_color.r, outline_color.g, outline_color.b, outline_color.a * alpha)
		var outline_tex: Texture2D = stage._silhouette_texture(tex) if stage != null else tex
		for off in OUTLINE_OFFSETS:
			draw_texture_rect(outline_tex, Rect2(rect.position + off * outline_size, rect.size), false, ocol)
	draw_texture_rect(draw_tex, rect, false, Color(1.0, 1.0, 1.0, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_hat(kind: String, center_x: float, slime_top: float, s: float, dir: float, sx: float, sy: float, style: Dictionary = {}) -> float:
	var tex: Texture2D = stage._hat_texture(kind)
	if tex == null:
		return slime_top
	var fit: float = stage._cosmetic_draw_scale(tex)
	var px: float = stage._slime_pixel_size(s)
	var drop := 3.0
	if kind == "crown":
		drop = 4.0
	elif kind == "gibus":
		drop = 5.0
	var anchor_y: float = slime_top + drop * px * sy
	var w: float = tex.get_width() * px * sx * fit
	var h: float = tex.get_height() * px * sy * fit
	_draw_character_texture(tex, Rect2(-w * 0.5, -h, w, h), Vector2(center_x, anchor_y), Vector2(dir, 1.0), style)
	return anchor_y - h


func _draw_accessory(kind: String, center_x: float, foot_y: float, s: float, dir: float, sx: float, sy: float, style: Dictionary = {}) -> void:
	var tex: Texture2D = stage._accessory_texture(kind)
	if tex == null:
		return
	var fit: float = stage._cosmetic_draw_scale(tex)
	var px: float = stage._slime_pixel_size(s)
	var w: float = tex.get_width() * px * sx * fit
	var h: float = tex.get_height() * px * sy * fit
	var slime_h: float = stage.SLIME_H * px
	var top_offset: float = -slime_h * sy + 4.0 * px * sy
	_draw_character_texture(tex, Rect2(-w * 0.5, top_offset, w, h), Vector2(center_x, foot_y), Vector2(dir, 1.0), style)


func _draw_hat_at(kind: String, anchor_x: float, anchor_y: float, s: float, dir: float, sx: float, sy: float, size_scale: float = 1.0, style: Dictionary = {}) -> float:
	var tex: Texture2D = stage._hat_texture(kind)
	if tex == null:
		return anchor_y
	var fit: float = stage._cosmetic_draw_scale(tex)
	var px: float = stage._slime_pixel_size(s)
	var w: float = tex.get_width() * px * sx * size_scale * fit
	var h: float = tex.get_height() * px * sy * size_scale * fit
	_draw_character_texture(tex, Rect2(-w * 0.5, -h, w, h), Vector2(anchor_x, anchor_y), Vector2(dir, 1.0), style)
	return anchor_y - h


func _draw_accessory_at(kind: String, anchor_x: float, anchor_y: float, s: float, dir: float, sx: float, sy: float, size_scale: float = 1.0, style: Dictionary = {}) -> void:
	var tex: Texture2D = stage._accessory_texture(kind)
	if tex == null:
		return
	var fit: float = stage._cosmetic_draw_scale(tex)
	var px: float = stage._slime_pixel_size(s)
	var w: float = tex.get_width() * px * sx * size_scale * fit
	var h: float = tex.get_height() * px * sy * size_scale * fit
	_draw_character_texture(tex, Rect2(-w * 0.5, -h * 0.5, w, h), Vector2(anchor_x, anchor_y), Vector2(dir, 1.0), style)


func _draw_shadow(c: Dictionary, ground_y: float) -> void:
	var w: float = stage._character_width(c)
	var surface: float = stage._surface_height_at(float(c["x"]), w * 0.25, float(c["y"]))
	var k := clampf(1.0 - maxf(0.0, float(c["y"]) - surface) / get_viewport_rect().size.y, 0.45, 1.0)
	draw_set_transform(Vector2(float(c["x"]), ground_y - surface + 3.0), 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, w * 0.32 * k, Color(0.10, 0.11, 0.12), true, -1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ball_shadow(b: Dictionary, ground_y: float) -> void:
	var r: float = float(b["r"])
	var surface: float = stage._surface_height_at(float(b["x"]), r * 0.5, float(b["y"]) - r)
	var k: float = clampf(1.0 - maxf(0.0, float(b["y"]) - r - surface) / maxf(1.0, ground_y), 0.45, 1.0)
	draw_set_transform(Vector2(float(b["x"]), ground_y - surface + 3.0), 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, r * 0.9 * k, Color(0.10, 0.11, 0.12), true, -1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_box(box: Dictionary, ground_y: float) -> void:
	var w: float = float(box["w"])
	var h: float = float(box["h"])
	var left: float = float(box["x"]) - w * 0.5
	var top: float = ground_y - (float(box["y"]) + h)
	var rect := Rect2(left, top, w, h)
	draw_rect(rect, Color("9a9a9a"), true)
	draw_rect(rect, Color("5a5a5a"), false, 2.0)
	draw_line(Vector2(left + 2.0, top + 2.0), Vector2(left + w - 2.0, top + 2.0), Color("c8c8c8"), 1.5)


func _draw_ball(b: Dictionary, ground_y: float) -> void:
	var r: float = float(b["r"])
	var pos := Vector2(float(b["x"]), ground_y - float(b["y"]))
	var col: Color = b["color"]
	draw_circle(pos, r, col, true, -1.0, true)
	draw_arc(pos, r - 1.0, 0.0, TAU, 32, col.darkened(0.45), 2.0, true)
	draw_circle(pos + Vector2(-r * 0.32, -r * 0.32), r * 0.26, Color(1, 1, 1, 0.9), true, -1.0, true)


func _draw_character(c: Dictionary, ground_y: float) -> float:
	if stage._character_has_afterimages(c):
		var trail: Array = c.get("afterimages", [])
		for ghost in trail:
			var age: float = float(ghost.get("age", 0.0))
			var t: float = clampf(age / stage.AFTERIMAGE_LIFETIME, 0.0, 1.0)
			var alpha: float = stage.AFTERIMAGE_START_ALPHA * (1.0 - pow(t, stage.AFTERIMAGE_FADE_POWER))
			if alpha <= 0.0:
				continue
			_draw_character_body(c, ground_y, {
				"x_offset": float(ghost["x"]) - float(c["x"]),
				"y_offset": float(ghost["y"]) - float(c["y"]),
				"dir": float(ghost.get("dir", c["dir"])),
				"alpha": alpha,
				"gold_mix": minf(1.0, t * stage.AFTERIMAGE_GOLD_MIX_RATE),
			})
	var outline: Color = stage._character_outline_color(c)
	return _draw_character_body(c, ground_y, {
		"outline": outline,
		"outline_size": maxf(2.0, 2.0 * stage._character_scale(c)) if outline.a > 0.0 else 0.0,
	})


func _draw_character_body(c: Dictionary, ground_y: float, style: Dictionary) -> float:
	var s: float = stage._character_scale(c)
	var dir: float = float(style.get("dir", c["dir"]))
	var x: float = float(c["x"]) + float(style.get("x_offset", 0.0))
	var height: float = float(c["y"]) + float(style.get("y_offset", 0.0))
	var sx := 1.0
	var sy := 1.0
	var squash_t: float = clampf(float(c["squash"]) / stage.SQUASH_TIME, 0.0, 1.0)
	if squash_t > 0.0:
		sy = 1.0 - 0.24 * squash_t
		sx = 1.0 + 0.22 * squash_t
	elif height > 0.0:
		sy = 1.0 + clampf(float(c["vy"]) * 0.00016, -0.06, 0.12)
		sx = 1.0 - (sy - 1.0) * 0.4
	else:
		sy = 1.0 + 0.02 * sin(float(c["phase"]))
	var tex: Texture2D = stage.texture_for(str(c["sprite"]))
	var top_y := ground_y
	if tex != null:
		var ouch: bool = stage.exit_hover or float(c["ouch_left"]) > 0.0
		var happy: bool = float(c["happy_left"]) > 0.0 and not ouch
		var blink: bool = float(c["blink_left"]) > 0.0 and not ouch and not happy
		if ouch and bool(c.get("sprite_ouch_on", false)):
			var ouch_tex: Texture2D = stage.texture_for(str(c.get("sprite_ouch", "")))
			if ouch_tex != null:
				tex = ouch_tex
		elif happy and bool(c.get("sprite_happy_on", false)):
			var happy_tex: Texture2D = stage.texture_for(str(c.get("sprite_happy", "")))
			if happy_tex != null:
				tex = happy_tex
		elif blink and bool(c.get("sprite_blink_on", false)):
			var blink_tex: Texture2D = stage.texture_for(str(c.get("sprite_blink", "")))
			if blink_tex != null:
				tex = blink_tex
		var h: float = 112.0 * s
		var w: float = h * float(tex.get_width()) / float(tex.get_height())
		_draw_character_texture(tex, Rect2(-w * 0.5 * sx, -h * sy, w * sx, h * sy), Vector2(x, ground_y - height), Vector2(dir, 1.0), style)
		top_y = ground_y - height - h * sy
		var accessory_kind: String = "sunglasses" if stage.party_mode_active else str(c.get("accessory", ""))
		if accessory_kind != "":
			var ax: float = x + dir * (float(c.get("accessory_x", 0.5)) - 0.5) * w * sx
			var ay: float = top_y + float(c.get("accessory_y", 0.42)) * h * sy
			_draw_accessory_at(accessory_kind, ax, ay, s, dir, sx, sy, float(c.get("accessory_scale", 1.0)), style)
		var hat_kind: String = str(c.get("hat", ""))
		if hat_kind != "":
			var hx: float = x + dir * (float(c.get("hat_x", 0.5)) - 0.5) * w * sx
			var hy: float = top_y + float(c.get("hat_y", 0.12)) * h * sy
			top_y = minf(top_y, _draw_hat_at(hat_kind, hx, hy, s, dir, sx, sy, float(c.get("hat_scale", 1.0)), style))
	else:
		var px: float = stage._slime_pixel_size(s)
		var w: float = stage.SLIME_W * px
		var h: float = stage.SLIME_H * px
		var ouch: bool = stage.exit_hover or float(c["ouch_left"]) > 0.0
		var happy: bool = float(c["happy_left"]) > 0.0 and not ouch
		var blink: bool = float(c["blink_left"]) > 0.0 and not ouch and not happy
		var slime_tex: Texture2D = stage._slime_texture(c["body"], blink, ouch, happy)
		_draw_character_texture(slime_tex, Rect2(-w * 0.5 * sx, -h * sy, w * sx, h * sy), Vector2(x, ground_y - height), Vector2(dir, 1.0), style)
		top_y = ground_y - height - h * sy
		var accessory_kind: String = "sunglasses" if stage.party_mode_active else str(c.get("accessory", ""))
		if accessory_kind != "":
			_draw_accessory(accessory_kind, x, ground_y - height, s, dir, sx, sy, style)
		var hat_kind: String = str(c.get("hat", ""))
		if hat_kind != "":
			top_y = minf(top_y, _draw_hat(hat_kind, x, top_y, s, dir, sx, sy, style))
	return top_y


func _draw_name_tag(c: Dictionary, cx: float, top_y: float, s: float) -> void:
	var text: String = str(c["name"])
	if text == "":
		return
	var fs := int(round(26.0 * s))
	var text_size: Vector2 = stage.tag_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var pos := Vector2(cx - text_size.x * 0.5, top_y - 16.0 * s)
	draw_string_outline(stage.tag_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0))
	draw_string(stage.tag_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1))
	var icons: Array[Dictionary] = []
	for id in stage.character_buff_ids(c):
		var buff_id := str(id)
		var tex: Texture2D = stage._buff_icon_texture(buff_id)
		if tex != null:
			icons.append({"tex": tex, "id": buff_id})
	if icons.is_empty():
		return
	var icon_px: float = maxf(1.0, round(float(fs) / 13.0))
	var icon_h: float = 10.0 * icon_px
	var gap: float = maxf(2.0, round(float(fs) * 0.12))
	var ascent: float = stage.tag_font.get_ascent(fs)
	var descent: float = stage.tag_font.get_descent(fs)
	var center_y: float = pos.y + (descent - ascent) * 0.5
	var x: float = pos.x + text_size.x + gap
	for icon in icons:
		var tex: Texture2D = icon["tex"]
		var alpha: float = stage._buff_icon_alpha(c, str(icon["id"]))
		var icon_w: float = icon_h * float(tex.get_width()) / float(tex.get_height())
		draw_texture_rect(tex, Rect2(x, center_y - icon_h * 0.5, icon_w, icon_h), false, Color(1.0, 1.0, 1.0, alpha))
		x += icon_w + gap
