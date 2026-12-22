extends PanelContainer

const Win95Theme = preload("res://win95_theme.gd")
const TitleBarScript = preload("res://win95_titlebar.gd")
const ResizeGripScript = preload("res://resize_grip.gd")

var stage
var embedded := false
var _theme: Theme
var _title_bar
var _status: Label
var _party_btn: Button
var _loading := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_theme = Win95Theme.build_theme()
	theme = _theme
	add_theme_stylebox_override("panel", Win95Theme.frame_box())
	if not embedded:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	sync()


func _label_with(text: String, min_width: float) -> Label:
	var l := Label.new()
	l.text = text
	if min_width > 0.0:
		l.custom_minimum_size.x = min_width
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _build() -> void:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 0)
	add_child(outer)

	_title_bar = TitleBarScript.new()
	if embedded:
		_title_bar.title = "Slime Party Conductor"
		_title_bar.drag_target = self
	else:
		_title_bar.title = "Slime Party Conductor (detached)"
	_title_bar.close_pressed.connect(_on_hide)
	outer.add_child(_title_bar)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 0)
	outer.add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 9)
	scroll.add_child(root)

	var heading := Label.new()
	heading.text = "Events"
	heading.add_theme_font_size_override("font_size", 22)
	root.add_child(heading)

	var jump_btn := Button.new()
	jump_btn.text = "Jump all"
	jump_btn.custom_minimum_size.y = 36
	jump_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jump_btn.pressed.connect(_on_jump_all)
	root.add_child(jump_btn)

	var announcement_btn := Button.new()
	announcement_btn.text = "Test announcement"
	announcement_btn.custom_minimum_size.y = 36
	announcement_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	announcement_btn.pressed.connect(_on_test_announcement)
	root.add_child(announcement_btn)

	_party_btn = Button.new()
	_party_btn.text = "Party mode"
	_party_btn.toggle_mode = true
	_party_btn.custom_minimum_size.y = 36
	_party_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_party_btn.toggled.connect(_on_party_toggled)
	root.add_child(_party_btn)

	var buff_heading := Label.new()
	buff_heading.text = "Buffs"
	buff_heading.add_theme_font_size_override("font_size", 22)
	root.add_child(buff_heading)

	var superpowered_btn := Button.new()
	superpowered_btn.text = "Give superpowered"
	superpowered_btn.custom_minimum_size.y = 36
	superpowered_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	superpowered_btn.tooltip_text = "Give a random character the superpowered buff."
	superpowered_btn.pressed.connect(_on_give_superpowered)
	root.add_child(superpowered_btn)

	var footer_margin := MarginContainer.new()
	footer_margin.add_theme_constant_override("margin_left", 10)
	footer_margin.add_theme_constant_override("margin_top", 0)
	footer_margin.add_theme_constant_override("margin_right", 10)
	footer_margin.add_theme_constant_override("margin_bottom", 4)
	outer.add_child(footer_margin)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 0)
	footer_margin.add_child(status_row)
	_status = _label_with("Ready", 0)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_status)
	var grip = ResizeGripScript.new()
	grip.min_window_size = Vector2i(360, 220)
	if embedded:
		grip.target_control = self
	status_row.add_child(grip)


func sync() -> void:
	if stage == null:
		return
	_loading = true
	if _party_btn != null:
		_party_btn.set_pressed_no_signal(bool(stage.party_mode_active))
	if _status != null:
		_status.text = str(stage.conductor_status)
	_loading = false


func _on_jump_all() -> void:
	if stage == null or _loading:
		return
	stage.trigger_jump_all()


func _on_test_announcement() -> void:
	if stage == null or _loading:
		return
	stage.trigger_test_announcement()


func _on_party_toggled(pressed: bool) -> void:
	if stage == null or _loading:
		return
	stage.set_party_mode(pressed)


func _on_give_superpowered() -> void:
	if stage == null or _loading:
		return
	stage.trigger_random_buff()


func _on_hide() -> void:
	if embedded:
		visible = false
		return
	var win = get_window()
	if win != null:
		win.hide()
