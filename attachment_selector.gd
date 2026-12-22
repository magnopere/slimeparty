extends Control
## Drag the H (hat) and A (accessory) markers on a custom sprite to set attachment points.

signal attachment_changed(which: String, x: float, y: float)
signal attachment_finished

var sprite_texture: Texture2D
var hat_texture: Texture2D
var accessory_texture: Texture2D
var hat_x := 0.5
var hat_y := 0.12
var accessory_x := 0.5
var accessory_y := 0.42
var hat_scale := 1.0
var accessory_scale := 1.0
var hat_fit_scale := 1.0
var accessory_fit_scale := 1.0
var interactive := false
var selected := "hat"

var _dragging := false
var _drag_rect := Rect2()


func _ready() -> void:
	custom_minimum_size = Vector2(0, 196)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = "Drag H (hat) and A (accessory) to position them on the sprite."
	resized.connect(queue_redraw)


func set_data(sprite_tex: Texture2D, hat_tex: Texture2D, acc_tex: Texture2D, hx: float, hy: float, ax: float, ay: float, h_scale: float, a_scale: float, can_interact: bool, h_fit: float = 1.0, a_fit: float = 1.0) -> void:
	sprite_texture = sprite_tex
	hat_texture = hat_tex
	accessory_texture = acc_tex
	hat_x = clampf(hx, 0.0, 1.0)
	hat_y = clampf(hy, 0.0, 1.0)
	accessory_x = clampf(ax, 0.0, 1.0)
	accessory_y = clampf(ay, 0.0, 1.0)
	hat_scale = h_scale
	accessory_scale = a_scale
	hat_fit_scale = h_fit
	accessory_fit_scale = a_fit
	interactive = can_interact
	queue_redraw()


func _content_bounds() -> Rect2:
	# Bounds in normalized sprite coordinates (x right, y down), including overlays.
	var left := 0.0
	var right := 1.0
	var top := 0.0
	var bottom := 1.0
	if sprite_texture == null:
		return Rect2(left, top, right - left, bottom - top)
	var tex_size := sprite_texture.get_size()
	var sprite_aspect: float = tex_size.x / maxf(1.0, tex_size.y)
	if accessory_texture != null:
		var ah: float = accessory_texture.get_height() * 6.0 / 112.0 * accessory_scale * accessory_fit_scale
		var aw: float = accessory_texture.get_width() * 6.0 / 112.0 * accessory_scale * accessory_fit_scale / sprite_aspect
		left = minf(left, accessory_x - aw * 0.5)
		right = maxf(right, accessory_x + aw * 0.5)
		top = minf(top, accessory_y - ah * 0.5)
		bottom = maxf(bottom, accessory_y + ah * 0.5)
	if hat_texture != null:
		var hh: float = hat_texture.get_height() * 6.0 / 112.0 * hat_scale * hat_fit_scale
		var hw: float = hat_texture.get_width() * 6.0 / 112.0 * hat_scale * hat_fit_scale / sprite_aspect
		left = minf(left, hat_x - hw * 0.5)
		right = maxf(right, hat_x + hw * 0.5)
		top = minf(top, hat_y - hh)
		bottom = maxf(bottom, hat_y)
	return Rect2(left, top, right - left, bottom - top)


func _fit_rect() -> Rect2:
	if sprite_texture == null:
		return Rect2()
	var area := Rect2(Vector2(8.0, 48.0), size - Vector2(16.0, 96.0))
	if area.size.x <= 1.0 or area.size.y <= 1.0:
		return Rect2()
	var tex_size := sprite_texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return Rect2()
	var bounds := _content_bounds()
	var aspect: float = tex_size.x / tex_size.y
	var draw_h: float = minf(area.size.x / (aspect * bounds.size.x), area.size.y / bounds.size.y)
	var draw_w: float = draw_h * aspect
	var origin := Vector2(
		area.get_center().x - (bounds.position.x + bounds.size.x * 0.5) * draw_w,
		area.get_center().y - (bounds.position.y + bounds.size.y * 0.5) * draw_h
	)
	return Rect2(origin, Vector2(draw_w, draw_h))


func _hat_point(r: Rect2) -> Vector2:
	return r.position + Vector2(hat_x * r.size.x, hat_y * r.size.y)


func _accessory_point(r: Rect2) -> Vector2:
	return r.position + Vector2(accessory_x * r.size.x, accessory_y * r.size.y)


func _draw_marker(pos: Vector2, col: Color, label: String, active: bool) -> void:
	if active:
		draw_arc(pos, 11.0, 0.0, TAU, 24, Color.WHITE, 2.0, true)
	draw_circle(pos, 7.0, col, true, -1.0, true)
	draw_arc(pos, 7.0, 0.0, TAU, 20, Color.WHITE, 1.5, true)
	var font: Font = get_theme_default_font()
	if font == null:
		font = ThemeDB.fallback_font
	var ts := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
	draw_string(font, pos + Vector2(-ts.x * 0.5, ts.y * 0.28), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


func _active_rect() -> Rect2:
	if _dragging and _drag_rect.size.x > 0.0:
		return _drag_rect
	return _fit_rect()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("20242c"), true)
	var r := _active_rect()
	if r.size.x <= 0.0:
		return
	draw_texture_rect(sprite_texture, r, false)
	var px: float = r.size.y / 112.0 * 6.0
	if not interactive:
		return
	if accessory_texture != null:
		var aw := accessory_texture.get_width() * px * accessory_scale * accessory_fit_scale
		var ah := accessory_texture.get_height() * px * accessory_scale * accessory_fit_scale
		var ap := _accessory_point(r)
		draw_texture_rect(accessory_texture, Rect2(ap.x - aw * 0.5, ap.y - ah * 0.5, aw, ah), false)
	if hat_texture != null:
		var hw := hat_texture.get_width() * px * hat_scale * hat_fit_scale
		var hh := hat_texture.get_height() * px * hat_scale * hat_fit_scale
		var hp := _hat_point(r)
		draw_texture_rect(hat_texture, Rect2(hp.x - hw * 0.5, hp.y - hh, hw, hh), false)
	_draw_marker(_hat_point(r), Color("ff4fd8"), "H", selected == "hat")
	_draw_marker(_accessory_point(r), Color("42e8ff"), "A", selected == "accessory")


func _gui_input(event: InputEvent) -> void:
	if not interactive or sprite_texture == null:
		return
	var r := _active_rect()
	if r.size.x <= 0.0:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_rect = r
			var d_hat: float = event.position.distance_to(_hat_point(r))
			var d_acc: float = event.position.distance_to(_accessory_point(r))
			if d_hat <= 18.0 and d_hat <= d_acc:
				selected = "hat"
				_dragging = true
			elif d_acc <= 18.0:
				selected = "accessory"
				_dragging = true
			elif r.has_point(event.position):
				_dragging = true
				_set_from_point(event.position, r)
			queue_redraw()
			accept_event()
		else:
			if _dragging:
				_dragging = false
				_drag_rect = Rect2()
				attachment_finished.emit()
				queue_redraw()
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_set_from_point(event.position, _drag_rect)
		accept_event()


func _set_from_point(pos: Vector2, r: Rect2) -> void:
	var nx: float = clampf((pos.x - r.position.x) / r.size.x, 0.0, 1.0)
	var ny: float = clampf((pos.y - r.position.y) / r.size.y, 0.0, 1.0)
	if selected == "hat":
		hat_x = nx
		hat_y = ny
	else:
		accessory_x = nx
		accessory_y = ny
	queue_redraw()
	attachment_changed.emit(selected, nx, ny)
