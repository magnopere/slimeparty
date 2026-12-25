extends PanelContainer

const Win95Theme = preload("res://win95_theme.gd")
const TitleBarScript = preload("res://win95_titlebar.gd")
const ResizeGripScript = preload("res://resize_grip.gd")
const AttachmentSelectorScript = preload("res://attachment_selector.gd")
const CharacterPreviewScript = preload("res://character_preview.gd")
const CosmeticPreviewScript = preload("res://cosmetic_preview.gd")

var stage
var embedded := false
var _theme: Theme
var _title_bar
var _list: ItemList
var _name_edit: LineEdit
var _speed_slider: HSlider
var _speed_label: Label
var _jump_slider: HSlider
var _jump_label: Label
var _scale_slider: HSlider
var _scale_label: Label
var _hat_option: OptionButton
var _accessory_option: OptionButton
var _tag_scale_slider: HSlider
var _tag_scale_label: Label
var _ouch_slider: HSlider
var _ouch_label: Label
var _global_tab: VBoxContainer
var _background_tab: VBoxContainer
var _characters_tab: VBoxContainer
var _cosmetics_tab: VBoxContainer
var _lines_tab: VBoxContainer
var _interface_tab: VBoxContainer
var _stream_tab: VBoxContainer
var _import_export_tab: VBoxContainer
var _export_name_edit: LineEdit
var _export_file_list: ItemList
var _tab_global: Button
var _tab_background: Button
var _tab_characters: Button
var _tab_cosmetics: Button
var _tab_lines: Button
var _tab_interface: Button
var _tab_stream: Button
var _tab_import_export: Button
var _tag_font_option: OptionButton
var _lines_list: ItemList
var _line_edit: LineEdit
var _selected_line := -1
var _speaking_lines_panel: VBoxContainer
var _speaking_settings_panel: VBoxContainer
var _subtab_lines: Button
var _subtab_settings: Button
var _speech_scale_slider: HSlider
var _speech_scale_label: Label
var _speech_duration_slider: HSlider
var _speech_duration_label: Label
var _speech_font_option: OptionButton
var _sprite_edit: LineEdit
var _sprite_blink_edit: LineEdit
var _sprite_ouch_edit: LineEdit
var _sprite_blink_check: CheckBox
var _sprite_ouch_check: CheckBox
var _sprite_blink_browse: Button
var _sprite_blink_clear: Button
var _sprite_ouch_browse: Button
var _sprite_ouch_clear: Button
var _sprite_happy_edit: LineEdit
var _sprite_happy_check: CheckBox
var _sprite_happy_browse: Button
var _sprite_happy_clear: Button
var _browse_target := "sprite"
var _attachment_selector
var _attachment_section: VBoxContainer
var _hat_scale_slider: HSlider
var _hat_scale_label: Label
var _accessory_scale_slider: HSlider
var _accessory_scale_label: Label
var _editor: VBoxContainer
var _character_side: VBoxContainer
var _char_edit_panel: VBoxContainer
var _char_import_export_panel: VBoxContainer
var _char_subtab_edit: Button
var _char_subtab_import_export: Button
var _character_export_name_edit: LineEdit
var _character_export_file_list: ItemList
var _character_preview
var _hat_list: ItemList
var _accessory_list: ItemList
var _remove_hat_btn: Button
var _remove_accessory_btn: Button
var _cosmetic_preview
var _cosmetic_name_edit: LineEdit
var _cosmetic_path_row: HBoxContainer
var _cosmetic_path_edit: LineEdit
var _cosmetic_type_label: Label
var _cosmetic_settings_heading: Label
var _cosmetic_settings_section: VBoxContainer
var _cosmetic_file_dialog: FileDialog
var _cosmetic_file_mode := "add"
var _cosmetic_file_category := "hat"
var _cosmetic_file_id := ""
var _selected_hat_cosmetic := "santa"
var _selected_accessory_cosmetic := "sunglasses"
var _active_cosmetic := "hat"
var _cosmetic_loading := false
var _color_buttons: Dictionary = {}
var _bg_option: OptionButton
var _bg_picker: ColorPickerButton
var _bg_mode_option: OptionButton
var _bg_environment_option: OptionButton
var _bg_solid_section: VBoxContainer
var _bg_animated_section: VBoxContainer
var _bg_image_section: VBoxContainer
var _bg_image_edit: LineEdit
var _bg_image_fit_option: OptionButton
var _background_file_dialog: FileDialog
var _stage_mode_option: OptionButton
var _window_size_row: HBoxContainer
var _window_width_edit: LineEdit
var _window_height_edit: LineEdit
var _stream_check: CheckBox
var _stream_name_edit: LineEdit
var _stream_fps_option: OptionButton
var _stream_status: Label
var _tags_check: CheckBox
var _file_dialog: FileDialog
var _status: Label
var _selected := -1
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
	resized.connect(_queue_character_list_height_update)
	call_deferred("_queue_character_list_height_update")


