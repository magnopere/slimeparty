extends Control
## Bottom-right resize grip for a borderless floating window.

var min_window_size := Vector2i(640, 440)
var target_control: Control = null
var _dragging := false
var _start_mouse := Vector2.ZERO
var _start_size := Vector2i.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(16, 16)
	size = Vector2(16, 16)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
	resized.connect(queue_redraw)


func _draw() -> void:
	var w := size.x
	var h := size.y
	for i in 3:
		var off := float(i) * 4.0
		draw_line(Vector2(w - 1.0 - off, h - 1.0), Vector2(w - 1.0, h - 1.0 - off), Color("808080"), 1.0)
		draw_line(Vector2(w - 2.0 - off, h - 1.0), Vector2(w - 1.0, h - 2.0 - off), Color("ffffff"), 1.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_start_mouse = get_viewport().get_mouse_position()
			_start_size = Vector2i(target_control.size) if target_control != null else get_window().size
			accept_event()
		elif _dragging:
			_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var delta := get_viewport().get_mouse_position() - _start_mouse
		var target := Vector2i(_start_size.x + int(round(delta.x)), _start_size.y + int(round(delta.y)))
		target.x = maxi(min_window_size.x, target.x)
		target.y = maxi(min_window_size.y, target.y)
		if target_control != null:
			# In-stage panels resize within the stage viewport.
			var available := get_viewport_rect().size - target_control.position
			target.x = mini(target.x, maxi(min_window_size.x, int(available.x)))
			target.y = mini(target.y, maxi(min_window_size.y, int(available.y)))
			target_control.size = target
		else:
			var win := get_window()
			# Keep fixed size hints while floating; updating all three lets the
			# borderless window resize without the compositor tiling it.
			win.min_size = target
			win.max_size = target
			win.size = target
		accept_event()
