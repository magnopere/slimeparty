extends Control
## Windows 95 style title bar drawn by the app itself (used with a borderless window).

signal close_pressed

const FACE := Color("c0c0c0")
const LIGHT := Color("e8e8e8")
const WHITE := Color("ffffff")
const SHADOW := Color("a4a4a4")
const OUTER_SHADE := Color("8e8e8e")
const DARK := Color("000000")
const NAVY := Color("000080")

var title := "Slime Party Controls (detached)"
var hint := ""
var drag_target: Control
var _close_down := false
var _dragging := false
var _drag_offset := Vector2.ZERO
var _font: Font


func _ready() -> void:
	custom_minimum_size.y = 28
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = get_theme_default_font()
	if _font == null:
		_font = ThemeDB.fallback_font


func _close_rect() -> Rect2:
	return Rect2(size.x - 31.0, 3.0, 24.0, 22.0)


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), NAVY, true)
	draw_string(_font, Vector2(8.0, h - 8.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, WHITE)
	if hint != "":
		var hint_size := _font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
		var hint_pos := Vector2(size.x - 31.0 - 10.0 - hint_size.x, h - 9.0)
		draw_string(_font, hint_pos, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("c8d8ff"))

	var r := _close_rect()
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	draw_rect(r, FACE, true)
	draw_rect(Rect2(x0, y0, r.size.x, 1), WHITE)
	draw_rect(Rect2(x0, y0, 1, r.size.y), WHITE)
	draw_rect(Rect2(x0, y1 - 1, r.size.x, 1), OUTER_SHADE)
	draw_rect(Rect2(x1 - 1, y0, 1, r.size.y), OUTER_SHADE)
	draw_rect(Rect2(x0 + 1, y0 + 1, r.size.x - 2, 1), LIGHT)
	draw_rect(Rect2(x0 + 1, y0 + 1, 1, r.size.y - 2), LIGHT)
	draw_rect(Rect2(x0 + 1, y1 - 2, r.size.x - 2, 1), SHADOW)
	draw_rect(Rect2(x1 - 2, y0 + 1, 1, r.size.y - 2), SHADOW)

	var off := 1.0 if _close_down else 0.0
	var cx0 := x0 + 6.0 + off
	var cy0 := y0 + 5.0 + off
	var cx1 := x1 - 6.0 + off
	var cy1 := y1 - 5.0 + off
	draw_line(Vector2(cx0, cy0), Vector2(cx1, cy1), DARK, 2.0)
	draw_line(Vector2(cx1, cy0), Vector2(cx0, cy1), DARK, 2.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _close_rect().has_point(event.position):
				_close_down = true
				_dragging = false
				queue_redraw()
			elif drag_target != null:
				_dragging = true
				_drag_offset = drag_target.position - get_viewport().get_mouse_position()
			else:
				get_window().start_drag()
			accept_event()
		else:
			_dragging = false
			if _close_down:
				_close_down = false
				queue_redraw()
				if _close_rect().has_point(event.position):
					close_pressed.emit()
			accept_event()
	elif event is InputEventMouseMotion and _dragging and drag_target != null:
		var vp := get_viewport_rect().size
		var p: Vector2 = get_viewport().get_mouse_position() + _drag_offset
		p.x = clampf(p.x, 0.0, maxf(0.0, vp.x - drag_target.size.x))
		p.y = clampf(p.y, 0.0, maxf(0.0, vp.y - drag_target.size.y))
		drag_target.position = p
		accept_event()