func _set_line_text(edit: LineEdit, text: String) -> void:
	# Assigning identical text would still reset the caret, which breaks
	# typing while a live panel refresh is running.
	if edit != null and edit.text != text:
		edit.text = text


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
		_title_bar.title = "Slime Party Controls"
		_title_bar.drag_target = self
	else:
		_title_bar.title = "Slime Party Controls (detached)"
		_title_bar.hint = "Hide (F1)"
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

	# ---- tabs ----
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	root.add_child(tabs)
	var tab_group := ButtonGroup.new()
	_tab_global = Button.new()
	_tab_global.text = "Global"
	_tab_global.toggle_mode = true
	_tab_global.button_group = tab_group
	_tab_global.button_pressed = true
	_tab_global.focus_mode = Control.FOCUS_NONE
	_tab_global.custom_minimum_size.x = 100
	_tab_global.toggled.connect(_on_tab_toggled.bind("global"))
	tabs.add_child(_tab_global)
	_tab_background = Button.new()
	_tab_background.text = "Background"
	_tab_background.toggle_mode = true
	_tab_background.button_group = tab_group
	_tab_background.focus_mode = Control.FOCUS_NONE
	_tab_background.custom_minimum_size.x = 100
	_tab_background.toggled.connect(_on_tab_toggled.bind("background"))
	tabs.add_child(_tab_background)
	_tab_characters = Button.new()
	_tab_characters.text = "Characters"
	_tab_characters.toggle_mode = true
	_tab_characters.button_group = tab_group
	_tab_characters.focus_mode = Control.FOCUS_NONE
	_tab_characters.custom_minimum_size.x = 100
	_tab_characters.toggled.connect(_on_tab_toggled.bind("characters"))
	tabs.add_child(_tab_characters)
	_tab_cosmetics = Button.new()
	_tab_cosmetics.text = "Cosmetics"
	_tab_cosmetics.toggle_mode = true
	_tab_cosmetics.button_group = tab_group
	_tab_cosmetics.focus_mode = Control.FOCUS_NONE
	_tab_cosmetics.custom_minimum_size.x = 100
	_tab_cosmetics.toggled.connect(_on_tab_toggled.bind("cosmetics"))
	tabs.add_child(_tab_cosmetics)
	_tab_lines = Button.new()
	_tab_lines.text = "Speaking"
	_tab_lines.toggle_mode = true
	_tab_lines.button_group = tab_group
	_tab_lines.focus_mode = Control.FOCUS_NONE
	_tab_lines.custom_minimum_size.x = 100
	_tab_lines.toggled.connect(_on_tab_toggled.bind("speaking"))
	tabs.add_child(_tab_lines)
	_tab_interface = Button.new()
	_tab_interface.text = "Interface"
	_tab_interface.toggle_mode = true
	_tab_interface.button_group = tab_group
	_tab_interface.focus_mode = Control.FOCUS_NONE
	_tab_interface.custom_minimum_size.x = 100
	_tab_interface.toggled.connect(_on_tab_toggled.bind("interface"))
	tabs.add_child(_tab_interface)
	_tab_stream = Button.new()
	_tab_stream.text = "Output"
	_tab_stream.toggle_mode = true
	_tab_stream.button_group = tab_group
	_tab_stream.focus_mode = Control.FOCUS_NONE
	_tab_stream.custom_minimum_size.x = 100
	_tab_stream.toggled.connect(_on_tab_toggled.bind("stream"))
	tabs.add_child(_tab_stream)
	_tab_import_export = Button.new()
	_tab_import_export.text = "Import/Export"
	_tab_import_export.toggle_mode = true
	_tab_import_export.button_group = tab_group
	_tab_import_export.focus_mode = Control.FOCUS_NONE
	_tab_import_export.custom_minimum_size.x = 100
	_tab_import_export.toggled.connect(_on_tab_toggled.bind("import_export"))
	tabs.add_child(_tab_import_export)

	root.add_child(HSeparator.new())

	_global_tab = VBoxContainer.new()
	_global_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_global_tab)
	_background_tab = VBoxContainer.new()
	_background_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_background_tab.visible = false
	root.add_child(_background_tab)
	_characters_tab = VBoxContainer.new()
	_characters_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_characters_tab.visible = false
	root.add_child(_characters_tab)
	_cosmetics_tab = VBoxContainer.new()
	_cosmetics_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cosmetics_tab.visible = false
	root.add_child(_cosmetics_tab)
	_lines_tab = VBoxContainer.new()
	_lines_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lines_tab.visible = false
	root.add_child(_lines_tab)
	_interface_tab = VBoxContainer.new()
	_interface_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_interface_tab.visible = false
	root.add_child(_interface_tab)
	_stream_tab = VBoxContainer.new()
	_stream_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stream_tab.visible = false
	root.add_child(_stream_tab)
	_import_export_tab = VBoxContainer.new()
	_import_export_tab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_import_export_tab.visible = false
	root.add_child(_import_export_tab)

	# ---- global settings ----
	_tags_check = CheckBox.new()
	_tags_check.text = "Name tags"
	_tags_check.toggled.connect(_on_tags_toggled)
	_global_tab.add_child(_tags_check)

	_tag_scale_slider = HSlider.new()
	_tag_scale_slider.min_value = 0.5
	_tag_scale_slider.max_value = 2.5
	_tag_scale_slider.step = 0.05
	_tag_scale_slider.value_changed.connect(_on_tag_scale_changed)
	_tag_scale_label = _label_with("", 104)
	_tag_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_global_tab.add_child(_slider_row("Name size", _tag_scale_slider, _tag_scale_label))

	_ouch_slider = HSlider.new()
	_ouch_slider.min_value = 50.0
	_ouch_slider.max_value = 1200.0
	_ouch_slider.step = 10.0
	_ouch_slider.value_changed.connect(_on_ouch_threshold_changed)
	_ouch_label = _label_with("", 104)
	_ouch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_global_tab.add_child(_slider_row("Ouch speed", _ouch_slider, _ouch_label))

	var tag_font_row := HBoxContainer.new()
	tag_font_row.add_theme_constant_override("separation", 10)
	_global_tab.add_child(tag_font_row)
	tag_font_row.add_child(_label_with("Name tag font", 104))
	_tag_font_option = OptionButton.new()
	for font_name in stage.SPEECH_FONT_NAMES:
		_tag_font_option.add_item(font_name)
	_tag_font_option.item_selected.connect(_on_tag_font_selected)
	tag_font_row.add_child(_tag_font_option)

	# ---- background tab ----
	var bg_heading := Label.new()
	bg_heading.text = "Background"
	bg_heading.add_theme_font_size_override("font_size", 20)
	_background_tab.add_child(bg_heading)

	var bg_desc := Label.new()
	bg_desc.text = "Solid color is best for chroma keying. Animated environments and custom images replace the key color."
	bg_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bg_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_background_tab.add_child(bg_desc)

	var bg_mode_row := HBoxContainer.new()
	bg_mode_row.add_theme_constant_override("separation", 10)
	_background_tab.add_child(bg_mode_row)
	bg_mode_row.add_child(_label_with("Mode", 84))
	_bg_mode_option = OptionButton.new()
	for mode_label in stage.BACKGROUND_MODE_LABELS:
		_bg_mode_option.add_item(mode_label)
	_bg_mode_option.item_selected.connect(_on_bg_mode_selected)
	bg_mode_row.add_child(_bg_mode_option)

	_bg_solid_section = VBoxContainer.new()
	_bg_solid_section.add_theme_constant_override("separation", 9)
	_background_tab.add_child(_bg_solid_section)
	var bg_preset_row := HBoxContainer.new()
	bg_preset_row.add_theme_constant_override("separation", 10)
	_bg_solid_section.add_child(bg_preset_row)
	bg_preset_row.add_child(_label_with("Preset", 84))
	_bg_option = OptionButton.new()
	for preset_name in ["Green", "Blue", "Magenta", "Black", "Custom"]:
		_bg_option.add_item(preset_name)
	_bg_option.item_selected.connect(_on_bg_option)
	bg_preset_row.add_child(_bg_option)
	var bg_color_row := HBoxContainer.new()
	bg_color_row.add_theme_constant_override("separation", 10)
	_bg_solid_section.add_child(bg_color_row)
	bg_color_row.add_child(_label_with("Color", 84))
	_bg_picker = ColorPickerButton.new()
	_bg_picker.edit_alpha = false
	_bg_picker.custom_minimum_size = Vector2(84, 40)
	_bg_picker.color_changed.connect(_on_bg_picker)
	_style_color_popup(_bg_picker)
	bg_color_row.add_child(_bg_picker)

	_bg_animated_section = VBoxContainer.new()
	_bg_animated_section.visible = false
	_bg_animated_section.add_theme_constant_override("separation", 9)
	_background_tab.add_child(_bg_animated_section)
	var bg_environment_row := HBoxContainer.new()
	bg_environment_row.add_theme_constant_override("separation", 10)
	_bg_animated_section.add_child(bg_environment_row)
	bg_environment_row.add_child(_label_with("Environment", 84))
	_bg_environment_option = OptionButton.new()
	for environment_label in stage.BACKGROUND_ENVIRONMENT_LABELS:
		_bg_environment_option.add_item(environment_label)
	_bg_environment_option.item_selected.connect(_on_bg_environment_selected)
	bg_environment_row.add_child(_bg_environment_option)

	_bg_image_section = VBoxContainer.new()
	_bg_image_section.visible = false
	_bg_image_section.add_theme_constant_override("separation", 9)
	_background_tab.add_child(_bg_image_section)
	var bg_image_row := HBoxContainer.new()
	bg_image_row.add_theme_constant_override("separation", 10)
	_bg_image_section.add_child(bg_image_row)
	bg_image_row.add_child(_label_with("Image", 84))
	_bg_image_edit = LineEdit.new()
	_bg_image_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bg_image_edit.placeholder_text = "PNG / JPG / WebP path"
	_bg_image_edit.text_changed.connect(_on_bg_image_path_changed)
	bg_image_row.add_child(_bg_image_edit)
	var bg_browse_btn := Button.new()
	bg_browse_btn.text = "Browse..."
	bg_browse_btn.pressed.connect(_on_bg_image_browse)
	bg_image_row.add_child(bg_browse_btn)
	var bg_clear_btn := Button.new()
	bg_clear_btn.text = "Clear"
	bg_clear_btn.pressed.connect(_on_bg_image_clear)
	bg_image_row.add_child(bg_clear_btn)
	var bg_fit_row := HBoxContainer.new()
	bg_fit_row.add_theme_constant_override("separation", 10)
	_bg_image_section.add_child(bg_fit_row)
	bg_fit_row.add_child(_label_with("Scaling", 84))
	_bg_image_fit_option = OptionButton.new()
	for fit_label in stage.BACKGROUND_IMAGE_FIT_LABELS:
		_bg_image_fit_option.add_item(fit_label)
	_bg_image_fit_option.item_selected.connect(_on_bg_image_fit_selected)
	bg_fit_row.add_child(_bg_image_fit_option)
	var bg_image_hint := Label.new()
	bg_image_hint.text = "Centered fill keeps proportions and crops; Stretch fills the stage directly."
	bg_image_hint.add_theme_font_size_override("font_size", 12)
	_bg_image_section.add_child(bg_image_hint)

	# ---- characters content: list + editor ----
	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	_characters_tab.add_child(content)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 250
	left.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	left.add_theme_constant_override("separation", 7)
	content.add_child(left)
	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_FILL
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.item_selected.connect(_on_select)
	left.add_child(_list)
	var list_btns := HBoxContainer.new()
	list_btns.add_theme_constant_override("separation", 7)
	left.add_child(list_btns)
	var add_btn := Button.new()
	add_btn.text = "Add"
	add_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_btn.pressed.connect(_on_add)
	list_btns.add_child(add_btn)
	var remove_btn := Button.new()
	remove_btn.text = "Remove"
	remove_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	remove_btn.pressed.connect(_on_remove)
	list_btns.add_child(remove_btn)

	_character_preview = CharacterPreviewScript.new()
	_character_preview.stage = stage
	_character_preview.custom_minimum_size = Vector2(160, 160)
	_character_preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_character_preview.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	left.add_child(_character_preview)

	_character_side = VBoxContainer.new()
	_character_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_character_side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_character_side.add_theme_constant_override("separation", 7)
	content.add_child(_character_side)

	var char_subtabs := HBoxContainer.new()
	char_subtabs.add_theme_constant_override("separation", 4)
	_character_side.add_child(char_subtabs)
	var char_subtab_group := ButtonGroup.new()
	_char_subtab_edit = Button.new()
	_char_subtab_edit.text = "Edit"
	_char_subtab_edit.toggle_mode = true
	_char_subtab_edit.button_group = char_subtab_group
	_char_subtab_edit.button_pressed = true
	_char_subtab_edit.focus_mode = Control.FOCUS_NONE
	_char_subtab_edit.custom_minimum_size.x = 100
	_char_subtab_edit.toggled.connect(_on_character_tab_toggled.bind("edit"))
	char_subtabs.add_child(_char_subtab_edit)
	_char_subtab_import_export = Button.new()
	_char_subtab_import_export.text = "Import/Export"
	_char_subtab_import_export.toggle_mode = true
	_char_subtab_import_export.button_group = char_subtab_group
	_char_subtab_import_export.focus_mode = Control.FOCUS_NONE
	_char_subtab_import_export.custom_minimum_size.x = 100
	_char_subtab_import_export.toggled.connect(_on_character_tab_toggled.bind("import_export"))
	char_subtabs.add_child(_char_subtab_import_export)

	_char_edit_panel = VBoxContainer.new()
	_char_edit_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_char_edit_panel.add_theme_constant_override("separation", 0)
	_character_side.add_child(_char_edit_panel)
	_char_import_export_panel = VBoxContainer.new()
	_char_import_export_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_char_import_export_panel.visible = false
	_char_import_export_panel.add_theme_constant_override("separation", 9)
	_character_side.add_child(_char_import_export_panel)

	_editor = VBoxContainer.new()
	_editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_editor.add_theme_constant_override("separation", 9)
	_char_edit_panel.add_child(_editor)

	# name
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	_editor.add_child(name_row)
	name_row.add_child(_label_with("Name", 84))
	_name_edit = LineEdit.new()
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.placeholder_text = "Name tag text"
	_name_edit.text_changed.connect(_on_name_changed)
	name_row.add_child(_name_edit)

	# speed
	_speed_slider = HSlider.new()
	_speed_slider.min_value = 20
	_speed_slider.max_value = 250
	_speed_slider.step = 5
	_speed_slider.value_changed.connect(_on_speed_changed)
	_speed_label = _label_with("", 104)
	_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_editor.add_child(_slider_row("Speed", _speed_slider, _speed_label))

	# jump
	_jump_slider = HSlider.new()
	_jump_slider.min_value = 20
	_jump_slider.max_value = 250
	_jump_slider.step = 5
	_jump_slider.value_changed.connect(_on_jump_changed)
	_jump_label = _label_with("", 104)
	_jump_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_editor.add_child(_slider_row("Jump", _jump_slider, _jump_label))

	# scale (per character)
	_scale_slider = HSlider.new()
	_scale_slider.min_value = 0.5
	_scale_slider.max_value = 2.0
	_scale_slider.step = 0.05
	_scale_slider.value_changed.connect(_on_scale_changed)
	_scale_label = _label_with("", 104)
	_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_editor.add_child(_slider_row("Scale", _scale_slider, _scale_label))

	# hat
	var hat_row := HBoxContainer.new()
	hat_row.add_theme_constant_override("separation", 10)
	_editor.add_child(hat_row)
	hat_row.add_child(_label_with("Hat", 84))
	_hat_option = OptionButton.new()
	_refresh_character_cosmetic_options()
	_hat_option.item_selected.connect(_on_hat_selected)
	hat_row.add_child(_hat_option)

	# accessory
	var accessory_row := HBoxContainer.new()
	accessory_row.add_theme_constant_override("separation", 10)
	_editor.add_child(accessory_row)
	accessory_row.add_child(_label_with("Accessory", 84))
	_accessory_option = OptionButton.new()
	_accessory_option.item_selected.connect(_on_accessory_selected)
	accessory_row.add_child(_accessory_option)
	_refresh_character_cosmetic_options()

	# sprite
	var sprite_row := HBoxContainer.new()
	sprite_row.add_theme_constant_override("separation", 7)
	_editor.add_child(sprite_row)
	sprite_row.add_child(_label_with("Sprite", 84))
	_sprite_edit = LineEdit.new()
	_sprite_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sprite_edit.placeholder_text = "PNG / JPG / WebP path (optional)"
	_sprite_edit.text_changed.connect(_on_sprite_path_changed)
	sprite_row.add_child(_sprite_edit)
	var browse_btn := Button.new()
	browse_btn.text = "Browse..."
	browse_btn.pressed.connect(_on_browse_variant.bind("sprite"))
	sprite_row.add_child(browse_btn)
	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	clear_btn.pressed.connect(_set_sprite_variant.bind("sprite", ""))
	sprite_row.add_child(clear_btn)

	# blink sprite
	var blink_row := HBoxContainer.new()
	blink_row.add_theme_constant_override("separation", 7)
	_editor.add_child(blink_row)
	_sprite_blink_check = CheckBox.new()
	_sprite_blink_check.text = "Blink"
	_sprite_blink_check.custom_minimum_size.x = 84
	_sprite_blink_check.toggled.connect(_on_sprite_blink_toggled)
	blink_row.add_child(_sprite_blink_check)
	_sprite_blink_edit = LineEdit.new()
	_sprite_blink_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sprite_blink_edit.placeholder_text = "Blink image (optional)"
	_sprite_blink_edit.text_changed.connect(_on_sprite_variant_path_changed.bind("sprite_blink"))
	blink_row.add_child(_sprite_blink_edit)
	_sprite_blink_browse = Button.new()
	_sprite_blink_browse.text = "Browse..."
	_sprite_blink_browse.pressed.connect(_on_browse_variant.bind("sprite_blink"))
	blink_row.add_child(_sprite_blink_browse)
	_sprite_blink_clear = Button.new()
	_sprite_blink_clear.text = "Clear"
	_sprite_blink_clear.pressed.connect(_set_sprite_variant.bind("sprite_blink", ""))
	blink_row.add_child(_sprite_blink_clear)

	# ouch sprite
	var ouch_row := HBoxContainer.new()
	ouch_row.add_theme_constant_override("separation", 7)
	_editor.add_child(ouch_row)
	_sprite_ouch_check = CheckBox.new()
	_sprite_ouch_check.text = "Ouch"
	_sprite_ouch_check.custom_minimum_size.x = 84
	_sprite_ouch_check.toggled.connect(_on_sprite_ouch_toggled)
	ouch_row.add_child(_sprite_ouch_check)
	_sprite_ouch_edit = LineEdit.new()
	_sprite_ouch_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sprite_ouch_edit.placeholder_text = "Ouch image (optional)"
	_sprite_ouch_edit.text_changed.connect(_on_sprite_variant_path_changed.bind("sprite_ouch"))
	ouch_row.add_child(_sprite_ouch_edit)
	_sprite_ouch_browse = Button.new()
	_sprite_ouch_browse.text = "Browse..."
	_sprite_ouch_browse.pressed.connect(_on_browse_variant.bind("sprite_ouch"))
	ouch_row.add_child(_sprite_ouch_browse)
	_sprite_ouch_clear = Button.new()
	_sprite_ouch_clear.text = "Clear"
	_sprite_ouch_clear.pressed.connect(_set_sprite_variant.bind("sprite_ouch", ""))
	ouch_row.add_child(_sprite_ouch_clear)

	# happy sprite
	var happy_row := HBoxContainer.new()
	happy_row.add_theme_constant_override("separation", 7)
	_editor.add_child(happy_row)
	_sprite_happy_check = CheckBox.new()
	_sprite_happy_check.text = "Happy"
	_sprite_happy_check.custom_minimum_size.x = 84
	_sprite_happy_check.toggled.connect(_on_sprite_happy_toggled)
	happy_row.add_child(_sprite_happy_check)
	_sprite_happy_edit = LineEdit.new()
	_sprite_happy_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sprite_happy_edit.placeholder_text = "Happy image (optional)"
	_sprite_happy_edit.text_changed.connect(_on_sprite_variant_path_changed.bind("sprite_happy"))
	happy_row.add_child(_sprite_happy_edit)
	_sprite_happy_browse = Button.new()
	_sprite_happy_browse.text = "Browse..."
	_sprite_happy_browse.pressed.connect(_on_browse_variant.bind("sprite_happy"))
	happy_row.add_child(_sprite_happy_browse)
	_sprite_happy_clear = Button.new()
	_sprite_happy_clear.text = "Clear"
	_sprite_happy_clear.pressed.connect(_set_sprite_variant.bind("sprite_happy", ""))
	happy_row.add_child(_sprite_happy_clear)

	_attachment_section = VBoxContainer.new()
	_attachment_section.visible = false
	_attachment_section.add_theme_constant_override("separation", 7)
	_editor.add_child(_attachment_section)
	_attachment_selector = AttachmentSelectorScript.new()
	_attachment_selector.attachment_changed.connect(_on_attachment_changed)
	_attachment_selector.attachment_finished.connect(_on_attachment_finished)
	_attachment_section.add_child(_attachment_selector)

	_hat_scale_slider = HSlider.new()
	_hat_scale_slider.min_value = 0.25
	_hat_scale_slider.max_value = 3.0
	_hat_scale_slider.step = 0.05
	_hat_scale_slider.value_changed.connect(_on_hat_scale_changed)
	_hat_scale_label = _label_with("", 104)
	_hat_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_attachment_section.add_child(_slider_row("Hat scale", _hat_scale_slider, _hat_scale_label))

	_accessory_scale_slider = HSlider.new()
	_accessory_scale_slider.min_value = 0.25
	_accessory_scale_slider.max_value = 3.0
	_accessory_scale_slider.step = 0.05
	_accessory_scale_slider.value_changed.connect(_on_accessory_scale_changed)
	_accessory_scale_label = _label_with("", 104)
	_accessory_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_attachment_section.add_child(_slider_row("Accessory scale", _accessory_scale_slider, _accessory_scale_label))

	# colors
	var colors_row := HBoxContainer.new()
	colors_row.add_theme_constant_override("separation", 18)
	_editor.add_child(colors_row)
	for item in [["Body", "body"]]:
		colors_row.add_child(_color_picker(item[0], item[1]))

	# ---- character import/export panel ----
	var char_export_heading := Label.new()
	char_export_heading.text = "Character schema"
	char_export_heading.add_theme_font_size_override("font_size", 20)
	_char_import_export_panel.add_child(char_export_heading)

	var char_export_description := Label.new()
	char_export_description.text = "Save the selected character's setup as a reusable JSON schema in saves/characters, or load one onto them. Loading replaces their settings but keeps their current position."
	char_export_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	char_export_description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_char_import_export_panel.add_child(char_export_description)

	var char_export_name_row := HBoxContainer.new()
	char_export_name_row.add_theme_constant_override("separation", 10)
	_char_import_export_panel.add_child(char_export_name_row)
	char_export_name_row.add_child(_label_with("File name", 84))
	_character_export_name_edit = LineEdit.new()
	_character_export_name_edit.text = "slimeparty_character"
	_character_export_name_edit.placeholder_text = "slimeparty_character"
	_character_export_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	char_export_name_row.add_child(_character_export_name_edit)

	var char_export_buttons := HBoxContainer.new()
	char_export_buttons.add_theme_constant_override("separation", 8)
	_char_import_export_panel.add_child(char_export_buttons)
	var char_export_save_btn := Button.new()
	char_export_save_btn.text = "Save character schema"
	char_export_save_btn.pressed.connect(_on_character_export_save_pressed)
	char_export_buttons.add_child(char_export_save_btn)
	var char_export_load_btn := Button.new()
	char_export_load_btn.text = "Load character schema"
	char_export_load_btn.pressed.connect(_on_character_export_load_pressed)
	char_export_buttons.add_child(char_export_load_btn)

	_char_import_export_panel.add_child(_label_with("Saved character schemas", 0))
	_character_export_file_list = ItemList.new()
	_character_export_file_list.custom_minimum_size.y = 160
	_character_export_file_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_character_export_file_list.item_selected.connect(_on_character_export_file_selected)
	_character_export_file_list.item_activated.connect(_on_character_export_file_activated)
	_char_import_export_panel.add_child(_character_export_file_list)

	# ---- cosmetics tab ----
	var cosmetics_content := HBoxContainer.new()
	cosmetics_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cosmetics_content.add_theme_constant_override("separation", 14)
	_cosmetics_tab.add_child(cosmetics_content)

	var cosmetics_left := VBoxContainer.new()
	cosmetics_left.custom_minimum_size.x = 250
	cosmetics_left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cosmetics_left.add_theme_constant_override("separation", 7)
	cosmetics_content.add_child(cosmetics_left)

	var hats_heading := Label.new()
	hats_heading.text = "Hats"
	hats_heading.add_theme_font_size_override("font_size", 20)
	cosmetics_left.add_child(hats_heading)
	_hat_list = ItemList.new()
	_hat_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hat_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hat_list.custom_minimum_size.y = 110
	_hat_list.item_selected.connect(_on_cosmetic_selected.bind("hat"))
	cosmetics_left.add_child(_hat_list)
	var hat_btns := HBoxContainer.new()
	hat_btns.add_theme_constant_override("separation", 7)
	cosmetics_left.add_child(hat_btns)
	var add_hat_btn := Button.new()
	add_hat_btn.text = "Add hat..."
	add_hat_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_hat_btn.pressed.connect(_on_cosmetic_add_pressed.bind("hat"))
	hat_btns.add_child(add_hat_btn)
	_remove_hat_btn = Button.new()
	_remove_hat_btn.text = "Remove"
	_remove_hat_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_remove_hat_btn.pressed.connect(_on_cosmetic_remove_pressed.bind("hat"))
	hat_btns.add_child(_remove_hat_btn)

	var accessories_heading := Label.new()
	accessories_heading.text = "Accessories"
	accessories_heading.add_theme_font_size_override("font_size", 20)
	cosmetics_left.add_child(accessories_heading)
	_accessory_list = ItemList.new()
	_accessory_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_accessory_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_accessory_list.custom_minimum_size.y = 110
	_accessory_list.item_selected.connect(_on_cosmetic_selected.bind("accessory"))
	cosmetics_left.add_child(_accessory_list)
	var accessory_btns := HBoxContainer.new()
	accessory_btns.add_theme_constant_override("separation", 7)
	cosmetics_left.add_child(accessory_btns)
	var add_accessory_btn := Button.new()
	add_accessory_btn.text = "Add accessory..."
	add_accessory_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_accessory_btn.pressed.connect(_on_cosmetic_add_pressed.bind("accessory"))
	accessory_btns.add_child(add_accessory_btn)
	_remove_accessory_btn = Button.new()
	_remove_accessory_btn.text = "Remove"
	_remove_accessory_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_remove_accessory_btn.pressed.connect(_on_cosmetic_remove_pressed.bind("accessory"))
	accessory_btns.add_child(_remove_accessory_btn)

	var cosmetics_right := VBoxContainer.new()
	cosmetics_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cosmetics_right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cosmetics_right.add_theme_constant_override("separation", 9)
	cosmetics_content.add_child(cosmetics_right)

	var cosmetic_preview_row := HBoxContainer.new()
	cosmetic_preview_row.add_theme_constant_override("separation", 14)
	cosmetics_right.add_child(cosmetic_preview_row)
	_cosmetic_preview = CosmeticPreviewScript.new()
	cosmetic_preview_row.add_child(_cosmetic_preview)
	var cosmetic_info := VBoxContainer.new()
	cosmetic_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cosmetic_info.add_theme_constant_override("separation", 9)
	cosmetic_preview_row.add_child(cosmetic_info)
	_cosmetic_type_label = Label.new()
	cosmetic_info.add_child(_cosmetic_type_label)
	var cosmetic_name_row := HBoxContainer.new()
	cosmetic_name_row.add_theme_constant_override("separation", 10)
	cosmetic_info.add_child(cosmetic_name_row)
	cosmetic_name_row.add_child(_label_with("Name", 84))
	_cosmetic_name_edit = LineEdit.new()
	_cosmetic_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cosmetic_name_edit.placeholder_text = "Cosmetic name"
	_cosmetic_name_edit.text_changed.connect(_on_cosmetic_name_changed)
	cosmetic_name_row.add_child(_cosmetic_name_edit)
	_cosmetic_path_row = HBoxContainer.new()
	_cosmetic_path_row.add_theme_constant_override("separation", 7)
	cosmetic_info.add_child(_cosmetic_path_row)
	_cosmetic_path_row.add_child(_label_with("Image", 84))
	_cosmetic_path_edit = LineEdit.new()
	_cosmetic_path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cosmetic_path_edit.placeholder_text = "PNG / JPG / WebP path"
	_cosmetic_path_edit.text_changed.connect(_on_cosmetic_path_changed)
	_cosmetic_path_row.add_child(_cosmetic_path_edit)
	var cosmetic_browse_btn := Button.new()
	cosmetic_browse_btn.text = "Browse..."
	cosmetic_browse_btn.pressed.connect(_on_cosmetic_path_browse)
	_cosmetic_path_row.add_child(cosmetic_browse_btn)

	var cosmetic_hint := Label.new()
	cosmetic_hint.text = "Imported images are scaled to match the default hat and accessory pixel size."
	cosmetic_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cosmetic_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cosmetics_right.add_child(cosmetic_hint)

	_cosmetic_settings_section = VBoxContainer.new()
	_cosmetic_settings_section.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cosmetic_settings_section.add_theme_constant_override("separation", 7)
	cosmetics_right.add_child(_cosmetic_settings_section)
	_cosmetic_settings_heading = Label.new()
	_cosmetic_settings_heading.text = "Hat settings"
	_cosmetic_settings_heading.add_theme_font_size_override("font_size", 18)
	_cosmetic_settings_section.add_child(_cosmetic_settings_heading)
	var cosmetic_settings_placeholder := Label.new()
	cosmetic_settings_placeholder.text = "No settings yet."
	_cosmetic_settings_section.add_child(cosmetic_settings_placeholder)

	# ---- speaking tab: sub-tabs ----
	var subtabs := HBoxContainer.new()
	subtabs.add_theme_constant_override("separation", 4)
	_lines_tab.add_child(subtabs)
	var subtab_group := ButtonGroup.new()
	_subtab_lines = Button.new()
	_subtab_lines.text = "Lines"
	_subtab_lines.toggle_mode = true
	_subtab_lines.button_group = subtab_group
	_subtab_lines.button_pressed = true
	_subtab_lines.focus_mode = Control.FOCUS_NONE
	_subtab_lines.custom_minimum_size.x = 100
	_subtab_lines.toggled.connect(_on_speaking_tab_toggled.bind("lines"))
	subtabs.add_child(_subtab_lines)
	_subtab_settings = Button.new()
	_subtab_settings.text = "Settings"
	_subtab_settings.toggle_mode = true
	_subtab_settings.button_group = subtab_group
	_subtab_settings.focus_mode = Control.FOCUS_NONE
	_subtab_settings.custom_minimum_size.x = 100
	_subtab_settings.toggled.connect(_on_speaking_tab_toggled.bind("settings"))
	subtabs.add_child(_subtab_settings)

	_speaking_lines_panel = VBoxContainer.new()
	_speaking_lines_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lines_tab.add_child(_speaking_lines_panel)
	_speaking_settings_panel = VBoxContainer.new()
	_speaking_settings_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_speaking_settings_panel.visible = false
	_lines_tab.add_child(_speaking_settings_panel)

	var lines_content := HBoxContainer.new()
	lines_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lines_content.add_theme_constant_override("separation", 14)
	_speaking_lines_panel.add_child(lines_content)

	var lines_left := VBoxContainer.new()
	lines_left.custom_minimum_size.x = 250
	lines_left.add_theme_constant_override("separation", 7)
	lines_content.add_child(lines_left)
	_lines_list = ItemList.new()
	_lines_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lines_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lines_list.item_selected.connect(_on_line_selected)
	lines_left.add_child(_lines_list)
	var line_btns := HBoxContainer.new()
	line_btns.add_theme_constant_override("separation", 7)
	lines_left.add_child(line_btns)
	var add_line_btn := Button.new()
	add_line_btn.text = "Add"
	add_line_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_line_btn.pressed.connect(_on_line_add)
	line_btns.add_child(add_line_btn)
	var remove_line_btn := Button.new()
	remove_line_btn.text = "Remove"
	remove_line_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	remove_line_btn.pressed.connect(_on_line_remove)
	line_btns.add_child(remove_line_btn)

	var lines_editor := VBoxContainer.new()
	lines_editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines_editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lines_editor.add_theme_constant_override("separation", 9)
	lines_content.add_child(lines_editor)
	lines_editor.add_child(_label_with("Line text", 0))
	_line_edit = LineEdit.new()
	_line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line_edit.placeholder_text = "What should they say?"
	_line_edit.editable = false
	_line_edit.text_changed.connect(_on_line_text_changed)
	lines_editor.add_child(_line_edit)

	# ---- speaking settings ----
	var settings_root := VBoxContainer.new()
	settings_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_root.add_theme_constant_override("separation", 9)
	_speaking_settings_panel.add_child(settings_root)

	_speech_scale_slider = HSlider.new()
	_speech_scale_slider.min_value = 0.5
	_speech_scale_slider.max_value = 2.0
	_speech_scale_slider.step = 0.05
	_speech_scale_slider.value_changed.connect(_on_speech_scale_changed)
	_speech_scale_label = _label_with("", 104)
	_speech_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	settings_root.add_child(_slider_row("Bubble scale", _speech_scale_slider, _speech_scale_label))

	_speech_duration_slider = HSlider.new()
	_speech_duration_slider.min_value = 1.0
	_speech_duration_slider.max_value = 10.0
	_speech_duration_slider.step = 0.25
	_speech_duration_slider.value_changed.connect(_on_speech_duration_changed)
	_speech_duration_label = _label_with("", 104)
	_speech_duration_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	settings_root.add_child(_slider_row("Bubble time", _speech_duration_slider, _speech_duration_label))

	var font_row := HBoxContainer.new()
	font_row.add_theme_constant_override("separation", 10)
	settings_root.add_child(font_row)
	font_row.add_child(_label_with("Font", 84))
	_speech_font_option = OptionButton.new()
	for font_name in stage.SPEECH_FONT_NAMES:
		_speech_font_option.add_item(font_name)
	_speech_font_option.item_selected.connect(_on_speech_font_selected)
	font_row.add_child(_speech_font_option)

	# ---- interface tab ----
	var interface_heading := Label.new()
	interface_heading.text = "Interface"
	interface_heading.add_theme_font_size_override("font_size", 20)
	_interface_tab.add_child(interface_heading)

	var interface_hint := Label.new()
	interface_hint.text = "Interface settings are session-only and are not saved to config."
	interface_hint.add_theme_font_size_override("font_size", 12)
	_interface_tab.add_child(interface_hint)

	var stage_mode_row := HBoxContainer.new()
	stage_mode_row.add_theme_constant_override("separation", 10)
	_interface_tab.add_child(stage_mode_row)
	stage_mode_row.add_child(_label_with("Render style", 104))
	_stage_mode_option = OptionButton.new()
	for mode_label in stage.STAGE_VIEW_MODE_LABELS:
		_stage_mode_option.add_item(mode_label)
	_stage_mode_option.item_selected.connect(_on_stage_mode_selected)
	stage_mode_row.add_child(_stage_mode_option)

	_window_size_row = HBoxContainer.new()
	_window_size_row.add_theme_constant_override("separation", 10)
	_interface_tab.add_child(_window_size_row)
	_window_size_row.add_child(_label_with("Window size", 104))
	_window_width_edit = LineEdit.new()
	_window_width_edit.custom_minimum_size.x = 80
	_window_width_edit.max_length = 5
	_window_width_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_window_width_edit.placeholder_text = "Width"
	_window_width_edit.text_submitted.connect(_on_window_size_submitted)
	_window_size_row.add_child(_window_width_edit)
	var size_x_label := Label.new()
	size_x_label.text = "x"
	_window_size_row.add_child(size_x_label)
	_window_height_edit = LineEdit.new()
	_window_height_edit.custom_minimum_size.x = 80
	_window_height_edit.max_length = 5
	_window_height_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_window_height_edit.placeholder_text = "Height"
	_window_height_edit.text_submitted.connect(_on_window_size_submitted)
	_window_size_row.add_child(_window_height_edit)
	var size_px_label := Label.new()
	size_px_label.text = "pixels"
	_window_size_row.add_child(size_px_label)
	var size_apply_btn := Button.new()
	size_apply_btn.text = "Apply"
	size_apply_btn.pressed.connect(_on_window_size_apply_pressed)
	_window_size_row.add_child(size_apply_btn)

	# ---- stream output tab ----
	var stream_heading := Label.new()
	stream_heading.text = "Stream output"
	stream_heading.add_theme_font_size_override("font_size", 20)
	_stream_tab.add_child(stream_heading)

	_stream_check = CheckBox.new()
	_stream_check.text = "Enable stream output"
	_stream_check.toggled.connect(_on_stream_enabled_toggled)
	_stream_tab.add_child(_stream_check)

	var stream_name_row := HBoxContainer.new()
	stream_name_row.add_theme_constant_override("separation", 10)
	_stream_tab.add_child(stream_name_row)
	stream_name_row.add_child(_label_with("Stream name", 104))
	_stream_name_edit = LineEdit.new()
	_stream_name_edit.custom_minimum_size.x = 220
	_stream_name_edit.max_length = 64
	_stream_name_edit.placeholder_text = "Slime Party"
	_stream_name_edit.text_submitted.connect(_on_stream_name_submitted)
	_stream_name_edit.focus_exited.connect(_on_stream_name_focus_exited)
	stream_name_row.add_child(_stream_name_edit)

	var stream_fps_row := HBoxContainer.new()
	stream_fps_row.add_theme_constant_override("separation", 10)
	_stream_tab.add_child(stream_fps_row)
	stream_fps_row.add_child(_label_with("Frame rate", 104))
	_stream_fps_option = OptionButton.new()
	for fps in stage.STREAM_FPS_OPTIONS:
		_stream_fps_option.add_item("%d FPS" % int(fps))
	_stream_fps_option.item_selected.connect(_on_stream_fps_selected)
	stream_fps_row.add_child(_stream_fps_option)

	var stream_size_hint := Label.new()
	stream_size_hint.text = "Stream size follows the stage window. OBS keeps the format selected for its source while attached; reselect it after resizing."
	stream_size_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stream_size_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stream_tab.add_child(stream_size_hint)

	var stream_hint := Label.new()
	stream_hint.text = "Linux: in OBS, add a Video Capture Device (PipeWire) source and pick Slime Party."
	stream_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stream_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stream_tab.add_child(stream_hint)

	_stream_status = Label.new()
	_stream_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stream_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stream_tab.add_child(_stream_status)

	# ---- import / export tab ----
	var export_heading := Label.new()
	export_heading.text = "Global config"
	export_heading.add_theme_font_size_override("font_size", 20)
	_import_export_tab.add_child(export_heading)

	var export_description := Label.new()
	export_description.text = "Save the current global settings and all character setups to a simple JSON file in saves/global, or load a saved one. Character-specific schemas live in saves/characters."
	export_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	export_description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_import_export_tab.add_child(export_description)

	var export_name_row := HBoxContainer.new()
	export_name_row.add_theme_constant_override("separation", 10)
	_import_export_tab.add_child(export_name_row)
	export_name_row.add_child(_label_with("File name", 84))
	_export_name_edit = LineEdit.new()
	_export_name_edit.text = "slimeparty_global"
	_export_name_edit.placeholder_text = "slimeparty_global"
	_export_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	export_name_row.add_child(_export_name_edit)

	var export_buttons := HBoxContainer.new()
	export_buttons.add_theme_constant_override("separation", 8)
	_import_export_tab.add_child(export_buttons)
	var export_save_btn := Button.new()
	export_save_btn.text = "Save current config"
	export_save_btn.pressed.connect(_on_export_save_pressed)
	export_buttons.add_child(export_save_btn)
	var export_load_btn := Button.new()
	export_load_btn.text = "Load config"
	export_load_btn.pressed.connect(_on_export_load_pressed)
	export_buttons.add_child(export_load_btn)

	_import_export_tab.add_child(_label_with("Saved global configs", 0))
	_export_file_list = ItemList.new()
	_export_file_list.custom_minimum_size.y = 160
	_export_file_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_export_file_list.item_selected.connect(_on_export_file_selected)
	_export_file_list.item_activated.connect(_on_export_file_activated)
	_import_export_tab.add_child(_export_file_list)

	var footer_margin := MarginContainer.new()
	footer_margin.add_theme_constant_override("margin_left", 10)
	footer_margin.add_theme_constant_override("margin_top", 0)
	footer_margin.add_theme_constant_override("margin_right", 10)
	footer_margin.add_theme_constant_override("margin_bottom", 4)
	outer.add_child(footer_margin)
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 0)
	footer_margin.add_child(status_row)
	_status = Label.new()
	_status.modulate = Color(0.55, 0.05, 0.05)
	_status.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_status)
	var grip = ResizeGripScript.new()
	if embedded:
		grip.target_control = self
	status_row.add_child(grip)

	_file_dialog = FileDialog.new()
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	_file_dialog.title = "Choose a character image"
	_file_dialog.size = Vector2i(900, 600)
	_file_dialog.theme = _theme
	_file_dialog.file_selected.connect(_on_file_selected)
	add_child(_file_dialog)

	_background_file_dialog = FileDialog.new()
	_background_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_background_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_background_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	_background_file_dialog.title = "Choose a background image"
	_background_file_dialog.size = Vector2i(900, 600)
	_background_file_dialog.theme = _theme
	_background_file_dialog.file_selected.connect(_on_background_file_selected)
	add_child(_background_file_dialog)

	_cosmetic_file_dialog = FileDialog.new()
	_cosmetic_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_cosmetic_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_cosmetic_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	_cosmetic_file_dialog.title = "Choose a hat image"
	_cosmetic_file_dialog.size = Vector2i(900, 600)
	_cosmetic_file_dialog.theme = _theme
	_cosmetic_file_dialog.file_selected.connect(_on_cosmetic_file_selected)
	add_child(_cosmetic_file_dialog)


func _slider_row(title: String, slider: HSlider, value_label: Label) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(_label_with(title, 84))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	row.add_child(value_label)
	return row


func _style_color_popup(picker: ColorPickerButton) -> void:
	var popup = picker.get_popup()
	if popup != null:
		popup.theme = _theme


func _color_picker(title: String, key: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var lbl := Label.new()
	lbl.text = title
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(lbl)
	var picker := ColorPickerButton.new()
	picker.edit_alpha = false
	picker.custom_minimum_size = Vector2(84, 40)
	picker.color_changed.connect(func(col: Color): _on_color_changed(key, col))
	_style_color_popup(picker)
	box.add_child(picker)
	_color_buttons[key] = picker
	return box


# ---------------------------------------------------------------------------
# Sync from stage
# ---------------------------------------------------------------------------

func sync() -> void:
	if stage == null:
		return
	_loading = true
	_list.clear()
	for c in stage.characters:
		var nm := str(c["name"])
		_list.add_item(nm if nm != "" else "(unnamed)")
	if _selected >= stage.characters.size():
		_selected = stage.characters.size() - 1
	if _selected < 0 and stage.characters.size() > 0:
		_selected = 0
	if _selected >= 0:
		_list.select(_selected)
	_loading = false
	_refresh_character_cosmetic_options()
	_load_lines()
	_sync_cosmetics()
	refresh_values()


# Update the values shown by the controls without rebuilding lists or
# dropdowns. Called on every edit so both panel copies mirror each other
# without the cost of a full structural sync.
func refresh_values() -> void:
	if stage == null:
		return
	# A structural change happened elsewhere (for example a character was
	# added from the stage context menu). Fall back to the full sync.
	if _list.item_count != stage.characters.size() \
			or _lines_list.item_count != stage.speech_lines.size() \
			or _hat_list.item_count != stage.cosmetic_entries("hat").size() \
			or _accessory_list.item_count != stage.cosmetic_entries("accessory").size():
		sync()
		return
	_loading = true
	_bg_picker.color = stage.key_color
	var preset_idx: int = stage.KEY_PRESETS.size()
	for i in stage.KEY_PRESETS.size():
		if stage.KEY_PRESETS[i].is_equal_approx(stage.key_color):
			preset_idx = i
			break
	_bg_option.select(preset_idx)
	var mode_idx: int = stage.BACKGROUND_MODES.find(stage.background_mode)
	_bg_mode_option.select(maxi(0, mode_idx))
	var environment_idx: int = stage.BACKGROUND_ENVIRONMENTS.find(stage.background_environment)
	_bg_environment_option.select(maxi(0, environment_idx))
	if _bg_image_edit.text != stage.background_image_path:
		_bg_image_edit.text = stage.background_image_path
	var fit_idx: int = stage.BACKGROUND_IMAGE_FITS.find(stage.background_image_fit)
	_bg_image_fit_option.select(maxi(0, fit_idx))
	_update_background_sections()
	sync_interface()
	sync_stream()
	_tags_check.button_pressed = stage.show_tags
	_tag_scale_slider.value = stage.tag_scale
	_tag_scale_label.text = "%d%%" % int(round(float(stage.tag_scale) * 100.0))
	_ouch_slider.value = stage.ouch_threshold
	_ouch_label.text = "%d px/s" % int(round(float(stage.ouch_threshold)))
	_speech_scale_slider.value = stage.speech_bubble_scale
	_speech_scale_label.text = "%.2f x" % float(stage.speech_bubble_scale)
	_speech_duration_slider.value = stage.speech_duration
	_speech_duration_label.text = "%.2f s" % float(stage.speech_duration)
	_speech_font_option.select(clampi(int(stage.speech_font_index), 0, _speech_font_option.item_count - 1))
	_tag_font_option.select(clampi(int(stage.tag_font_index), 0, _tag_font_option.item_count - 1))
	_loading = false
	if _selected >= 0 and _selected < stage.characters.size() and _selected < _list.item_count:
		var nm2 := str(stage.characters[_selected]["name"])
		var shown := nm2 if nm2 != "" else "(unnamed)"
		if _list.get_item_text(_selected) != shown:
			_list.set_item_text(_selected, shown)
	_refresh_character_cosmetic_options()
	_load_editor()
	_refresh_selected_line()
	_refresh_cosmetic_labels()
	_load_cosmetic_details()


func _refresh_selected_line() -> void:
	if _lines_list == null or _selected_line < 0 or _selected_line >= stage.speech_lines.size():
		return
	var text := str(stage.speech_lines[_selected_line])
	var shown := text if text.strip_edges() != "" else "(empty)"
	if _selected_line < _lines_list.item_count and _lines_list.get_item_text(_selected_line) != shown:
		_lines_list.set_item_text(_selected_line, shown)
	if _line_edit != null and not _line_edit.has_focus() and _line_edit.text != text:
		_line_edit.text = text


func _refresh_cosmetic_labels() -> void:
	if stage == null or _hat_list == null or _accessory_list == null:
		return
	_refresh_cosmetic_list_labels(_hat_list, stage.cosmetic_entries("hat"))
	_refresh_cosmetic_list_labels(_accessory_list, stage.cosmetic_entries("accessory"))


func _refresh_cosmetic_list_labels(list: ItemList, entries: Array[Dictionary]) -> void:
	if list.item_count != entries.size():
		return
	for i in entries.size():
		var label := str(entries[i]["label"])
		if list.get_item_text(i) != label:
			list.set_item_text(i, label)


func _load_lines() -> void:
	if stage == null or _lines_list == null:
		return
	_lines_list.clear()
	for line in stage.speech_lines:
		_lines_list.add_item(line if line.strip_edges() != "" else "(empty)")
	if _selected_line >= stage.speech_lines.size():
		_selected_line = stage.speech_lines.size() - 1
	if _selected_line < 0 and stage.speech_lines.size() > 0:
		_selected_line = 0
	_loading = true
	if _selected_line >= 0:
		_lines_list.select(_selected_line)
		_line_edit.text = str(stage.speech_lines[_selected_line])
		_line_edit.editable = true
	else:
		_line_edit.text = ""
		_line_edit.editable = false
	_loading = false


func _on_tab_toggled(pressed: bool, tab: String) -> void:
	if not pressed:
		return
	_global_tab.visible = tab == "global"
	_background_tab.visible = tab == "background"
	_characters_tab.visible = tab == "characters"
	_cosmetics_tab.visible = tab == "cosmetics"
	_lines_tab.visible = tab == "speaking"
	_interface_tab.visible = tab == "interface"
	_stream_tab.visible = tab == "stream"
	_import_export_tab.visible = tab == "import_export"
	if tab == "characters":
		_queue_character_list_height_update()
	elif tab == "cosmetics":
		_sync_cosmetics()
	if tab == "speaking":
		_load_lines()
	elif tab == "import_export":
		_refresh_export_files()
	elif tab == "stream":
		sync_stream()
	elif tab == "characters" and _char_import_export_panel.visible:
		_refresh_character_files()


func _queue_character_list_height_update() -> void:
	_deferred_character_list_height_update()


func _deferred_character_list_height_update() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_update_character_list_height()


func _update_character_list_height() -> void:
	if _list == null or _characters_tab == null or _status == null:
		return
	if not _characters_tab.visible:
		return
	var panel_y := get_global_rect().position.y
	var list_top := _characters_tab.get_global_rect().position.y - panel_y
	var footer_top := _status.get_global_rect().position.y - panel_y
	var available := footer_top - list_top - 10.0
	# Add/Remove row + two VBox separations + square preview under the list.
	var height := maxf(60.0, available - 32.0 - 14.0 - 160.0)
	_list.custom_minimum_size.y = height


func _refresh_character_preview() -> void:
	if _character_preview != null:
		_character_preview.queue_redraw()


func _refresh_character_cosmetic_options() -> void:
	if stage == null:
		return
	if _hat_option != null:
		_sync_option_labels(_hat_option, stage.hat_labels())
	if _accessory_option != null:
		_sync_option_labels(_accessory_option, stage.accessory_labels())


func _sync_option_labels(option: OptionButton, labels: Array[String]) -> void:
	if option == null:
		return
	if option.item_count != labels.size():
		option.clear()
		for label in labels:
			option.add_item(label)
		return
	for i in labels.size():
		if option.get_item_text(i) != labels[i]:
			option.set_item_text(i, labels[i])


func _rebuild_cosmetic_list(list: ItemList, entries: Array[Dictionary], selected_id: String, select_it: bool = true) -> String:
	list.clear()
	var selected_idx := -1
	var found := false
	for i in entries.size():
		var entry: Dictionary = entries[i]
		list.add_item(str(entry["label"]))
		list.set_item_metadata(i, str(entry["id"]))
		if str(entry["id"]) == selected_id:
			selected_idx = i
			found = true
	if not found:
		selected_idx = 0 if entries.size() > 0 else -1
		selected_id = str(entries[0]["id"]) if entries.size() > 0 else ""
	if select_it and selected_idx >= 0:
		list.select(selected_idx)
	else:
		list.deselect_all()
	return selected_id


func _sync_cosmetics() -> void:
	if stage == null or _hat_list == null:
		return
	var was_loading := _cosmetic_loading
	_cosmetic_loading = true
	_selected_hat_cosmetic = _rebuild_cosmetic_list(_hat_list, stage.cosmetic_entries("hat"), _selected_hat_cosmetic, _active_cosmetic == "hat")
	_selected_accessory_cosmetic = _rebuild_cosmetic_list(_accessory_list, stage.cosmetic_entries("accessory"), _selected_accessory_cosmetic, _active_cosmetic == "accessory")
	_load_cosmetic_details()
	_cosmetic_loading = was_loading


func _load_cosmetic_details() -> void:
	if stage == null or _cosmetic_preview == null:
		return
	_remove_hat_btn.disabled = _active_cosmetic != "hat" or not stage.is_custom_cosmetic("hat", _selected_hat_cosmetic)
	_remove_accessory_btn.disabled = _active_cosmetic != "accessory" or not stage.is_custom_cosmetic("accessory", _selected_accessory_cosmetic)
	_cosmetic_settings_heading.text = "Hat settings" if _active_cosmetic == "hat" else "Accessory settings"
	var selected_id := _selected_hat_cosmetic if _active_cosmetic == "hat" else _selected_accessory_cosmetic
	var entry: Dictionary = stage.cosmetic_entry(_active_cosmetic, selected_id)
	if entry.is_empty():
		_cosmetic_preview.set_texture(null)
		_cosmetic_type_label.text = ""
		_cosmetic_name_edit.text = ""
		_cosmetic_name_edit.editable = false
		_cosmetic_path_row.visible = false
		return
	var builtin := bool(entry.get("builtin", false))
	_cosmetic_type_label.text = "Built-in" if builtin else "Custom image"
	_cosmetic_name_edit.editable = not builtin
	if not _cosmetic_name_edit.has_focus():
		_cosmetic_name_edit.text = str(entry.get("label", ""))
	_cosmetic_path_row.visible = not builtin
	if not builtin and not _cosmetic_path_edit.has_focus():
		_cosmetic_path_edit.text = str(entry.get("path", ""))
	_cosmetic_preview.set_texture(stage.cosmetic_preview_texture(_active_cosmetic, selected_id))


func _on_cosmetic_selected(idx: int, category: String) -> void:
	if _cosmetic_loading or stage == null:
		return
	var list: ItemList = _hat_list if category == "hat" else _accessory_list
	if idx < 0 or idx >= list.item_count:
		return
	var id := str(list.get_item_metadata(idx))
	_active_cosmetic = category
	list.select(idx)
	if category == "hat":
		_selected_hat_cosmetic = id
		_accessory_list.deselect_all()
	else:
		_selected_accessory_cosmetic = id
		_hat_list.deselect_all()
	var was_loading := _cosmetic_loading
	_cosmetic_loading = true
	_load_cosmetic_details()
	_cosmetic_loading = was_loading


func _on_cosmetic_add_pressed(category: String) -> void:
	if stage == null or _cosmetic_file_dialog == null:
		return
	_cosmetic_file_mode = "add"
	_cosmetic_file_category = category
	_cosmetic_file_id = ""
	_cosmetic_file_dialog.title = "Choose a hat image" if category == "hat" else "Choose an accessory image"
	_cosmetic_file_dialog.popup_centered()


func _on_cosmetic_path_browse() -> void:
	if stage == null or _cosmetic_file_dialog == null:
		return
	var selected_id := _selected_hat_cosmetic if _active_cosmetic == "hat" else _selected_accessory_cosmetic
	if not stage.is_custom_cosmetic(_active_cosmetic, selected_id):
		return
	_cosmetic_file_mode = "edit"
	_cosmetic_file_category = _active_cosmetic
	_cosmetic_file_id = selected_id
	_cosmetic_file_dialog.title = "Choose a hat image" if _active_cosmetic == "hat" else "Choose an accessory image"
	var item: Dictionary = stage.find_custom_cosmetic(_active_cosmetic, selected_id)
	var current := str(item.get("path", ""))
	if current != "" and FileAccess.file_exists(current):
		_cosmetic_file_dialog.current_path = current
	_cosmetic_file_dialog.popup_centered()


func _on_cosmetic_file_selected(path: String) -> void:
	if stage == null:
		return
	if _cosmetic_file_mode == "add":
		var result: Dictionary = stage.add_custom_cosmetic(_cosmetic_file_category, path)
		if bool(result.get("ok", false)):
			if _cosmetic_file_category == "hat":
				_selected_hat_cosmetic = str(result.get("id", ""))
			else:
				_selected_accessory_cosmetic = str(result.get("id", ""))
			_active_cosmetic = _cosmetic_file_category
			sync()
		_status.text = str(result.get("message", ""))
	else:
		var changed: bool = stage.set_custom_cosmetic_path(_cosmetic_file_category, _cosmetic_file_id, path)
		_status.text = "Image updated." if changed else "Could not update the image."


func _on_cosmetic_name_changed(text: String) -> void:
	if _cosmetic_loading or stage == null:
		return
	var selected_id := _selected_hat_cosmetic if _active_cosmetic == "hat" else _selected_accessory_cosmetic
	stage.rename_custom_cosmetic(_active_cosmetic, selected_id, text)


func _on_cosmetic_path_changed(text: String) -> void:
	if _cosmetic_loading or stage == null:
		return
	var selected_id := _selected_hat_cosmetic if _active_cosmetic == "hat" else _selected_accessory_cosmetic
	stage.set_custom_cosmetic_path(_active_cosmetic, selected_id, text)


func _on_cosmetic_remove_pressed(category: String) -> void:
	if stage == null:
		return
	_active_cosmetic = category
	var selected_id := _selected_hat_cosmetic if category == "hat" else _selected_accessory_cosmetic
	var result: Dictionary = stage.remove_custom_cosmetic(category, selected_id)
	if bool(result.get("ok", false)):
		if category == "hat":
			_selected_hat_cosmetic = ""
		else:
			_selected_accessory_cosmetic = ""
		sync()
	_status.text = str(result.get("message", ""))


func _on_character_tab_toggled(pressed: bool, tab: String) -> void:
	if not pressed:
		return
	_char_edit_panel.visible = tab == "edit"
	_char_import_export_panel.visible = tab == "import_export"
	if tab == "import_export":
		_refresh_character_files()


func _refresh_character_files() -> void:
	if stage == null or _character_export_file_list == null:
		return
	var current := _character_export_name_edit.text.strip_edges()
	_character_export_file_list.clear()
	for fname in stage.list_character_schema_files():
		_character_export_file_list.add_item(fname)
		if fname == current:
			_character_export_file_list.select(_character_export_file_list.item_count - 1)


func _on_character_export_file_selected(idx: int) -> void:
	if _character_export_file_list == null or idx < 0 or idx >= _character_export_file_list.item_count:
		return
	_character_export_name_edit.text = _character_export_file_list.get_item_text(idx)


func _on_character_export_file_activated(idx: int) -> void:
	_on_character_export_file_selected(idx)
	_on_character_export_load_pressed()


func _on_character_export_save_pressed() -> void:
	if stage == null:
		return
	var result: Dictionary = stage.save_character_schema(_character_export_name_edit.text, _selected)
	_status.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		_character_export_name_edit.text = str(result.get("file", _character_export_name_edit.text))
		_refresh_character_files()


func _on_character_export_load_pressed() -> void:
	if stage == null:
		return
	var result: Dictionary = stage.load_character_schema(_character_export_name_edit.text, _selected)
	if bool(result.get("ok", false)):
		sync()
	_status.text = str(result.get("message", ""))


func _on_speaking_tab_toggled(pressed: bool, tab: String) -> void:
	if not pressed:
		return
	_speaking_lines_panel.visible = tab == "lines"
	_speaking_settings_panel.visible = tab == "settings"
	if tab == "lines":
		_load_lines()


func _refresh_export_files() -> void:
	if stage == null or _export_file_list == null:
		return
	var current := _export_name_edit.text.strip_edges()
	_export_file_list.clear()
	for fname in stage.list_global_config_files():
		_export_file_list.add_item(fname)
		if fname == current:
			_export_file_list.select(_export_file_list.item_count - 1)


func _on_export_file_selected(idx: int) -> void:
	if _export_file_list == null or idx < 0 or idx >= _export_file_list.item_count:
		return
	_export_name_edit.text = _export_file_list.get_item_text(idx)


func _on_export_file_activated(idx: int) -> void:
	_on_export_file_selected(idx)
	_on_export_load_pressed()


func _on_export_save_pressed() -> void:
	if stage == null:
		return
	var result: Dictionary = stage.save_global_config(_export_name_edit.text)
	_status.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		_export_name_edit.text = str(result.get("file", _export_name_edit.text))
		_refresh_export_files()


func _on_export_load_pressed() -> void:
	if stage == null:
		return
	var result: Dictionary = stage.load_global_config(_export_name_edit.text)
	if bool(result.get("ok", false)):
		sync()
	_status.text = str(result.get("message", ""))


func _on_speech_scale_changed(v: float) -> void:
	_speech_scale_label.text = "%.2f x" % v
	if _loading or stage == null:
		return
	stage.set_speech_bubble_scale(v)


func _on_speech_duration_changed(v: float) -> void:
	_speech_duration_label.text = "%.2f s" % v
	if _loading or stage == null:
		return
	stage.set_speech_duration(v)


func _on_speech_font_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	stage.set_speech_font(idx)


func _on_tag_font_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	stage.set_tag_font(idx)


func _on_line_selected(index: int) -> void:
	_selected_line = index
	if stage == null or index < 0 or index >= stage.speech_lines.size():
		return
	_loading = true
	_line_edit.text = str(stage.speech_lines[index])
	_loading = false
	_line_edit.editable = true


func _on_line_text_changed(text: String) -> void:
	if _loading or stage == null or _selected_line < 0 or _selected_line >= stage.speech_lines.size():
		return
	stage.speech_lines[_selected_line] = text
	if _selected_line < _lines_list.item_count:
		_lines_list.set_item_text(_selected_line, text if text.strip_edges() != "" else "(empty)")
	stage.queue_save_config()


func _on_line_add() -> void:
	if stage == null:
		return
	stage.speech_lines.append("")
	stage.save_config()
	_selected_line = stage.speech_lines.size() - 1
	_load_lines()
	_line_edit.grab_focus()


func _on_line_remove() -> void:
	if stage == null or _selected_line < 0 or _selected_line >= stage.speech_lines.size():
		return
	stage.speech_lines.remove_at(_selected_line)
	stage.save_config()
	_selected_line = mini(_selected_line, stage.speech_lines.size() - 1)
	_load_lines()


func selected_index() -> int:
	return _selected


func select_character(index: int) -> void:
	if stage == null or index < 0 or index >= stage.characters.size():
		return
	_selected = index
	_list.select(index)
	_load_editor()


func refresh_from_stage() -> void:
	if stage == null:
		return
	refresh_values()


func _load_editor() -> void:
	var valid: bool = _selected >= 0 and _selected < stage.characters.size()
	_character_side.visible = valid
	_editor.visible = valid
	if _character_preview != null:
		_character_preview.set_character(_selected if valid else -1)
	if not valid:
		_status.text = ""
		return
	var c: Dictionary = stage.characters[_selected]
	_loading = true
	_set_line_text(_name_edit, str(c["name"]))
	_speed_slider.value = float(c["speed"])
	_speed_label.text = "%d%%" % int(round(float(c["speed"])))
	_jump_slider.value = float(c["jump"])
	_jump_label.text = "%d%%" % int(round(float(c["jump"])))
	_scale_slider.value = float(c["scale"])
	_scale_label.text = "%.2f x" % float(c["scale"])
	var hat_key: String = str(c.get("hat", ""))
	var hat_ids: Array[String] = stage.hat_keys()
	var hat_idx: int = hat_ids.find(hat_key)
	if hat_idx < 0:
		hat_idx = 0
	_hat_option.select(hat_idx)
	var accessory_key: String = str(c.get("accessory", ""))
	var accessory_ids: Array[String] = stage.accessory_keys()
	var accessory_idx: int = accessory_ids.find(accessory_key)
	if accessory_idx < 0:
		accessory_idx = 0
	_accessory_option.select(accessory_idx)
	_set_line_text(_sprite_edit, str(c["sprite"]))
	_set_line_text(_sprite_blink_edit, str(c.get("sprite_blink", "")))
	_sprite_blink_check.button_pressed = bool(c.get("sprite_blink_on", false))
	_set_line_text(_sprite_ouch_edit, str(c.get("sprite_ouch", "")))
	_sprite_ouch_check.button_pressed = bool(c.get("sprite_ouch_on", false))
	_set_line_text(_sprite_happy_edit, str(c.get("sprite_happy", "")))
	_sprite_happy_check.button_pressed = bool(c.get("sprite_happy_on", false))
	for key in _color_buttons:
		_color_buttons[key].color = c[key]
	_loading = false
	_update_sprite_controls()
	_refresh_preview()
	if stage != null:
		stage.sync_slime_dialog()


func _update_sprite_controls() -> void:
	var has_sprite := false
	if _selected >= 0 and _selected < stage.characters.size():
		var sprite_path := str(stage.characters[_selected]["sprite"])
		has_sprite = sprite_path != "" and stage.texture_for(sprite_path) != null
	_sprite_blink_check.disabled = not has_sprite
	_sprite_ouch_check.disabled = not has_sprite
	_sprite_happy_check.disabled = not has_sprite
	_sprite_blink_edit.editable = has_sprite
	_sprite_ouch_edit.editable = has_sprite
	_sprite_happy_edit.editable = has_sprite
	_sprite_blink_browse.disabled = not has_sprite
	_sprite_blink_clear.disabled = not has_sprite
	_sprite_ouch_browse.disabled = not has_sprite
	_sprite_ouch_clear.disabled = not has_sprite
	_sprite_happy_browse.disabled = not has_sprite
	_sprite_happy_clear.disabled = not has_sprite
	_sprite_blink_edit.modulate = Color(1, 1, 1, 1.0 if has_sprite else 0.55)
	_sprite_ouch_edit.modulate = Color(1, 1, 1, 1.0 if has_sprite else 0.55)
	_sprite_happy_edit.modulate = Color(1, 1, 1, 1.0 if has_sprite else 0.55)


func _refresh_preview() -> void:
	_attachment_section.visible = false
	_refresh_character_preview()
	_status.text = ""
	if _selected < 0 or _selected >= stage.characters.size():
		return
	var c: Dictionary = stage.characters[_selected]
	var path := str(c["sprite"])
	if path == "":
		return
	var tex: Texture2D = stage.texture_for(path)
	if tex != null:
		var hat_key: String = str(c.get("hat", ""))
		var accessory_key: String = str(c.get("accessory", ""))
		var hat_tex: Texture2D = stage._hat_texture(hat_key) if hat_key != "" else null
		var acc_tex: Texture2D = stage._accessory_texture(accessory_key) if accessory_key != "" else null
		_attachment_section.visible = true
		_attachment_selector.set_data(tex, hat_tex, acc_tex, float(c.get("hat_x", 0.5)), float(c.get("hat_y", 0.12)), float(c.get("accessory_x", 0.5)), float(c.get("accessory_y", 0.42)), float(c.get("hat_scale", 1.0)), float(c.get("accessory_scale", 1.0)), true, stage._cosmetic_draw_scale(hat_tex), stage._cosmetic_draw_scale(acc_tex))
		_loading = true
		_hat_scale_slider.value = float(c.get("hat_scale", 1.0))
		_hat_scale_label.text = "%.2f x" % float(c.get("hat_scale", 1.0))
		_accessory_scale_slider.value = float(c.get("accessory_scale", 1.0))
		_accessory_scale_label.text = "%.2f x" % float(c.get("accessory_scale", 1.0))
		_loading = false
	else:
		_status.text = "Image not found or unreadable: " + path


func _on_attachment_changed(which: String, x: float, y: float) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	var c: Dictionary = stage.characters[_selected]
	if which == "hat":
		c["hat_x"] = x
		c["hat_y"] = y
	else:
		c["accessory_x"] = x
		c["accessory_y"] = y
	stage.queue_redraw()
	_refresh_character_preview()


func _on_attachment_finished() -> void:
	if _selected < 0 or _selected >= stage.characters.size():
		return
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_hat_scale_changed(v: float) -> void:
	_hat_scale_label.text = "%.2f x" % v
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["hat_scale"] = v
	_attachment_selector.hat_scale = v
	_attachment_selector.queue_redraw()
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_accessory_scale_changed(v: float) -> void:
	_accessory_scale_label.text = "%.2f x" % v
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["accessory_scale"] = v
	_attachment_selector.accessory_scale = v
	_attachment_selector.queue_redraw()
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


# ---------------------------------------------------------------------------
# Handlers
# ---------------------------------------------------------------------------

func _on_hide() -> void:
	if embedded:
		visible = false
	elif stage != null and stage.control_window != null:
		stage.control_window.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		if stage != null and stage.control_window != null:
			stage.control_window.hide()
			get_viewport().set_input_as_handled()


func _on_select(idx: int) -> void:
	_selected = idx
	_load_editor()


func _on_add() -> void:
	_selected = stage.add_character()
	sync()


func _on_remove() -> void:
	if _selected < 0 or _selected >= stage.characters.size():
		return
	stage.remove_character(_selected)
	_selected = min(_selected, stage.characters.size() - 1)
	sync()


func _on_name_changed(text: String) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["name"] = text
	_list.set_item_text(_selected, text if text != "" else "(unnamed)")
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_speed_changed(v: float) -> void:
	_speed_label.text = "%d%%" % int(round(v))
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["speed"] = v
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_jump_changed(v: float) -> void:
	_jump_label.text = "%d%%" % int(round(v))
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["jump"] = v
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_scale_changed(v: float) -> void:
	_scale_label.text = "%.2f x" % v
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["scale"] = v
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_hat_selected(idx: int) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	var ids: Array[String] = stage.hat_keys()
	if idx < 0 or idx >= ids.size():
		return
	stage.characters[_selected]["hat"] = ids[idx]
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	_refresh_preview()
	stage.sync_slime_dialog()


func _on_accessory_selected(idx: int) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	var ids: Array[String] = stage.accessory_keys()
	if idx < 0 or idx >= ids.size():
		return
	stage.characters[_selected]["accessory"] = ids[idx]
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	_refresh_preview()
	stage.sync_slime_dialog()


func _on_tag_scale_changed(v: float) -> void:
	_tag_scale_label.text = "%d%%" % int(round(v * 100.0))
	if _loading or stage == null:
		return
	stage.set_tag_scale(v)


func _on_ouch_threshold_changed(v: float) -> void:
	_ouch_label.text = "%d px/s" % int(round(v))
	if _loading or stage == null:
		return
	stage.set_ouch_threshold(v)


func _on_sprite_path_changed(text: String) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["sprite"] = text
	_update_sprite_controls()
	_refresh_preview()
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_sprite_variant_path_changed(text: String, key: String) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected][key] = text
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_sprite_blink_toggled(pressed: bool) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["sprite_blink_on"] = pressed
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_sprite_ouch_toggled(pressed: bool) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["sprite_ouch_on"] = pressed
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_sprite_happy_toggled(pressed: bool) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected]["sprite_happy_on"] = pressed
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_browse_variant(key: String) -> void:
	if _selected < 0 or _selected >= stage.characters.size():
		return
	_browse_target = key
	var titles := {
		"sprite": "Choose a character image",
		"sprite_blink": "Choose a blink image",
		"sprite_ouch": "Choose an ouch image",
		"sprite_happy": "Choose a happy image",
	}
	_file_dialog.title = str(titles.get(key, "Choose a character image"))
	var cur := str(stage.characters[_selected].get(key, ""))
	if cur != "" and FileAccess.file_exists(cur):
		_file_dialog.current_path = cur
	_file_dialog.popup_centered()


func _on_file_selected(path: String) -> void:
	_set_sprite_variant(_browse_target, path)


func _set_sprite_variant(key: String, path: String) -> void:
	if _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected][key] = path
	_loading = true
	if key == "sprite":
		_sprite_edit.text = path
	elif key == "sprite_blink":
		_sprite_blink_edit.text = path
	elif key == "sprite_ouch":
		_sprite_ouch_edit.text = path
	elif key == "sprite_happy":
		_sprite_happy_edit.text = path
	_loading = false
	if key == "sprite":
		_update_sprite_controls()
		_refresh_preview()
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func _on_color_changed(key: String, color: Color) -> void:
	if _loading or _selected < 0 or _selected >= stage.characters.size():
		return
	stage.characters[_selected][key] = color
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
	stage.sync_slime_dialog()


func sync_interface() -> void:
	if stage == null or _stage_mode_option == null:
		return
	var mode_idx: int = stage.STAGE_VIEW_MODES.find(stage.stage_view_mode)
	_stage_mode_option.select(maxi(0, mode_idx))
	sync_window_size_fields()
	_update_interface_sections()


func sync_window_size_fields() -> void:
	if stage == null or _window_width_edit == null:
		return
	var sz: Vector2i = stage.get_window().size
	_set_line_text(_window_width_edit, str(sz.x))
	_set_line_text(_window_height_edit, str(sz.y))


func _update_interface_sections() -> void:
	if stage == null or _window_size_row == null:
		return
	_window_size_row.visible = stage.stage_view_mode == "windowed"


func sync_stream() -> void:
	if stage == null or _stream_tab == null:
		return
	var was_loading := _loading
	_loading = true
	_stream_check.button_pressed = bool(stage.stream_enabled)
	if not _stream_name_edit.has_focus():
		_stream_name_edit.text = str(stage.stream_name)
	var fps_idx: int = stage.STREAM_FPS_OPTIONS.find(int(stage.stream_fps))
	_stream_fps_option.select(maxi(0, fps_idx))
	_stream_status.text = str(stage.stream_status)
	_loading = was_loading


func _on_stream_enabled_toggled(pressed: bool) -> void:
	if _loading or stage == null:
		return
	stage.set_stream_enabled(pressed)


func _on_stream_name_submitted(_text: String) -> void:
	if _loading or stage == null:
		return
	stage.set_stream_name(_stream_name_edit.text)
	_stream_name_edit.text = str(stage.stream_name)


func _on_stream_name_focus_exited() -> void:
	if _loading or stage == null:
		return
	stage.set_stream_name(_stream_name_edit.text)
	_stream_name_edit.text = str(stage.stream_name)


func _on_stream_fps_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	if idx < 0 or idx >= stage.STREAM_FPS_OPTIONS.size():
		return
	stage.set_stream_fps(int(stage.STREAM_FPS_OPTIONS[idx]))


func _on_stage_mode_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	if idx < 0 or idx >= stage.STAGE_VIEW_MODES.size():
		return
	stage.set_stage_view_mode(stage.STAGE_VIEW_MODES[idx])
	_update_interface_sections()
	sync_window_size_fields()


func _on_window_size_apply_pressed() -> void:
	_apply_window_size_from_fields()


func _on_window_size_submitted(_text: String) -> void:
	_apply_window_size_from_fields()


func _apply_window_size_from_fields() -> void:
	if stage == null:
		return
	var w := _window_width_edit.text.strip_edges()
	var h := _window_height_edit.text.strip_edges()
	if not w.is_valid_int() or not h.is_valid_int():
		sync_window_size_fields()
		return
	stage.set_stage_window_size(Vector2i(int(w), int(h)))
	sync_window_size_fields()


func _update_background_sections() -> void:
	if stage == null or _bg_solid_section == null:
		return
	_bg_solid_section.visible = stage.background_mode == "solid"
	_bg_animated_section.visible = stage.background_mode == "animated"
	_bg_image_section.visible = stage.background_mode == "image"


func _on_bg_mode_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	if idx < 0 or idx >= stage.BACKGROUND_MODES.size():
		return
	stage.set_background_mode(stage.BACKGROUND_MODES[idx])
	_update_background_sections()


func _on_bg_environment_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	if idx < 0 or idx >= stage.BACKGROUND_ENVIRONMENTS.size():
		return
	stage.set_background_environment(stage.BACKGROUND_ENVIRONMENTS[idx])


func _on_bg_image_fit_selected(idx: int) -> void:
	if _loading or stage == null:
		return
	if idx < 0 or idx >= stage.BACKGROUND_IMAGE_FITS.size():
		return
	stage.set_background_image_fit(stage.BACKGROUND_IMAGE_FITS[idx])


func _on_bg_image_path_changed(text: String) -> void:
	if _loading or stage == null:
		return
	stage.set_background_image(text)


func _on_bg_image_browse() -> void:
	if _background_file_dialog == null:
		return
	var current := _bg_image_edit.text.strip_edges()
	if current != "" and FileAccess.file_exists(current):
		_background_file_dialog.current_path = current
	_background_file_dialog.popup_centered()


func _on_bg_image_clear() -> void:
	if _loading or stage == null:
		return
	_loading = true
	_bg_image_edit.text = ""
	_loading = false
	stage.set_background_image("")


func _on_background_file_selected(path: String) -> void:
	if stage == null:
		return
	_loading = true
	_bg_image_edit.text = path
	_loading = false
	stage.set_background_image(path)
	if stage.background_mode != "image":
		stage.set_background_mode("image")
		_bg_mode_option.select(stage.BACKGROUND_MODES.find("image"))
		_update_background_sections()


func _on_bg_option(idx: int) -> void:
	if _loading:
		return
	if idx < stage.KEY_PRESETS.size():
		stage.set_key_color(stage.KEY_PRESETS[idx])
		_loading = true
		_bg_picker.color = stage.key_color
		_loading = false


func _on_bg_picker(color: Color) -> void:
	if _loading:
		return
	stage.set_key_color(color)
	_bg_option.select(stage.KEY_PRESETS.size())


func _on_tags_toggled(pressed: bool) -> void:
	if _loading:
		return
	stage.show_tags = pressed
	stage.queue_redraw()
	_refresh_character_preview()
	stage.queue_save_config()
