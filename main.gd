extends Node2D

const CONFIG_PATH := "user://slimeparty_config.json"
const DEFAULT_GLOBAL_CONFIG_PATH := "res://saves/global/default.json"
const SAVES_ROOT := "res://saves"
const GLOBAL_SAVES_SUBDIR := "global"
const CHARACTER_SAVES_SUBDIR := "characters"
const ControlPanelScript = preload("res://control_panel.gd")
const ConductorPanelScript = preload("res://conductor_panel.gd")
const Win95Theme = preload("res://win95_theme.gd")
const TitleBarScript = preload("res://win95_titlebar.gd")
const ResizeGripScript = preload("res://resize_grip.gd")
const AttachmentSelectorScript = preload("res://attachment_selector.gd")
const AboutLogoScript = preload("res://about_logo.gd")
const SkyEnvironmentScript = preload("res://sky_environment.gd")
const SpaceEnvironmentScript = preload("res://space_environment.gd")
const StageViewScript = preload("res://stage_view.gd")

const KEY_PRESETS: Array[Color] = [
	Color(0.0, 1.0, 0.0),   # green
	Color(0.0, 0.0, 1.0),   # blue
	Color(1.0, 0.0, 1.0),   # magenta
	Color(0.0, 0.0, 0.0),   # black
]
const STAGE_VIEW_MODES: Array[String] = ["windowed", "fullscreen", "borderless_fullscreen"]
const STAGE_VIEW_MODE_LABELS: Array[String] = ["Windowed", "Full screen", "Borderless window full screen"]
const DEFAULT_STAGE_WINDOW_SIZE := Vector2i(1280, 720)
const MIN_STAGE_WINDOW_SIZE := Vector2i(640, 360)
const MAX_STAGE_WINDOW_SIZE := Vector2i(7680, 4320)
const STREAM_FPS_OPTIONS: Array[int] = [30, 60]
const DEFAULT_STREAM_NAME := "Slime Party"
const STREAM_EXTENSION_PATH := "res://addons/spectator_stream_exporter/spectator_stream_exporter.gdextension"
const TARGET_FPS := 60
const CONFIG_SAVE_DEBOUNCE := 0.2
const BACKGROUND_MODES: Array[String] = ["solid", "animated", "image"]
const BACKGROUND_MODE_LABELS: Array[String] = ["Solid color", "Animated", "Custom image"]
const BACKGROUND_ENVIRONMENTS: Array[String] = ["sky", "space"]
const BACKGROUND_ENVIRONMENT_LABELS: Array[String] = ["Sky with clouds", "Space with stars"]
const BACKGROUND_IMAGE_FITS: Array[String] = ["cover", "stretch"]
const BACKGROUND_IMAGE_FIT_LABELS: Array[String] = ["Centered fill", "Stretch"]
const NAME_POOL: Array[String] = [
	"Rin", "Mika", "Juno", "Tess", "Oli", "Wren", "Pip", "Ash",
	"Nico", "Bea", "Sol", "Kit", "Moss", "Rue", "Ivy", "Fen",
]
const SLIME_BODY_COLORS: Array[Color] = [
	Color("5bc0eb"), Color("7a8cff"), Color("b07cff"), Color("ff8fab"),
	Color("ffd166"), Color("f4a261"), Color("ff9770"), Color("64dfdf"),
	Color("a0e7e5"), Color("e0aaff"), Color("9be7ff"), Color("ffb3c6"),
]

# 16x12 pixel slime. Legend: B body, D shade, H highlight, E eye, W eye shine,
# P blush, M mouth. '.' is transparent.
const SLIME_ROWS: Array[String] = [
	".......BB.......",
	".....BBBBBB.....",
	"....BBHBBBBB....",
	"...BBHHBBBBBB...",
	"..BBBHBBBBBBBB..",
	"..BBWEBBBBWEBB..",
	".BBBEEBBBBEEBBB.",
	".BBBEEBBBBEEBBB.",
	"BBPPBBBMMBBBPPBB",
	"BBBBBBBBBBBBBBBB",
	".BBBBBBBBBBBBBB.",
	"..DDDDDDDDDDDD..",
]
const SLIME_W := 16
const SLIME_H := 12
const SLIME_PIXEL := 6.0
const GRAVITY := 1000.0
const SQUASH_TIME := 0.14
const HEAD_BOP_MIN_VY := 480.0
const HEAD_BOP_EXTRA_VY := 30.0
const BALL_POP_MIN_VY := 260.0
const BALL_POP_MAX_VY := 360.0
const BALL_RADIUS := 16.0
const BOX_WIDTH := 180.0
const BOX_HEIGHT := 60.0
const DRAG_FOLLOW := 14.0
const DRAG_RESPONSE := 22.0
const DRAG_MAX_SPEED := 1400.0
const DRAG_RELEASE_MAX := 900.0
const OUCH_TIME := 0.35
const HAPPY_TIME := 0.55
const IDLE_CHANCE := 0.28
const IDLE_TIME_MIN := 1.0
const IDLE_TIME_MAX := 1.6
const IDLE_SMILE_CHANCE := 0.55
const SPEECH_ROLL_MIN := 8.0
const SPEECH_ROLL_MAX := 20.0
const SPEECH_CHANCE := 0.05
const SLIME_CEILING_BOUNCE := 0.55
const JUMP_ALL_IMPULSE := 430.0
const SPEECH_CLICK_CHANCE := 0.10
const SPEECH_FONT_NAMES: Array[String] = ["Sporty", "ChiKareGo", "Symphony"]
const SPEECH_FONT_PATHS: Array[String] = [
	"res://fonts/Born2bSportyV2Modified.ttf",
	"res://fonts/ChiKareGo.ttf",
	"res://fonts/SymphonyoftheNightfont.ttf",
]
const HAT_OPTIONS: Array[String] = ["", "santa", "crown", "gibus"]
const HAT_LABELS: Array[String] = ["None", "Santa hat", "Golden crown", "Ghastly Gibus"]
const ACCESSORY_OPTIONS: Array[String] = ["", "sunglasses"]
const ACCESSORY_LABELS: Array[String] = ["None", "Sunglasses"]
# NOTE (Benny, 2026-12-22): built-in slime/hat/accessory pixel art still lives in
# string-array pixel maps. Custom cosmetics already use imported image files.
# A future refactor could move this built-in art to sprite assets if needed.
const SANTA_ROWS: Array[String] = [
	"............WW..",
	".........DRRWW..",
	"........DRRR....",
	".......DRRRR....",
	"......DRRRRR....",
	".....DRRRRRR....",
	"....DRRRRRRR....",
	"....WWWWWWWW....",
]
const CROWN_ROWS: Array[String] = [
	"...G...GG...G...",
	"...G...GG...G...",
	"...GGGGGGGGGG...",
	"...GGJGGGGJGG...",
	"...GGGGGGGGGG...",
	"...DDDDDDDDDD...",
]
const GIBUS_ROWS: Array[String] = [
	"...HHHHHHHH.....",
	"..HHHHHHHHHH....",
	"...DDDDDDDD.....",
	"....DDBBBBDD....",
	"....KKKKKKKK....",
	"....KKDKKKKK....",
	"....KKKKKKKK....",
	"....KKKKKKKK....",
	"....BBBBBBBB....",
	"..HHHHHHHHHHHH..",
	"..DDDDDDDDDDDD..",
]
const SUNGLASSES_ROWS: Array[String] = [
	".KKKKKKKKKKKKKK.",
	".KSKKKK..KSKKKK.",
	".KKKKKK..KKKKKK.",
	"..KKKK....KKKK..",
]
const PARTY_LIGHT_COLORS: Array[Color] = [
	Color("ff4fd8"), Color("42e8ff"), Color("ffe14d"), Color("ff8a3d"), Color("a66bff"),
]
const PARTY_CONFETTI_COLORS: Array[Color] = [
	Color("ff4fd8"), Color("42e8ff"), Color("ffe14d"), Color("ff8a3d"),
	Color("a66bff"), Color("ff5d73"), Color("ffffff"), Color("7dff8a"),
]
const PARTY_CONFETTI_MAX := 160
const PARTY_CONFETTI_RATE := 28.0
const BALL_COLORS: Array[Color] = [
	Color("ff6b6b"), Color("ffd166"), Color("4dabf7"), Color("b197fc"), Color("ff922b"),
]
const PHYSICS_LAYER_CHARACTERS := 1
const PHYSICS_LAYER_BALLS := 2
const PHYSICS_LAYER_BOXES := 4
const PHYSICS_LAYER_ALL := 7
const IMPULSE_MAX_SPEED := 1600.0
const BOX_IMPULSE_DAMPING := 3.0
const BUFF_WARNING_TIME := 10.0
const BUFF_FLASH_HZ := 3.0
const BUFF_FLASH_MIN_ALPHA := 0.2
const MAX_BUFF_SLOTS := 4
const BUFF_SUPERPOWERED := "superpowered"
const BUFF_DEFINITIONS: Dictionary = {
	"superpowered": {
		"name": "superpowered",
		"scale_multiplier": 3.0,
		"speed_multiplier": 2.0,
		"jump_multiplier": 2.0,
		"duration": 60.0,
		"outline_color": Color("ffd700"),
		"afterimages": true,
		"icon": "superpowered",
		"impulse": {
			"radius": 420.0,
			"power": 2400.0,
			"layers": PHYSICS_LAYER_ALL,
			"falloff_power": 2.0,
			"lift": 0.35,
		},
	},
}
const AFTERIMAGE_COUNT := 3
const AFTERIMAGE_EMIT_INTERVAL := 0.075
const AFTERIMAGE_LIFETIME := 0.30
const AFTERIMAGE_START_ALPHA := 0.85
const AFTERIMAGE_FADE_POWER := 3.0
const AFTERIMAGE_GOLD_MIX_RATE := 2.0
const AFTERIMAGE_GOLD := Color("ffd700")
const AFTERIMAGE_GOLD_STEPS := 8
const SUPERPOWERED_ICON_ROWS: Array[String] = [
	"...KKK..",
	"..KYYK..",
	"..KYWK..",
	".KYYYK..",
	"KYYYYYK.",
	"KYYYYK..",
	".KKYYK..",
	"...KYYK.",
	"..KYYK..",
	"..KKK...",
]

var rng := RandomNumberGenerator.new()
var stage_view_mode := "windowed"
var stage_window_size := DEFAULT_STAGE_WINDOW_SIZE
var _windowed_position := Vector2i(-1, -1)
var key_color := Color(0.0, 1.0, 0.0)
var background_mode := "solid"
var background_environment := "sky"
var background_image_path := ""
var background_image_fit := "cover"
var _environment = null
var _environment_id := ""
var show_tags := true
var characters: Array[Dictionary] = []
var balls: Array[Dictionary] = []
var boxes: Array[Dictionary] = []
var tag_font: Font
var tag_font_index := 0
var tag_scale := 1.0
var ouch_threshold := 350.0
var control_window: Window
var conductor_window: Window
var conductor_panel
var stage_control_panel
var stage_conductor_panel
var conductor_status := "Ready"
var _syncing_control_panels := false
var _config_save_pending := false
var _config_save_timer := 0.0
var about_dialog: PanelContainer
var welcome_dialog: PanelContainer
var party_mode_active := false
var party_time := 0.0
var visual_time := 0.0
var party_confetti: Array[Dictionary] = []
var party_confetti_acc := 0.0
var impulse_fields: Array[Dictionary] = []
var _stage_grip: Control
var stage_container: SubViewportContainer
var stage_viewport: SubViewport
var stage_view
var stream_exporter = null
var stream_enabled := true
var stream_name := DEFAULT_STREAM_NAME
var stream_fps := 60
var stream_status := "Stream off."
var stream_error_text := ""
var _stream_available := false
var _stream_restart_timer := 0.0
var control_panel
var drag_index := -1
var drag_ball_index := -1
var drag_box_index := -1
var drag_offset := Vector2.ZERO
var _textures: Dictionary = {}
var _slime_textures: Dictionary = {}
var _hat_textures: Dictionary = {}
var _accessory_textures: Dictionary = {}
var _afterimage_textures: Dictionary = {}
var _silhouette_textures: Dictionary = {}
var _buff_icon_textures: Dictionary = {}
var custom_hats: Array[Dictionary] = []
var custom_accessories: Array[Dictionary] = []
var overlay_events: Array[Dictionary] = []
var announce_queue: Array[Dictionary] = []
var speech_lines: Array[String] = []
var speech_font: FontFile
var speech_font_index := 0
var speech_bubble_scale := 1.0
var speech_duration := 3.0
var menu_layer: CanvasLayer
var context_menu: PanelContainer
var _menu_box: VBoxContainer
var _menu_pos := Vector2.ZERO
var _menu_kind := ""
var _menu_index := -1
var exit_hover := false
var ball_dialog: PanelContainer
var _dialog_ball_index := -1
var _dialog_loading := false
var _dialog_scale_slider: HSlider
var _dialog_scale_label: Label
var _dialog_gravity_slider: HSlider
var _dialog_gravity_label: Label
var _dialog_bounce_slider: HSlider
var _dialog_bounce_label: Label
var _dialog_friction_slider: HSlider
var _dialog_friction_label: Label
var box_dialog: PanelContainer
var _box_dialog_index := -1
var _box_dialog_loading := false
var _box_w_slider: HSlider
var _box_w_label: Label
var _box_h_slider: HSlider
var _box_h_label: Label
var slime_dialog: PanelContainer
var _slime_dialog_index := -1
var _slime_dialog_loading := false
var _slime_dialog_suppress_sync := false
var _slime_name_edit: LineEdit
var _slime_speed_slider: HSlider
var _slime_speed_label: Label
var _slime_jump_slider: HSlider
var _slime_jump_label: Label
var _slime_scale_slider: HSlider
var _slime_scale_label: Label
var _slime_hat_option: OptionButton
var _slime_accessory_option: OptionButton
var _slime_attachment_selector
var _slime_attachment_section: VBoxContainer
var _slime_hat_scale_slider: HSlider
var _slime_hat_scale_label: Label
var _slime_accessory_scale_slider: HSlider
var _slime_accessory_scale_label: Label
var _slime_sprite_edit: LineEdit
var _slime_sprite_blink_edit: LineEdit
var _slime_sprite_ouch_edit: LineEdit
var _slime_sprite_blink_check: CheckBox
var _slime_sprite_ouch_check: CheckBox
var _slime_sprite_browse: Button
var _slime_sprite_clear: Button
var _slime_sprite_blink_browse: Button
var _slime_sprite_blink_clear: Button
var _slime_sprite_ouch_browse: Button
var _slime_sprite_ouch_clear: Button
var _slime_sprite_happy_edit: LineEdit
var _slime_sprite_happy_check: CheckBox
var _slime_sprite_happy_browse: Button
var _slime_sprite_happy_clear: Button
var _slime_body_picker: ColorPickerButton
var _slime_file_dialog: FileDialog
var _slime_file_target := "sprite"


func _ready() -> void:
	# Run the stage without vsync and cap it at 60 FPS. Godot's Wayland backend
	# otherwise suspends rendering when the window is hidden (no frame callbacks),
	# which starves the off-screen stream viewport while the stage is on another
	# workspace. The frame cap keeps the uncapped loop from burning GPU.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = TARGET_FPS
	rng.seed = 20261220
	get_window().title = "Slime Party Stage"
	get_window().borderless = true
	get_window().unresizable = true
	_windowed_position = get_window().position
	_apply_stage_view_mode()
	var loaded := _load_config()
	if not loaded:
		if not _load_default_startup_config():
			for i in 9:
				characters.append(_make_character(_stage_width()))
			save_config()
	_ensure_save_dirs()
	_apply_tag_font()
	_apply_speech_font()
	_create_control_window()
	get_window().size_changed.connect(_on_stage_window_size_changed)
	_create_conductor_window()
	_create_context_menu()
	_create_stage_view()
	_create_stream_exporter()
	_create_stage_panels()
	_create_ball_dialog()
	_create_box_dialog()
	_create_slime_dialog()
	_create_slime_file_dialog()
	_create_about_dialog()
	_create_welcome_dialog()
	_stage_grip = ResizeGripScript.new()
	_stage_grip.min_window_size = MIN_STAGE_WINDOW_SIZE
	add_child(_stage_grip)
	_stage_grip.position = Vector2(get_viewport_rect().size) - _stage_grip.size
	call_deferred("_open_welcome_dialog")


func _stage_width() -> float:
	return get_viewport_rect().size.x


func _create_control_window() -> void:
	control_window = Window.new()
	control_window.title = "Slime Party Controls (detached)"
	control_window.size = Vector2i(1100, 690)
	control_window.borderless = true
	control_window.unresizable = true
	control_window.min_size = Vector2i(640, 440)
	add_child(control_window)
	control_panel = ControlPanelScript.new()
	control_panel.stage = self
	control_window.add_child(control_panel)
	control_window.visible = false


func _create_conductor_window() -> void:
	conductor_window = Window.new()
	conductor_window.title = "Slime Party Conductor (detached)"
	conductor_window.size = Vector2i(480, 300)
	conductor_window.borderless = true
	conductor_window.unresizable = true
	conductor_window.min_size = Vector2i(360, 220)
	add_child(conductor_window)
	conductor_panel = ConductorPanelScript.new()
	conductor_panel.stage = self
	conductor_window.add_child(conductor_panel)
	conductor_window.visible = false


func set_stage_view_mode(mode: String) -> void:
	if not STAGE_VIEW_MODES.has(mode) or stage_view_mode == mode:
		return
	var win := get_window()
	if stage_view_mode == "windowed":
		stage_window_size = win.size
		_windowed_position = win.position
	stage_view_mode = mode
	_apply_stage_view_mode()
	_sync_control_interfaces()


func set_stage_window_size(new_size: Vector2i) -> void:
	var clamped := Vector2i(
		clampi(new_size.x, MIN_STAGE_WINDOW_SIZE.x, MAX_STAGE_WINDOW_SIZE.x),
		clampi(new_size.y, MIN_STAGE_WINDOW_SIZE.y, MAX_STAGE_WINDOW_SIZE.y)
	)
	stage_window_size = clamped
	if stage_view_mode == "windowed":
		_apply_stage_view_mode()
	_sync_control_interfaces()


func _apply_stage_view_mode() -> void:
	var win := get_window()
	if stage_view_mode == "fullscreen":
		win.min_size = Vector2i.ZERO
		win.max_size = Vector2i.ZERO
		win.mode = Window.MODE_FULLSCREEN
	elif stage_view_mode == "borderless_fullscreen":
		win.mode = Window.MODE_WINDOWED
		win.borderless = true
		win.unresizable = true
		var screen := win.current_screen
		var screen_pos := DisplayServer.screen_get_position(screen)
		var screen_size := DisplayServer.screen_get_size(screen)
		if screen_size.x <= 0 or screen_size.y <= 0:
			screen_size = Vector2i(1920, 1080)
		win.min_size = screen_size
		win.max_size = screen_size
		win.position = screen_pos
		win.size = screen_size
	else:
		win.mode = Window.MODE_WINDOWED
		win.borderless = true
		win.unresizable = true
		var sz := Vector2i(
			clampi(stage_window_size.x, MIN_STAGE_WINDOW_SIZE.x, MAX_STAGE_WINDOW_SIZE.x),
			clampi(stage_window_size.y, MIN_STAGE_WINDOW_SIZE.y, MAX_STAGE_WINDOW_SIZE.y)
		)
		stage_window_size = sz
		win.min_size = sz
		win.max_size = sz
		win.size = sz
		if _windowed_position.x >= 0:
			win.position = _windowed_position


func _on_stage_window_size_changed() -> void:
	if stage_container != null:
		stage_container.size = get_viewport_rect().size
	if stream_exporter != null and _stream_available and bool(stream_exporter.get("active")):
		_stream_restart_timer = 0.25
	if _stage_grip != null:
		_stage_grip.position = Vector2(get_viewport_rect().size) - _stage_grip.size
	if stage_view_mode == "windowed":
		stage_window_size = get_window().size
		_sync_control_interfaces()
	_clamp_stage_panels()


func _sync_control_panels() -> void:
	if _syncing_control_panels:
		return
	_syncing_control_panels = true
	# Embedded first, detached last: the detached panel is the precedence copy.
	if stage_control_panel != null and is_instance_valid(stage_control_panel):
		stage_control_panel.refresh_from_stage()
	if control_panel != null and is_instance_valid(control_panel):
		control_panel.refresh_from_stage()
	_syncing_control_panels = false


func _sync_control_interfaces() -> void:
	if stage_control_panel != null and is_instance_valid(stage_control_panel):
		stage_control_panel.sync_interface()
	if control_panel != null and is_instance_valid(control_panel):
		control_panel.sync_interface()


func _sync_conductor_panels() -> void:
	if stage_conductor_panel != null and is_instance_valid(stage_conductor_panel):
		stage_conductor_panel.sync()
	if conductor_panel != null and is_instance_valid(conductor_panel):
		conductor_panel.sync()


func _clamp_stage_panels() -> void:
	var vs := get_viewport_rect().size
	for panel in [stage_control_panel, stage_conductor_panel]:
		if panel == null or not panel.visible:
			continue
		panel.position.x = clampf(panel.position.x, 0.0, maxf(0.0, vs.x - panel.size.x))
		panel.position.y = clampf(panel.position.y, 0.0, maxf(0.0, vs.y - panel.size.y))


func _create_stage_panels() -> void:
	stage_control_panel = ControlPanelScript.new()
	stage_control_panel.stage = self
	stage_control_panel.embedded = true
	stage_control_panel.visible = false
	menu_layer.add_child(stage_control_panel)

	stage_conductor_panel = ConductorPanelScript.new()
	stage_conductor_panel.stage = self
	stage_conductor_panel.embedded = true
	stage_conductor_panel.visible = false
	menu_layer.add_child(stage_conductor_panel)


# ---------------------------------------------------------------------------
# Stage viewport and stream output
# ---------------------------------------------------------------------------

func _create_stage_view() -> void:
	if stage_container != null:
		return
	stage_container = SubViewportContainer.new()
	stage_container.name = "StageContainer"
	stage_container.stretch = true
	stage_container.stretch_shrink = 1
	stage_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_container.position = Vector2.ZERO
	stage_container.size = get_viewport_rect().size
	add_child(stage_container)

	stage_viewport = SubViewport.new()
	stage_viewport.name = "StageViewport"
	stage_viewport.transparent_bg = true
	stage_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	stage_viewport.disable_3d = true
	stage_viewport.handle_input_locally = false
	stage_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	stage_container.add_child(stage_viewport)

	stage_view = StageViewScript.new()
	stage_view.name = "StageView"
	stage_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_view.stage = self
	stage_viewport.add_child(stage_view)


func _create_stream_exporter() -> void:
	_stream_available = false
	if not ClassDB.class_exists("SpectatorStreamExporter") and FileAccess.file_exists(STREAM_EXTENSION_PATH):
		GDExtensionManager.load_extension(STREAM_EXTENSION_PATH)
	if not ClassDB.class_exists("SpectatorStreamExporter"):
		stream_status = "Stream output unavailable."
	else:
		var node = ClassDB.instantiate("SpectatorStreamExporter")
		if node == null:
			stream_status = "Stream output unavailable."
		else:
			stream_exporter = node
			stream_exporter.name = "StreamExporter"
			add_child(stream_exporter)
			stream_exporter.target_viewport = stage_viewport.get_path()
			stream_exporter.stream_name = stream_name
			stream_exporter.target_fps = stream_fps
			stream_exporter.stream_started.connect(_on_stream_started)
			stream_exporter.stream_stopped.connect(_on_stream_stopped)
			stream_exporter.stream_error.connect(_on_stream_error)
			_stream_available = true
	call_deferred("_apply_stream_state")


func _apply_stream_state() -> void:
	if stream_exporter == null or not _stream_available:
		if stream_status == "":
			stream_status = "Stream output unavailable."
		_sync_stream_panels()
		return
	if not stream_enabled:
		if bool(stream_exporter.get("active")):
			stream_exporter.set("active", false)
		stream_status = "Stream off."
		stream_error_text = ""
		_sync_stream_panels()
		return
	if RenderingServer.get_rendering_device() == null:
		stream_status = "Stream output needs the Mobile or Forward+ renderer."
		_sync_stream_panels()
		return
	stream_exporter.target_fps = stream_fps
	if not bool(stream_exporter.get("active")):
		stream_exporter.stream_name = stream_name
		stream_status = "Starting stream..."
		stream_error_text = ""
		stream_exporter.set("active", true)
	_sync_stream_panels()


func _apply_stream_exporter_settings() -> void:
	if stream_exporter == null or not _stream_available:
		return
	stream_exporter.target_fps = stream_fps
	if not bool(stream_exporter.get("active")):
		stream_exporter.stream_name = stream_name
	_apply_stream_state()
	if bool(stream_exporter.get("active")) and stream_error_text == "":
		stream_status = _streaming_status()
		_sync_stream_panels()


func _streaming_status() -> String:
	var live_name := stream_name
	if stream_exporter != null and _stream_available:
		live_name = str(stream_exporter.get("stream_name"))
	return "Streaming as %s (%d FPS)." % [live_name, stream_fps]


func _on_stream_started() -> void:
	stream_error_text = ""
	stream_status = _streaming_status()
	_sync_stream_panels()


func _on_stream_stopped() -> void:
	if stream_error_text != "":
		stream_status = "Stream error: %s" % stream_error_text
	elif stream_exporter != null and bool(stream_exporter.get("active")):
		_sync_stream_panels()
		return
	else:
		stream_status = "Stream off."
	_sync_stream_panels()


func _on_stream_error(message: String) -> void:
	stream_error_text = message
	stream_status = "Stream error: %s" % message
	_sync_stream_panels()


func _sync_stream_panels() -> void:
	if stage_control_panel != null and is_instance_valid(stage_control_panel) and stage_control_panel.has_method("sync_stream"):
		stage_control_panel.sync_stream()
	if control_panel != null and is_instance_valid(control_panel) and control_panel.has_method("sync_stream"):
		control_panel.sync_stream()


func set_stream_enabled(enabled: bool) -> void:
	if stream_enabled == enabled:
		return
	stream_enabled = enabled
	stream_error_text = ""
	_apply_stream_state()
	save_config()


func set_stream_name(new_name: String) -> void:
	var cleaned := new_name.strip_edges()
	if cleaned == "":
		cleaned = DEFAULT_STREAM_NAME
	if stream_name == cleaned:
		return
	stream_name = cleaned
	if stream_exporter != null and _stream_available:
		if not bool(stream_exporter.get("active")):
			stream_exporter.stream_name = stream_name
			stream_error_text = ""
		elif stream_error_text == "":
			# Renaming a live stream would recreate the PipeWire node and
			# disconnect an attached consumer (OBS). Apply the new name on the
			# next stream start instead.
			stream_status = _streaming_status()
			_sync_stream_panels()
	else:
		stream_error_text = ""
	save_config()


func set_stream_fps(fps: int) -> void:
	var next_fps := 60 if fps >= 45 else 30
	if stream_fps == next_fps:
		return
	stream_fps = next_fps
	if stream_exporter != null and _stream_available:
		stream_exporter.target_fps = stream_fps
		if bool(stream_exporter.get("active")) and stream_error_text == "":
			stream_status = _streaming_status()
			_sync_stream_panels()
	save_config()


# ---------------------------------------------------------------------------
# Character data
# ---------------------------------------------------------------------------

func _new_character_dict(width: float) -> Dictionary:
	return {
		"name": "",
		"speed": rng.randf_range(75.0, 135.0),
		"jump": rng.randf_range(75.0, 135.0),
		"scale": rng.randf_range(0.8, 1.25),
		"body": SLIME_BODY_COLORS[rng.randi() % SLIME_BODY_COLORS.size()],
		"sprite": "",
		"sprite_blink": "",
		"sprite_ouch": "",
		"sprite_happy": "",
		"sprite_blink_on": false,
		"sprite_ouch_on": false,
		"sprite_happy_on": false,
		"hat": "",
		"accessory": "",
		"hat_x": 0.5,
		"hat_y": 0.12,
		"accessory_x": 0.5,
		"accessory_y": 0.42,
		"hat_scale": 1.0,
		"accessory_scale": 1.0,
		"x": rng.randf_range(90.0, maxf(170.0, width - 90.0)),
		"dir": 1.0 if rng.randf() < 0.5 else -1.0,
		"phase": rng.randf_range(0.0, TAU),
		"y": 0.0,
		"vy": 0.0,
		"vx": 0.0,
		"hop_timer": rng.randf_range(0.1, 1.2),
		"squash": 0.0,
		"blink_timer": rng.randf_range(1.0, 5.0),
		"blink_left": 0.0,
		"ouch_left": 0.0,
		"happy_left": 0.0,
		"idle_timer": 0.0,
		"happy_delay": 0.0,
		"say_timer": rng.randf_range(SPEECH_ROLL_MIN, SPEECH_ROLL_MAX),
		"buffs": [],
		"buff_timers": {},
		"afterimages": [],
		"afterimage_timer": 0.0,
		"afterimage_anchor_x": 0.0,
		"afterimage_anchor_y": 0.0,
		"afterimage_anchor_valid": false,
	}


func _make_character(width: float) -> Dictionary:
	var c := _new_character_dict(width)
	var used := {}
	for other in characters:
		used[other["name"]] = true
	var chosen := ""
	for n in NAME_POOL:
		if not used.has(n):
			chosen = n
			break
	if chosen == "":
		chosen = "Char %d" % (characters.size() + 1)
	c["name"] = chosen
	return c


func add_character(at_x: float = -1.0) -> int:
	var c := _make_character(_stage_width())
	if at_x >= 0.0:
		c["x"] = clampf(at_x, 50.0, maxf(60.0, _stage_width() - 50.0))
	characters.append(c)
	save_config()
	queue_redraw()
	return characters.size() - 1


func remove_character(index: int) -> void:
	if index >= 0 and index < characters.size():
		if drag_index == index:
			drag_index = -1
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		elif drag_index > index:
			drag_index -= 1
		characters.remove_at(index)
		for i in range(overlay_events.size() - 1, -1, -1):
			var ev: Dictionary = overlay_events[i]
			if not ev.has("char_index"):
				continue
			var ci: int = int(ev["char_index"])
			if ci == index:
				overlay_events.remove_at(i)
			elif ci > index:
				ev["char_index"] = ci - 1
		save_config()
		queue_redraw()


func set_key_color(c: Color) -> void:
	key_color = c
	queue_redraw()
	queue_save_config()


func _normalize_background_mode(mode: String) -> String:
	if mode == "pattern":
		return "animated"
	if BACKGROUND_MODES.has(mode):
		return mode
	return "solid"


func set_background_mode(mode: String) -> void:
	var normalized := _normalize_background_mode(mode)
	if not BACKGROUND_MODES.has(normalized):
		return
	background_mode = normalized
	queue_redraw()
	save_config()


func set_background_environment(environment_name: String) -> void:
	if not BACKGROUND_ENVIRONMENTS.has(environment_name):
		return
	background_environment = environment_name
	queue_redraw()
	save_config()


func set_background_image(path: String) -> void:
	background_image_path = path
	queue_redraw()
	queue_save_config()


func set_background_image_fit(fit: String) -> void:
	if not BACKGROUND_IMAGE_FITS.has(fit):
		return
	background_image_fit = fit
	queue_redraw()
	save_config()


func _ensure_environment() -> void:
	if _environment != null and _environment_id == background_environment:
		return
	_environment_id = background_environment
	if background_environment == "space":
		_environment = SpaceEnvironmentScript.new()
	else:
		_environment = SkyEnvironmentScript.new()
	_environment.setup(self)


func notify_environment(event_name: String, data: Dictionary = {}) -> void:
	if background_mode != "animated":
		return
	_ensure_environment()
	if _environment != null:
		_environment.on_event(event_name, data)


func set_tag_scale(v: float) -> void:
	tag_scale = clampf(v, 0.5, 2.5)
	queue_redraw()
	queue_save_config()


func set_ouch_threshold(v: float) -> void:
	ouch_threshold = clampf(v, 50.0, 1200.0)
	queue_save_config()


func set_party_mode(enabled: bool) -> void:
	if party_mode_active == enabled:
		return
	party_mode_active = enabled
	if not enabled:
		party_confetti.clear()
		party_confetti_acc = 0.0
		party_time = 0.0
	conductor_status = "Party mode on." if enabled else "Party mode off."
	_sync_conductor_panels()
	queue_redraw()


func set_tag_font(index: int) -> void:
	tag_font_index = clampi(index, 0, SPEECH_FONT_PATHS.size() - 1)
	_apply_tag_font()
	save_config()


func set_speech_bubble_scale(v: float) -> void:
	speech_bubble_scale = clampf(v, 0.5, 2.0)
	queue_save_config()


func set_speech_duration(v: float) -> void:
	speech_duration = clampf(v, 1.0, 10.0)
	queue_save_config()


func set_speech_font(index: int) -> void:
	speech_font_index = clampi(index, 0, SPEECH_FONT_PATHS.size() - 1)
	_apply_speech_font()
	save_config()


func _make_pixel_font(path: String) -> FontFile:
	var f := FontFile.new()
	f.load_dynamic_font(path)
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NONE
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	return f


func _apply_tag_font() -> void:
	if SPEECH_FONT_PATHS.is_empty():
		return
	var path: String = SPEECH_FONT_PATHS[clampi(tag_font_index, 0, SPEECH_FONT_PATHS.size() - 1)]
	tag_font = _make_pixel_font(path)


func _apply_speech_font() -> void:
	if SPEECH_FONT_PATHS.is_empty():
		return
	var path: String = SPEECH_FONT_PATHS[clampi(speech_font_index, 0, SPEECH_FONT_PATHS.size() - 1)]
	speech_font = _make_pixel_font(path)


# ---------------------------------------------------------------------------
# Persistence
# ---------------------------------------------------------------------------

func _character_save_dict(c: Dictionary) -> Dictionary:
	return {
		"name": str(c["name"]),
		"speed": float(c["speed"]),
		"jump": float(c["jump"]),
		"scale": float(c["scale"]),
		"body": (c["body"] as Color).to_html(false),
		"sprite": str(c["sprite"]),
		"sprite_blink": str(c.get("sprite_blink", "")),
		"sprite_ouch": str(c.get("sprite_ouch", "")),
		"sprite_blink_on": bool(c.get("sprite_blink_on", false)),
		"sprite_ouch_on": bool(c.get("sprite_ouch_on", false)),
		"sprite_happy": str(c.get("sprite_happy", "")),
		"sprite_happy_on": bool(c.get("sprite_happy_on", false)),
		"hat": str(c.get("hat", "")),
		"accessory": str(c.get("accessory", "")),
		"hat_x": float(c.get("hat_x", 0.5)),
		"hat_y": float(c.get("hat_y", 0.12)),
		"accessory_x": float(c.get("accessory_x", 0.5)),
		"accessory_y": float(c.get("accessory_y", 0.42)),
		"hat_scale": float(c.get("hat_scale", 1.0)),
		"accessory_scale": float(c.get("accessory_scale", 1.0)),
		"x": float(c["x"]),
		"dir": float(c["dir"]),
		"phase": float(c["phase"]),
	}


func _character_from_save_dict(item: Dictionary, width: float) -> Dictionary:
	var c := _new_character_dict(width)
	c["name"] = str(item.get("name", "Char"))
	c["speed"] = clampf(float(item.get("speed", 100.0)), 20.0, 250.0)
	c["jump"] = clampf(float(item.get("jump", 100.0)), 20.0, 250.0)
	c["scale"] = clampf(float(item.get("scale", 1.0)), 0.5, 2.0)
	# body falls back to the old shirt color for older saves.
	c["body"] = Color.from_string(str(item.get("body", item.get("shirt", ""))), c["body"])
	c["sprite"] = str(item.get("sprite", ""))
	c["sprite_blink"] = str(item.get("sprite_blink", ""))
	c["sprite_ouch"] = str(item.get("sprite_ouch", ""))
	c["sprite_blink_on"] = bool(item.get("sprite_blink_on", false))
	c["sprite_ouch_on"] = bool(item.get("sprite_ouch_on", false))
	c["sprite_happy"] = str(item.get("sprite_happy", ""))
	c["sprite_happy_on"] = bool(item.get("sprite_happy_on", false))
	var hat_id := str(item.get("hat", ""))
	if hat_id != "" and not HAT_OPTIONS.has(hat_id) and find_custom_cosmetic("hat", hat_id).is_empty():
		hat_id = ""
	c["hat"] = hat_id
	var accessory_id := str(item.get("accessory", ""))
	if accessory_id != "" and not ACCESSORY_OPTIONS.has(accessory_id) and find_custom_cosmetic("accessory", accessory_id).is_empty():
		accessory_id = ""
	c["accessory"] = accessory_id
	c["hat_x"] = clampf(float(item.get("hat_x", 0.5)), 0.0, 1.0)
	c["hat_y"] = clampf(float(item.get("hat_y", 0.12)), 0.0, 1.0)
	c["accessory_x"] = clampf(float(item.get("accessory_x", 0.5)), 0.0, 1.0)
	c["accessory_y"] = clampf(float(item.get("accessory_y", 0.42)), 0.0, 1.0)
	c["hat_scale"] = clampf(float(item.get("hat_scale", 1.0)), 0.25, 3.0)
	c["accessory_scale"] = clampf(float(item.get("accessory_scale", 1.0)), 0.25, 3.0)
	c["x"] = clampf(float(item.get("x", c["x"])), 50.0, maxf(60.0, width - 50.0))
	c["dir"] = -1.0 if float(item.get("dir", 1.0)) < 0.0 else 1.0
	c["phase"] = float(item.get("phase", c["phase"]))
	return c


func queue_save_config() -> void:
	# Interactive edits (slider drags, typing, live dragging) call this. The
	# panels still mirror each other immediately, but the JSON write is
	# deferred until the edit settles.
	_config_save_pending = true
	_config_save_timer = CONFIG_SAVE_DEBOUNCE
	_sync_control_panels()


func save_config() -> void:
	_config_save_pending = false
	_config_save_timer = 0.0
	var out := {
		"version": 2,
		"key_color": key_color.to_html(false),
		"background_mode": background_mode,
		"background_environment": background_environment,
		"background_image": background_image_path,
		"background_image_fit": background_image_fit,
		"tag_scale": tag_scale,
		"show_tags": show_tags,
		"ouch_threshold": ouch_threshold,
		"speech_lines": speech_lines.duplicate(),
		"speech_bubble_scale": speech_bubble_scale,
		"speech_duration": speech_duration,
		"speech_font": speech_font_index,
		"tag_font": tag_font_index,
		"stream_enabled": stream_enabled,
		"stream_name": stream_name,
		"stream_fps": stream_fps,
		"custom_hats": custom_hats.duplicate(true),
		"custom_accessories": custom_accessories.duplicate(true),
		"characters": [],
	}
	for c in characters:
		out["characters"].append(_character_save_dict(c))
	var f := FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out, "  "))
	_sync_control_panels()


func _load_config() -> bool:
	if not FileAccess.file_exists(CONFIG_PATH):
		return false
	var f := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var width := _stage_width()
	key_color = Color.from_string(str(parsed.get("key_color", "00ff00")), Color(0.0, 1.0, 0.0))
	background_mode = _normalize_background_mode(str(parsed.get("background_mode", "solid")))
	background_environment = str(parsed.get("background_environment", parsed.get("background_pattern", "sky")))
	if not BACKGROUND_ENVIRONMENTS.has(background_environment):
		background_environment = "sky"
	background_image_path = str(parsed.get("background_image", ""))
	background_image_fit = str(parsed.get("background_image_fit", "cover"))
	if not BACKGROUND_IMAGE_FITS.has(background_image_fit):
		background_image_fit = "cover"
	tag_scale = clampf(float(parsed.get("tag_scale", parsed.get("character_scale", 1.0))), 0.5, 2.5)
	show_tags = bool(parsed.get("show_tags", true))
	ouch_threshold = clampf(float(parsed.get("ouch_threshold", 350.0)), 50.0, 1200.0)
	speech_lines.clear()
	var lines_arr = parsed.get("speech_lines", [])
	if typeof(lines_arr) == TYPE_ARRAY:
		for item in lines_arr:
			if typeof(item) == TYPE_STRING:
				speech_lines.append(str(item))
	speech_bubble_scale = clampf(float(parsed.get("speech_bubble_scale", 1.0)), 0.5, 2.0)
	speech_duration = clampf(float(parsed.get("speech_duration", 3.0)), 1.0, 10.0)
	speech_font_index = clampi(int(parsed.get("speech_font", 0)), 0, SPEECH_FONT_PATHS.size() - 1)
	tag_font_index = clampi(int(parsed.get("tag_font", 0)), 0, SPEECH_FONT_PATHS.size() - 1)
	stream_enabled = bool(parsed.get("stream_enabled", true))
	var loaded_stream_name := str(parsed.get("stream_name", DEFAULT_STREAM_NAME)).strip_edges()
	stream_name = loaded_stream_name if loaded_stream_name != "" else DEFAULT_STREAM_NAME
	stream_fps = 60 if int(parsed.get("stream_fps", 60)) >= 45 else 30
	if parsed.has("custom_hats") or parsed.has("custom_accessories"):
		_apply_custom_cosmetics(parsed)
		_invalidate_cosmetic_textures()
	characters.clear()
	overlay_events.clear()
	announce_queue.clear()
	var arr = parsed.get("characters", [])
	if typeof(arr) == TYPE_ARRAY:
		for item in arr:
			if typeof(item) == TYPE_DICTIONARY:
				characters.append(_character_from_save_dict(item, width))
	_sanitize_character_cosmetics()
	return true


func _ensure_save_dirs() -> void:
	var root_dir := ProjectSettings.globalize_path(SAVES_ROOT)
	DirAccess.make_dir_recursive_absolute(root_dir.path_join(GLOBAL_SAVES_SUBDIR))
	DirAccess.make_dir_recursive_absolute(root_dir.path_join(CHARACTER_SAVES_SUBDIR))


func global_save_dir() -> String:
	var dir := ProjectSettings.globalize_path(SAVES_ROOT).path_join(GLOBAL_SAVES_SUBDIR)
	DirAccess.make_dir_recursive_absolute(dir)
	return dir


func _save_file_name(raw_name: String) -> String:
	var file_name := raw_name.strip_edges()
	for bad in ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"]:
		file_name = file_name.replace(bad, "")
	file_name = file_name.strip_edges()
	if file_name == "":
		return ""
	if not file_name.to_lower().ends_with(".json"):
		file_name += ".json"
	return file_name


func list_global_config_files() -> Array[String]:
	var files: Array[String] = []
	var dir_path := global_save_dir()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return files
	for f in dir.get_files():
		if f.to_lower().ends_with(".json"):
			files.append(f)
	files.sort()
	return files


func character_save_dir() -> String:
	var dir := ProjectSettings.globalize_path(SAVES_ROOT).path_join(CHARACTER_SAVES_SUBDIR)
	DirAccess.make_dir_recursive_absolute(dir)
	return dir


func list_character_schema_files() -> Array[String]:
	var files: Array[String] = []
	var dir_path := character_save_dir()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return files
	for f in dir.get_files():
		if f.to_lower().ends_with(".json"):
			files.append(f)
	files.sort()
	return files


func _character_schema_data(index: int) -> Dictionary:
	var data := _character_save_dict(characters[index])
	data.erase("x")
	data.erase("dir")
	data.erase("phase")
	return data


func save_character_schema(raw_name: String, index: int) -> Dictionary:
	var file_name := _save_file_name(raw_name)
	if file_name == "":
		return {"ok": false, "message": "Enter a file name."}
	if index < 0 or index >= characters.size():
		return {"ok": false, "message": "Select a character first."}
	var path := character_save_dir().path_join(file_name)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "message": "Could not write saves/characters/%s." % file_name}
	var out := {
		"format": "slimeparty-character",
		"version": 1,
		"character": _character_schema_data(index),
	}
	f.store_string(JSON.stringify(out, "  "))
	return {"ok": true, "file": file_name, "message": "Saved saves/characters/%s." % file_name}


func load_character_schema(raw_name: String, index: int) -> Dictionary:
	var file_name := _save_file_name(raw_name)
	if file_name == "":
		return {"ok": false, "message": "Enter a file name."}
	if index < 0 or index >= characters.size():
		return {"ok": false, "message": "Select a character first."}
	var path := character_save_dir().path_join(file_name)
	if not FileAccess.file_exists(path):
		return {"ok": false, "message": "File not found: saves/characters/%s." % file_name}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "message": "Could not read saves/characters/%s." % file_name}
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "message": "Could not read a character schema from %s." % file_name}
	var data: Dictionary = parsed
	if data.has("format") and str(data["format"]) != "slimeparty-character":
		return {"ok": false, "message": "%s is not a Slime Party character schema." % file_name}
	var schema_value = data.get("character", data)
	if typeof(schema_value) != TYPE_DICTIONARY:
		return {"ok": false, "message": "%s does not contain a character schema." % file_name}
	var schema: Dictionary = schema_value
	if not schema.has("name") and not schema.has("sprite"):
		return {"ok": false, "message": "%s does not contain a character schema." % file_name}
	var old: Dictionary = characters[index]
	var c := _character_from_save_dict(schema, _stage_width())
	# A schema is reusable: keep the selected character's placement/facing.
	c["x"] = float(old.get("x", c["x"]))
	c["dir"] = float(old.get("dir", c["dir"]))
	c["phase"] = float(old.get("phase", c["phase"]))
	if drag_index == index:
		drag_index = -1
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	if slime_dialog != null and slime_dialog.visible:
		_close_slime_dialog()
	characters[index] = c
	queue_redraw()
	save_config()
	return {"ok": true, "file": file_name, "message": "Loaded saves/characters/%s." % file_name}


func _global_config_data() -> Dictionary:
	var saved_characters: Array = []
	for c in characters:
		saved_characters.append(_character_save_dict(c))
	return {
		"format": "slimeparty-global",
		"version": 2,
		"key_color": key_color.to_html(false),
		"background_mode": background_mode,
		"background_environment": background_environment,
		"background_image": background_image_path,
		"background_image_fit": background_image_fit,
		"tag_scale": tag_scale,
		"show_tags": show_tags,
		"ouch_threshold": ouch_threshold,
		"speech_lines": speech_lines.duplicate(),
		"speech_bubble_scale": speech_bubble_scale,
		"speech_duration": speech_duration,
		"speech_font": speech_font_index,
		"tag_font": tag_font_index,
		"stream_enabled": stream_enabled,
		"stream_name": stream_name,
		"stream_fps": stream_fps,
		"custom_hats": custom_hats.duplicate(true),
		"custom_accessories": custom_accessories.duplicate(true),
		"characters": saved_characters,
	}


func save_global_config(raw_name: String) -> Dictionary:
	var file_name := _save_file_name(raw_name)
	if file_name == "":
		return {"ok": false, "message": "Enter a file name."}
	var path := global_save_dir().path_join(file_name)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "message": "Could not write saves/global/%s." % file_name}
	f.store_string(JSON.stringify(_global_config_data(), "  "))
	return {"ok": true, "file": file_name, "message": "Saved saves/global/%s." % file_name}


func _apply_global_config_data(data: Dictionary) -> int:
	key_color = Color.from_string(str(data.get("key_color", key_color.to_html(false))), key_color)
	var loaded_bg_mode := _normalize_background_mode(str(data.get("background_mode", background_mode)))
	if BACKGROUND_MODES.has(loaded_bg_mode):
		background_mode = loaded_bg_mode
	var loaded_bg_environment := str(data.get("background_environment", data.get("background_pattern", background_environment)))
	if BACKGROUND_ENVIRONMENTS.has(loaded_bg_environment):
		background_environment = loaded_bg_environment
	background_image_path = str(data.get("background_image", background_image_path))
	var loaded_bg_fit := str(data.get("background_image_fit", background_image_fit))
	if BACKGROUND_IMAGE_FITS.has(loaded_bg_fit):
		background_image_fit = loaded_bg_fit
	tag_scale = clampf(float(data.get("tag_scale", tag_scale)), 0.5, 2.5)
	show_tags = bool(data.get("show_tags", show_tags))
	ouch_threshold = clampf(float(data.get("ouch_threshold", ouch_threshold)), 50.0, 1200.0)
	if data.has("speech_lines") and typeof(data["speech_lines"]) == TYPE_ARRAY:
		speech_lines.clear()
		for item in data["speech_lines"]:
			if typeof(item) == TYPE_STRING:
				speech_lines.append(str(item))
	speech_bubble_scale = clampf(float(data.get("speech_bubble_scale", speech_bubble_scale)), 0.5, 2.0)
	speech_duration = clampf(float(data.get("speech_duration", speech_duration)), 1.0, 10.0)
	speech_font_index = clampi(int(data.get("speech_font", speech_font_index)), 0, SPEECH_FONT_PATHS.size() - 1)
	tag_font_index = clampi(int(data.get("tag_font", tag_font_index)), 0, SPEECH_FONT_PATHS.size() - 1)
	stream_enabled = bool(data.get("stream_enabled", stream_enabled))
	var loaded_stream_name := str(data.get("stream_name", stream_name)).strip_edges()
	stream_name = loaded_stream_name if loaded_stream_name != "" else DEFAULT_STREAM_NAME
	stream_fps = 60 if int(data.get("stream_fps", stream_fps)) >= 45 else 30
	_apply_custom_cosmetics(data)
	_invalidate_cosmetic_textures()
	var restored_characters := -1
	if data.has("characters") and typeof(data["characters"]) == TYPE_ARRAY:
		if slime_dialog != null and slime_dialog.visible:
			_close_slime_dialog()
		if ball_dialog != null and ball_dialog.visible:
			_close_ball_dialog()
		if box_dialog != null and box_dialog.visible:
			_close_box_dialog()
		drag_index = -1
		drag_ball_index = -1
		drag_box_index = -1
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		characters.clear()
		overlay_events.clear()
		announce_queue.clear()
		var width := _stage_width()
		for item in data["characters"]:
			if typeof(item) == TYPE_DICTIONARY:
				characters.append(_character_from_save_dict(item, width))
		restored_characters = characters.size()
	_apply_tag_font()
	_apply_speech_font()
	_apply_stream_exporter_settings()
	_sanitize_character_cosmetics()
	queue_redraw()
	save_config()
	return restored_characters


func _load_default_startup_config() -> bool:
	if not FileAccess.file_exists(DEFAULT_GLOBAL_CONFIG_PATH):
		return false
	var f := FileAccess.open(DEFAULT_GLOBAL_CONFIG_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed
	if data.has("format") and str(data["format"]) != "slimeparty-global":
		return false
	_apply_global_config_data(data)
	return true


func load_global_config(raw_name: String) -> Dictionary:
	var file_name := _save_file_name(raw_name)
	if file_name == "":
		return {"ok": false, "message": "Enter a file name."}
	var path := global_save_dir().path_join(file_name)
	if not FileAccess.file_exists(path):
		return {"ok": false, "message": "File not found: saves/global/%s." % file_name}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "message": "Could not read saves/global/%s." % file_name}
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "message": "Could not read a config from %s." % file_name}
	var data: Dictionary = parsed
	if data.has("format") and str(data["format"]) != "slimeparty-global":
		return {"ok": false, "message": "%s is not a Slime Party global config." % file_name}
	var restored_characters := _apply_global_config_data(data)
	var load_message := "Loaded saves/global/%s." % file_name
	if restored_characters >= 0:
		load_message = "Loaded saves/global/%s (%d characters)." % [file_name, restored_characters]
	else:
		load_message = "Loaded saves/global/%s (global settings only; no characters in file)." % file_name
	return {"ok": true, "file": file_name, "message": load_message}


func _exit_tree() -> void:
	save_config()


# ---------------------------------------------------------------------------
# Simulation (hopping)
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	visual_time += delta
	if background_mode == "animated":
		_ensure_environment()
		if _environment != null:
			_environment.update(delta, get_viewport_rect().size)
	if drag_box_index >= 0:
		_update_box_drag_to(get_local_mouse_position())
	_update_impulse_fields(delta)
	_update_boxes(delta)
	var width := _stage_width()
	var ground_y := _ground_y()
	for i in characters.size():
		var c: Dictionary = characters[i]
		_update_character_buffs(i, c, delta)
		var half_w: float = _character_width(c) * 0.5 + 6.0
		var left := half_w
		var right := width - half_w

		c["phase"] = float(c["phase"]) + delta * 2.2

		# blink
		c["blink_left"] = maxf(0.0, float(c["blink_left"]) - delta)
		c["blink_timer"] = float(c["blink_timer"]) - delta
		if float(c["blink_timer"]) <= 0.0:
			c["blink_left"] = 0.13
			c["blink_timer"] = rng.randf_range(2.0, 5.5)

		if float(c["squash"]) > 0.0:
			c["squash"] = maxf(0.0, float(c["squash"]) - delta)
		c["ouch_left"] = maxf(0.0, float(c["ouch_left"]) - delta)
		c["happy_left"] = maxf(0.0, float(c["happy_left"]) - delta)

		c["say_timer"] = float(c["say_timer"]) - delta
		if float(c["say_timer"]) <= 0.0:
			c["say_timer"] = rng.randf_range(SPEECH_ROLL_MIN, SPEECH_ROLL_MAX)
			if rng.randf() < SPEECH_CHANCE:
				_say_random_line(i)

		if i == drag_index:
			_update_slime_drag(c, delta)
			_update_character_afterimages(c, delta)
			continue

		var support: float = _support_height_for(c)
		if float(c["y"]) > support + 0.001 or float(c["vy"]) > 0.0:
			# airborne
			var prev_y: float = float(c["y"])
			c["vy"] = float(c["vy"]) - GRAVITY * delta
			c["y"] = maxf(0.0, float(c["y"]) + float(c["vy"]) * delta)
			c["x"] = float(c["x"]) + float(c["vx"]) * delta
			if float(c["x"]) < left:
				c["x"] = left
				if float(c["vx"]) < 0.0:
					c["vx"] = -float(c["vx"])
					c["dir"] = 1.0
			elif float(c["x"]) > right:
				c["x"] = right
				if float(c["vx"]) > 0.0:
					c["vx"] = -float(c["vx"])
					c["dir"] = -1.0
			var ch: float = _character_height(c)
			# upper bound of the stage
			var max_y: float = maxf(0.0, ground_y - ch)
			if float(c["y"]) > max_y:
				c["y"] = max_y
				if float(c["vy"]) > 0.0:
					c["vy"] = -float(c["vy"]) * SLIME_CEILING_BOUNCE
			# box sides are solid
			var foot: float = _character_width(c) * 0.28
			for box in boxes:
				var box_top: float = float(box["y"]) + float(box["h"])
				var box_bottom: float = float(box["y"])
				var box_left: float = float(box["x"]) - float(box["w"]) * 0.5
				var box_right: float = float(box["x"]) + float(box["w"]) * 0.5
				# Undersides are solid too: bounce off when jumping up into a box.
				if float(c["vy"]) > 0.0 and prev_y + ch <= box_bottom + 1.0 and float(c["y"]) + ch > box_bottom and float(c["x"]) + foot > box_left and float(c["x"]) - foot < box_right:
					c["y"] = box_bottom - ch
					c["vy"] = -float(c["vy"]) * SLIME_CEILING_BOUNCE
					continue
				if prev_y >= box_top - 0.5:
					continue
				if float(c["y"]) >= box_top - 0.5:
					continue
				if float(c["y"]) + ch <= box_bottom:
					continue
				if float(c["x"]) + foot > box_left and float(c["x"]) - foot < box_right:
					if float(c["x"]) < float(box["x"]):
						c["x"] = box_left - foot
					else:
						c["x"] = box_right + foot
					c["vx"] = -float(c["vx"]) * 0.4
					if float(c["vx"]) != 0.0:
						c["dir"] = 1.0 if float(c["vx"]) > 0.0 else -1.0
					break
			var bounced := false
			if float(c["vy"]) < 0.0:
				bounced = _try_bounce_on_slime(c, prev_y)
				if not bounced:
					bounced = _try_bounce_on_ball(c, prev_y)
			var support2: float = _support_height_for(c, prev_y)
			if not bounced and float(c["vy"]) <= 0.0 and prev_y >= support2 - 1.0 and float(c["y"]) <= support2 and float(c["y"]) > support2 - 80.0:
				c["y"] = support2
				c["vy"] = 0.0
				c["vx"] = 0.0
				c["squash"] = SQUASH_TIME
				c["hop_timer"] = rng.randf_range(0.15, 0.75)
				notify_environment("character_land", {"character": c})
		else:
			c["y"] = support
			c["vy"] = 0.0
			c["vx"] = 0.0
			if float(c["idle_timer"]) > 0.0:
				c["idle_timer"] = float(c["idle_timer"]) - delta
				if float(c["happy_delay"]) > 0.0:
					c["happy_delay"] = float(c["happy_delay"]) - delta
					if float(c["happy_delay"]) <= 0.0:
						c["happy_left"] = HAPPY_TIME
				if float(c["idle_timer"]) <= 0.0:
					c["idle_timer"] = 0.0
					c["happy_delay"] = 0.0
					_start_hop(c, left, right)
			else:
				c["hop_timer"] = float(c["hop_timer"]) - delta
				if float(c["hop_timer"]) <= 0.0:
					if rng.randf() < IDLE_CHANCE:
						c["idle_timer"] = rng.randf_range(IDLE_TIME_MIN, IDLE_TIME_MAX)
						c["hop_timer"] = 0.0
						if rng.randf() < IDLE_SMILE_CHANCE:
							c["happy_delay"] = rng.randf_range(0.15, 0.35)
						else:
							c["happy_delay"] = 0.0
					else:
						_start_hop(c, left, right)
		_update_character_afterimages(c, delta)
	_update_balls(delta)
	if _stage_grip != null:
		_stage_grip.position = Vector2(get_viewport_rect().size) - _stage_grip.size
	_update_party_mode(delta)
	_update_overlays(delta)
	if _stream_restart_timer > 0.0:
		_stream_restart_timer = maxf(0.0, _stream_restart_timer - delta)
		if _stream_restart_timer == 0.0 and stream_exporter != null and _stream_available:
			if bool(stream_exporter.get("active")) and stream_error_text == "":
				if stream_exporter.has_method("resize"):
					stream_exporter.resize()
				else:
					stream_status = "Restarting stream..."
					_sync_stream_panels()
					stream_exporter.restart()
	if stage_view != null:
		stage_view.queue_redraw()
	if _config_save_pending:
		_config_save_timer = maxf(0.0, _config_save_timer - delta)
		if _config_save_timer == 0.0:
			save_config()
	queue_redraw()


func _say_random_line(index: int) -> void:
	if index < 0 or index >= characters.size():
		return
	var candidates: Array[String] = []
	for entry in speech_lines:
		if entry.strip_edges() != "":
			candidates.append(entry)
	if candidates.is_empty():
		return
	var line: String = candidates[rng.randi() % candidates.size()]
	speak(index, line, speech_duration, {"rise": 16.0, "font_size": 20, "bubble_scale": speech_bubble_scale})


func _trigger_ouch(c: Dictionary, impact: float) -> void:
	if impact >= ouch_threshold:
		c["ouch_left"] = OUCH_TIME


func _surface_height_at(x: float, half: float, max_height: float = INF) -> float:
	var surface := 0.0
	for box in boxes:
		if x + half >= float(box["x"]) - float(box["w"]) * 0.5 and x - half <= float(box["x"]) + float(box["w"]) * 0.5:
			var top: float = float(box["y"]) + float(box["h"])
			if top <= max_height + 0.5 and top > surface:
				surface = top
	return surface


func _support_height_for(c: Dictionary, max_height: float = -1.0) -> float:
	var limit: float = max_height if max_height >= 0.0 else float(c["y"])
	return _surface_height_at(float(c["x"]), _character_width(c) * 0.22, limit)


func _box_at(pos: Vector2) -> int:
	var ground_y := _ground_y()
	for i in range(boxes.size() - 1, -1, -1):
		var b: Dictionary = boxes[i]
		var left: float = float(b["x"]) - float(b["w"]) * 0.5
		var right: float = float(b["x"]) + float(b["w"]) * 0.5
		var top: float = ground_y - (float(b["y"]) + float(b["h"]))
		var bottom: float = ground_y - float(b["y"])
		if pos.x >= left and pos.x <= right and pos.y >= top and pos.y <= bottom:
			return i
	return -1


func _try_bounce_on_slime(c: Dictionary, prev_y: float) -> bool:
	var cw: float = _character_width(c)
	var cx: float = float(c["x"])
	for other in characters:
		if other == c:
			continue
		var ow: float = _character_width(other)
		if cx + cw * 0.34 < float(other["x"]) - ow * 0.34:
			continue
		if cx - cw * 0.34 > float(other["x"]) + ow * 0.34:
			continue
		var other_top: float = float(other["y"]) + _character_height(other)
		# Only count a landing from above, not a slime passing by underneath.
		if prev_y >= other_top - 1.0 and float(c["y"]) <= other_top and float(c["y"]) > other_top - 80.0:
			var bounce_impact: float = absf(float(c["vy"]))
			c["y"] = other_top
			var bounce_vy: float = maxf(absf(float(c["vy"])) * 1.1 + 150.0, HEAD_BOP_MIN_VY) + HEAD_BOP_EXTRA_VY
			c["vy"] = minf(bounce_vy, 760.0)
			c["squash"] = 0.0
			other["squash"] = maxf(float(other["squash"]), 0.10)
			_trigger_ouch(c, bounce_impact)
			_trigger_ouch(other, bounce_impact)
			return true
	return false


func _try_bounce_on_ball(c: Dictionary, prev_y: float) -> bool:
	var cx: float = float(c["x"])
	var sw: float = _character_width(c)
	for ball in balls:
		var br: float = float(ball["r"])
		var bx: float = float(ball["x"])
		if absf(cx - bx) > br + sw * 0.25:
			continue
		var ball_top: float = float(ball["y"]) + br
		if prev_y >= ball_top - 1.0 and float(c["y"]) <= ball_top and float(c["y"]) > ball_top - 80.0:
			var ball_impact: float = absf(float(c["vy"]))
			c["y"] = ball_top
			c["vy"] = rng.randf_range(BALL_POP_MIN_VY, BALL_POP_MAX_VY)
			var dir: float = 1.0 if rng.randf() < 0.5 else -1.0
			c["dir"] = dir
			c["vx"] = dir * rng.randf_range(120.0, 300.0)
			c["squash"] = 0.0
			_trigger_ouch(c, ball_impact)
			return true
	return false


func trigger_jump_all() -> void:
	for c in characters:
		c["vy"] = float(c["vy"]) + JUMP_ALL_IMPULSE
	notify_environment("jump_all", {})
	conductor_status = "Upward impulse applied."
	_sync_conductor_panels()


func trigger_test_announcement() -> void:
	announce("This is a test announcement.")
	conductor_status = "Announcement queued."
	_sync_conductor_panels()


func buff_definition(buff_id: String) -> Dictionary:
	return BUFF_DEFINITIONS.get(buff_id, {})


func character_buff_ids(c: Dictionary) -> Array:
	var ids = c.get("buffs", [])
	if typeof(ids) != TYPE_ARRAY:
		ids = []
		c["buffs"] = ids
	return ids


func character_has_buff(c: Dictionary, buff_id: String) -> bool:
	return character_buff_ids(c).has(buff_id)


func character_buff_timers(c: Dictionary) -> Dictionary:
	var timers = c.get("buff_timers", {})
	if typeof(timers) != TYPE_DICTIONARY:
		timers = {}
		c["buff_timers"] = timers
	return timers


func _update_character_buffs(index: int, c: Dictionary, delta: float) -> void:
	var timers: Dictionary = character_buff_timers(c)
	if timers.is_empty():
		return
	var expired: Array[String] = []
	for id in timers.keys():
		var left: float = float(timers[id]) - delta
		if left <= 0.0:
			expired.append(str(id))
		else:
			timers[id] = left
	for id in expired:
		remove_buff(index, id)


func _buff_multiplier(c: Dictionary, key: String) -> float:
	var mult := 1.0
	for id in character_buff_ids(c):
		var def: Dictionary = buff_definition(str(id))
		mult *= float(def.get(key, 1.0))
	return mult


func _character_scale(c: Dictionary) -> float:
	return float(c["scale"]) * _buff_multiplier(c, "scale_multiplier")


func _character_speed_multiplier(c: Dictionary) -> float:
	return _buff_multiplier(c, "speed_multiplier")


func _character_jump_multiplier(c: Dictionary) -> float:
	return _buff_multiplier(c, "jump_multiplier")


func _character_outline_color(c: Dictionary) -> Color:
	for id in character_buff_ids(c):
		var def: Dictionary = buff_definition(str(id))
		var col = def.get("outline_color", null)
		if col is Color and (col as Color).a > 0.0:
			return col
	return Color(0.0, 0.0, 0.0, 0.0)


func _character_has_afterimages(c: Dictionary) -> bool:
	for id in character_buff_ids(c):
		var def: Dictionary = buff_definition(str(id))
		if bool(def.get("afterimages", false)):
			return true
	return false


func _buff_icon_texture(buff_id: String) -> Texture2D:
	var def: Dictionary = buff_definition(buff_id)
	var icon_id := str(def.get("icon", ""))
	if icon_id == "":
		return null
	if _buff_icon_textures.has(icon_id):
		return _buff_icon_textures[icon_id]
	var rows: Array[String] = []
	match icon_id:
		"superpowered":
			rows = SUPERPOWERED_ICON_ROWS
	if rows.is_empty():
		var path_tex: Texture2D = texture_for(icon_id)
		if path_tex != null:
			_buff_icon_textures[icon_id] = path_tex
		return path_tex
	var width: int = 0
	for row in rows:
		width = maxi(width, row.length())
	var img := Image.create(width, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch := row.substr(x, 1)
			var col := Color(0.0, 0.0, 0.0, 0.0)
			match ch:
				"K":
					col = Color("2a1c00")
				"Y":
					col = Color("ffd700")
				"W":
					col = Color("fff3a0")
				_:
					continue
			img.set_pixel(x, y, col)
	var tex := ImageTexture.create_from_image(img)
	_buff_icon_textures[icon_id] = tex
	return tex


func _buff_icon_alpha(c: Dictionary, buff_id: String) -> float:
	var timers: Dictionary = character_buff_timers(c)
	if not timers.has(buff_id):
		return 1.0
	var left: float = float(timers[buff_id])
	if left > BUFF_WARNING_TIME:
		return 1.0
	var wave: float = sin(visual_time * TAU * BUFF_FLASH_HZ)
	return 1.0 if wave >= 0.0 else BUFF_FLASH_MIN_ALPHA


func spawn_impulse_field(center: Vector2, radius: float, power: float, duration: float, layers: int = PHYSICS_LAYER_ALL, opts: Dictionary = {}) -> Dictionary:
	var field := {
		"center": center,
		"radius": maxf(1.0, radius),
		"power": maxf(0.0, power),
		"duration": maxf(0.0, duration),
		"time_left": maxf(0.0, duration),
		"layers": layers,
		"follow_character": int(opts.get("follow_character", -1)),
		"source_character": int(opts.get("source_character", -1)),
		"buff_id": str(opts.get("buff_id", "")),
		"falloff_power": maxf(0.01, float(opts.get("falloff_power", 2.0))),
		"lift": maxf(0.0, float(opts.get("lift", 0.35))),
		"affect_dragged": bool(opts.get("affect_dragged", false)),
	}
	impulse_fields.append(field)
	return field


func spawn_character_impulse_field(index: int, radius: float, power: float, duration: float, layers: int = PHYSICS_LAYER_ALL, opts: Dictionary = {}) -> Dictionary:
	var merged: Dictionary = opts.duplicate()
	merged["follow_character"] = index
	merged["source_character"] = index
	return spawn_impulse_field(Vector2.ZERO, radius, power, duration, layers, merged)


func _remove_impulse_fields_for_buff(index: int, buff_id: String) -> void:
	for i in range(impulse_fields.size() - 1, -1, -1):
		var field: Dictionary = impulse_fields[i]
		if int(field.get("source_character", -1)) == index and str(field.get("buff_id", "")) == buff_id:
			impulse_fields.remove_at(i)


func _update_impulse_fields(delta: float) -> void:
	if impulse_fields.is_empty():
		return
	for fi in range(impulse_fields.size() - 1, -1, -1):
		var field: Dictionary = impulse_fields[fi]
		var time_left: float = float(field.get("time_left", 0.0))
		var expires := false
		if time_left > 0.0:
			time_left = maxf(0.0, time_left - delta)
			field["time_left"] = time_left
			expires = time_left <= 0.0
		_apply_impulse_field(field, delta)
		if expires:
			impulse_fields.remove_at(fi)


func _apply_impulse_field(field: Dictionary, delta: float) -> void:
	var center: Vector2 = field.get("center", Vector2.ZERO)
	var follow: int = int(field.get("follow_character", -1))
	if follow >= 0 and follow < characters.size():
		var src: Dictionary = characters[follow]
		center = Vector2(float(src["x"]), float(src["y"]) + _character_height(src) * 0.5)
		field["center"] = center
	var layers: int = int(field.get("layers", 0))
	var affect_dragged: bool = bool(field.get("affect_dragged", false))
	if layers & PHYSICS_LAYER_CHARACTERS:
		for i in characters.size():
			if i == int(field.get("source_character", -1)):
				continue
			if i == drag_index and not affect_dragged:
				continue
			var c: Dictionary = characters[i]
			var target_center := Vector2(float(c["x"]), float(c["y"]) + _character_height(c) * 0.5)
			_apply_impulse_to_character(c, center, target_center, field, delta)
	if layers & PHYSICS_LAYER_BALLS:
		for bi in balls.size():
			if bi == drag_ball_index and not affect_dragged:
				continue
			var ball: Dictionary = balls[bi]
			var dv: Vector2 = _impulse_delta(center, Vector2(float(ball["x"]), float(ball["y"])), field, delta)
			if dv != Vector2.ZERO:
				ball["vx"] = clampf(float(ball["vx"]) + dv.x, -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)
				ball["vy"] = clampf(float(ball["vy"]) + dv.y, -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)
	if layers & PHYSICS_LAYER_BOXES:
		for bi in boxes.size():
			if bi == drag_box_index and not affect_dragged:
				continue
			var box: Dictionary = boxes[bi]
			var dv: Vector2 = _impulse_delta(center, Vector2(float(box["x"]), float(box["y"]) + float(box["h"]) * 0.5), field, delta)
			if dv != Vector2.ZERO:
				box["vx"] = clampf(float(box.get("vx", 0.0)) + dv.x, -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)
				box["vy"] = clampf(float(box.get("vy", 0.0)) + dv.y, -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)


func _impulse_delta(center: Vector2, target: Vector2, field: Dictionary, delta: float) -> Vector2:
	var radius: float = float(field.get("radius", 0.0))
	if radius <= 0.0:
		return Vector2.ZERO
	var offset: Vector2 = target - center
	var dist: float = offset.length()
	if dist >= radius:
		return Vector2.ZERO
	var dir: Vector2
	if dist <= 0.001:
		dir = Vector2.UP if is_equal_approx(target.x, center.x) else (Vector2.RIGHT if target.x > center.x else Vector2.LEFT)
	else:
		dir = offset / dist
	var proximity: float = 1.0 - clampf(dist / radius, 0.0, 1.0)
	var strength: float = float(field.get("power", 0.0)) * pow(proximity, float(field.get("falloff_power", 2.0)))
	return dir * strength * delta


func _apply_impulse_to_character(c: Dictionary, center: Vector2, target_center: Vector2, field: Dictionary, delta: float) -> void:
	var dv: Vector2 = _impulse_delta(center, target_center, field, delta)
	if dv == Vector2.ZERO:
		return
	var support: float = _support_height_for(c)
	var grounded: bool = float(c["y"]) <= support + 0.01 and float(c["vy"]) <= 0.0
	c["vx"] = clampf(float(c["vx"]) + dv.x, -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)
	if grounded:
		var launch: float = absf(dv.x) * float(field.get("lift", 0.35))
		c["vy"] = clampf(maxf(float(c["vy"]), maxf(launch, dv.y)), -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)
	else:
		c["vy"] = clampf(float(c["vy"]) + dv.y, -IMPULSE_MAX_SPEED, IMPULSE_MAX_SPEED)


func _update_character_afterimages(c: Dictionary, delta: float) -> void:
	if not _character_has_afterimages(c):
		if not c.get("afterimages", []).is_empty():
			c["afterimages"] = []
		c["afterimage_timer"] = 0.0
		c["afterimage_anchor_valid"] = false
		return
	var trail: Array = c.get("afterimages", [])
	for ghost in trail:
		ghost["age"] = float(ghost.get("age", 0.0)) + delta
	for i in range(trail.size() - 1, -1, -1):
		if float(trail[i].get("age", 0.0)) >= AFTERIMAGE_LIFETIME:
			trail.remove_at(i)
	c["afterimages"] = trail
	c["afterimage_timer"] = float(c.get("afterimage_timer", 0.0)) - delta
	if float(c["afterimage_timer"]) > 0.0:
		return
	c["afterimage_timer"] = AFTERIMAGE_EMIT_INTERVAL
	if bool(c.get("afterimage_anchor_valid", false)):
		var dx: float = float(c["x"]) - float(c.get("afterimage_anchor_x", 0.0))
		var dy: float = float(c["y"]) - float(c.get("afterimage_anchor_y", 0.0))
		if dx * dx + dy * dy < 4.0:
			return
	trail.append({
		"x": float(c["x"]),
		"y": float(c["y"]),
		"dir": float(c["dir"]),
		"age": 0.0,
	})
	c["afterimage_anchor_x"] = float(c["x"])
	c["afterimage_anchor_y"] = float(c["y"])
	c["afterimage_anchor_valid"] = true
	while trail.size() > AFTERIMAGE_COUNT:
		trail.pop_front()
	c["afterimages"] = trail


func grant_buff(index: int, buff_id: String) -> bool:
	if index < 0 or index >= characters.size():
		return false
	var def: Dictionary = buff_definition(buff_id)
	if def.is_empty():
		return false
	var c: Dictionary = characters[index]
	var buffs: Array = character_buff_ids(c)
	if buffs.has(buff_id):
		return false
	if buffs.size() >= MAX_BUFF_SLOTS:
		return false
	buffs.append(buff_id)
	var timers: Dictionary = character_buff_timers(c)
	var duration: float = maxf(0.0, float(def.get("duration", 0.0)))
	if duration > 0.0:
		timers[buff_id] = duration
	else:
		timers.erase(buff_id)
	_spawn_buff_impulse_field(index, buff_id, def)
	# Keep the enlarged character within the stage bounds.
	var half_w: float = _character_width(c) * 0.5 + 6.0
	var right: float = _stage_width() - half_w
	if right < half_w:
		c["x"] = _stage_width() * 0.5
	else:
		c["x"] = clampf(float(c["x"]), half_w, right)
	var who := str(c.get("name", "")).strip_edges()
	if who == "":
		who = "A character"
	var message := "%s is now %s!" % [who, str(def.get("name", buff_id))]
	conductor_status = message
	announce(message)
	_sync_conductor_panels()
	queue_redraw()
	if stage_view != null:
		stage_view.queue_redraw()
	c["afterimages"] = []
	c["afterimage_timer"] = 0.0
	c["afterimage_anchor_x"] = float(c["x"])
	c["afterimage_anchor_y"] = float(c["y"])
	c["afterimage_anchor_valid"] = true
	return true


func remove_buff(index: int, buff_id: String) -> bool:
	if index < 0 or index >= characters.size():
		return false
	var c: Dictionary = characters[index]
	character_buff_timers(c).erase(buff_id)
	var buffs: Array = character_buff_ids(c)
	var at: int = buffs.find(buff_id)
	if at < 0:
		return false
	buffs.remove_at(at)
	_remove_impulse_fields_for_buff(index, buff_id)
	queue_redraw()
	if stage_view != null:
		stage_view.queue_redraw()
	return true


func _spawn_buff_impulse_field(index: int, buff_id: String, def: Dictionary) -> void:
	var impulse = def.get("impulse", null)
	if typeof(impulse) != TYPE_DICTIONARY:
		return
	var duration: float = maxf(0.0, float(def.get("duration", 0.0)))
	spawn_character_impulse_field(
		index,
		float(impulse.get("radius", 200.0)),
		float(impulse.get("power", 1000.0)),
		duration,
		int(impulse.get("layers", PHYSICS_LAYER_ALL)),
		{
			"buff_id": buff_id,
			"falloff_power": float(impulse.get("falloff_power", 2.0)),
			"lift": float(impulse.get("lift", 0.35)),
			"affect_dragged": bool(impulse.get("affect_dragged", false)),
		}
	)


func trigger_random_buff() -> void:
	if characters.is_empty():
		conductor_status = "No characters to buff."
		_sync_conductor_panels()
		return
	var candidates: Array[int] = []
	for i in characters.size():
		var c: Dictionary = characters[i]
		if character_has_buff(c, BUFF_SUPERPOWERED):
			continue
		if character_buff_ids(c).size() >= MAX_BUFF_SLOTS:
			continue
		candidates.append(i)
	if candidates.is_empty():
		conductor_status = "Everyone is already superpowered."
		_sync_conductor_panels()
		return
	var idx: int = candidates[rng.randi() % candidates.size()]
	if not grant_buff(idx, BUFF_SUPERPOWERED):
		conductor_status = "Could not apply superpowered."
		_sync_conductor_panels()


func _start_hop(c: Dictionary, left: float, right: float) -> void:
	var speed_mul: float = float(c["speed"]) / 100.0 * _character_speed_multiplier(c)
	var jump_mul: float = float(c["jump"]) / 100.0
	var dir: float = float(c["dir"])
	if rng.randf() < 0.38:
		dir = -dir
	if float(c["x"]) < left + 90.0:
		dir = 1.0
	elif float(c["x"]) > right - 90.0:
		dir = -1.0
	c["dir"] = dir
	c["vx"] = dir * rng.randf_range(55.0, 125.0) * speed_mul * rng.randf_range(0.55, 1.25)
	c["vy"] = rng.randf_range(340.0, 520.0) * sqrt(jump_mul) * rng.randf_range(0.85, 1.15) * _character_jump_multiplier(c)
	c["y"] = _support_height_for(c) + 0.01
	c["hop_timer"] = 0.0
	notify_environment("character_jump", {"character": c})


# ---------------------------------------------------------------------------
# Mouse dragging
# ---------------------------------------------------------------------------

func _ground_y() -> float:
	return get_viewport_rect().size.y - 26.0


func _slime_at(pos: Vector2) -> int:
	var ground_y := _ground_y()
	var order: Array[int] = []
	for i in characters.size():
		order.append(i)
	order.sort_custom(func(a, b): return _character_scale(characters[a]) < _character_scale(characters[b]))
	for k in range(order.size() - 1, -1, -1):
		var i: int = order[k]
		var c: Dictionary = characters[i]
		var w := _character_width(c)
		var h := _character_height(c)
		var bottom := ground_y - float(c["y"])
		if pos.x >= float(c["x"]) - w * 0.5 and pos.x <= float(c["x"]) + w * 0.5 and pos.y >= bottom - h and pos.y <= bottom:
			return i
	return -1


func _begin_drag(pos: Vector2) -> bool:
	var idx := _slime_at(pos)
	if idx < 0:
		return false
	drag_index = idx
	var c: Dictionary = characters[idx]
	var ground_y := _ground_y()
	drag_offset = Vector2(float(c["x"]) - pos.x, (ground_y - float(c["y"])) - pos.y)
	c["vx"] = 0.0
	c["vy"] = 0.0
	c["squash"] = 0.0
	c["ouch_left"] = OUCH_TIME
	if rng.randf() < SPEECH_CLICK_CHANCE:
		_say_random_line(idx)
	Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	return true


func _update_slime_drag(c: Dictionary, delta: float) -> void:
	c["ouch_left"] = OUCH_TIME
	var ground_y := _ground_y()
	var width := _stage_width()
	var half_w: float = _character_width(c) * 0.5 + 6.0
	var ch: float = _character_height(c)
	var left := half_w
	var right := width - half_w
	var mouse := get_local_mouse_position()
	var target_x: float = clampf(mouse.x + drag_offset.x, left, maxf(left, right))
	var target_y: float = clampf(ground_y - (mouse.y + drag_offset.y), 0.0, maxf(0.0, ground_y - ch))
	var desired_vx: float = clampf((target_x - float(c["x"])) * DRAG_FOLLOW, -DRAG_MAX_SPEED, DRAG_MAX_SPEED)
	var desired_vy: float = clampf((target_y - float(c["y"])) * DRAG_FOLLOW, -DRAG_MAX_SPEED, DRAG_MAX_SPEED)
	var rate: float = 1.0 - exp(-DRAG_RESPONSE * delta)
	c["vx"] = lerpf(float(c["vx"]), desired_vx, rate)
	c["vy"] = lerpf(float(c["vy"]), desired_vy, rate)
	c["squash"] = 0.0
	var prev_x: float = float(c["x"])
	var prev_y: float = float(c["y"])
	c["x"] = float(c["x"]) + float(c["vx"]) * delta
	c["y"] = float(c["y"]) + float(c["vy"]) * delta
	if float(c["x"]) < left:
		c["x"] = left
		if float(c["vx"]) < 0.0:
			c["vx"] = 0.0
	elif float(c["x"]) > right:
		c["x"] = right
		if float(c["vx"]) > 0.0:
			c["vx"] = 0.0
	var foot: float = _character_width(c) * 0.28
	for box in boxes:
		var box_top: float = float(box["y"]) + float(box["h"])
		var box_bottom: float = float(box["y"])
		var box_left: float = float(box["x"]) - float(box["w"]) * 0.5
		var box_right: float = float(box["x"]) + float(box["w"]) * 0.5
		var over_x: bool = float(c["x"]) + foot > box_left and float(c["x"]) - foot < box_right
		if over_x and float(c["vy"]) <= 0.0 and prev_y >= box_top - 1.0 and float(c["y"]) <= box_top and float(c["y"]) > box_top - 80.0:
			c["y"] = box_top
			if float(c["vy"]) < 0.0:
				c["vy"] = 0.0
			continue
		if over_x and float(c["vy"]) > 0.0 and prev_y + ch <= box_bottom + 1.0 and float(c["y"]) + ch > box_bottom:
			c["y"] = box_bottom - ch
			c["vy"] = 0.0
			continue
		var vertical_overlap: bool = float(c["y"]) < box_top - 0.5 and float(c["y"]) + ch > box_bottom
		if not vertical_overlap:
			continue
		if prev_x <= box_left - foot and float(c["x"]) > box_left - foot:
			c["x"] = box_left - foot
			if float(c["vx"]) > 0.0:
				c["vx"] = 0.0
		elif prev_x >= box_right + foot and float(c["x"]) < box_right + foot:
			c["x"] = box_right + foot
			if float(c["vx"]) < 0.0:
				c["vx"] = 0.0
		elif float(c["x"]) + foot > box_left and float(c["x"]) - foot < box_right:
			if float(c["x"]) < float(box["x"]):
				c["x"] = box_left - foot
			else:
				c["x"] = box_right + foot
			c["vx"] = 0.0
	if float(c["y"]) < 0.0:
		c["y"] = 0.0
		if float(c["vy"]) < 0.0:
			c["vy"] = 0.0
	if absf(float(c["vx"])) > 1.0:
		c["dir"] = 1.0 if float(c["vx"]) > 0.0 else -1.0


func _end_drag() -> void:
	if drag_index >= 0 and drag_index < characters.size():
		var c: Dictionary = characters[drag_index]
		c["vx"] = clampf(float(c["vx"]), -DRAG_RELEASE_MAX, DRAG_RELEASE_MAX)
		c["vy"] = clampf(float(c["vy"]), -DRAG_RELEASE_MAX, DRAG_RELEASE_MAX)
		c["hop_timer"] = rng.randf_range(0.25, 0.8)
	drag_index = -1
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _begin_box_drag(pos: Vector2) -> bool:
	var idx := _box_at(pos)
	if idx < 0:
		return false
	drag_box_index = idx
	var b: Dictionary = boxes[idx]
	b["vx"] = 0.0
	b["vy"] = 0.0
	var ground_y := _ground_y()
	drag_offset = Vector2(float(b["x"]) - pos.x, (ground_y - (float(b["y"]) + float(b["h"]) * 0.5)) - pos.y)
	Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	return true


func _update_box_drag_to(pos: Vector2) -> void:
	if drag_box_index < 0 or drag_box_index >= boxes.size():
		return
	var b: Dictionary = boxes[drag_box_index]
	var w: float = float(b["w"])
	var h: float = float(b["h"])
	var width := _stage_width()
	var ground_y := _ground_y()
	var target_x: float = pos.x + drag_offset.x
	var target_center_y: float = pos.y + drag_offset.y
	b["x"] = clampf(target_x, w * 0.5, maxf(w * 0.5, width - w * 0.5))
	var center_alt: float = ground_y - target_center_y
	b["y"] = clampf(center_alt - h * 0.5, 0.0, maxf(0.0, ground_y - h))


func _end_box_drag() -> void:
	drag_box_index = -1
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _begin_ball_drag(pos: Vector2) -> bool:
	var idx := _ball_at(pos)
	if idx < 0:
		return false
	drag_ball_index = idx
	var b: Dictionary = balls[idx]
	var ground_y := _ground_y()
	drag_offset = Vector2(float(b["x"]) - pos.x, (ground_y - float(b["y"])) - pos.y)
	b["vx"] = 0.0
	b["vy"] = 0.0
	Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	return true


func _end_ball_drag() -> void:
	if drag_ball_index >= 0 and drag_ball_index < balls.size():
		var b: Dictionary = balls[drag_ball_index]
		b["vx"] = clampf(float(b["vx"]), -DRAG_RELEASE_MAX, DRAG_RELEASE_MAX)
		b["vy"] = clampf(float(b["vy"]), -DRAG_RELEASE_MAX, DRAG_RELEASE_MAX)
	drag_ball_index = -1
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _unhandled_input(event: InputEvent) -> void:
	if welcome_dialog != null and welcome_dialog.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_F1:
				_close_welcome_dialog()
				_on_menu_open_controls()
			elif event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_close_welcome_dialog()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton and event.pressed:
			var outside: bool = not welcome_dialog.get_global_rect().has_point(event.position)
			if outside:
				_close_welcome_dialog()
				if event.button_index == MOUSE_BUTTON_RIGHT:
					_open_context_menu(event.position)
			get_viewport().set_input_as_handled()
			return
	if about_dialog != null and about_dialog.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_close_about_dialog()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton and event.pressed:
			if not about_dialog.get_global_rect().has_point(event.position):
				_close_about_dialog()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				_open_context_menu(event.position)
				get_viewport().set_input_as_handled()
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if context_menu != null and context_menu.visible:
					_close_context_menu()
					get_viewport().set_input_as_handled()
					return
				if _begin_ball_drag(event.position):
					get_viewport().set_input_as_handled()
				elif _begin_drag(event.position):
					get_viewport().set_input_as_handled()
				elif _begin_box_drag(event.position):
					get_viewport().set_input_as_handled()
			elif drag_index >= 0:
				_end_drag()
				get_viewport().set_input_as_handled()
			elif drag_ball_index >= 0:
				_end_ball_drag()
				get_viewport().set_input_as_handled()
			elif drag_box_index >= 0:
				_end_box_drag()
				get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseMotion:
		if _stage_grip != null and Rect2(_stage_grip.position, _stage_grip.size).has_point(event.position):
			Input.set_default_cursor_shape(Input.CURSOR_FDIAGSIZE)
		elif drag_index < 0:
			var shape := Input.CURSOR_POINTING_HAND if (_ball_at(event.position) >= 0 or _slime_at(event.position) >= 0 or _box_at(event.position) >= 0) else Input.CURSOR_ARROW
			Input.set_default_cursor_shape(shape)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1, KEY_KP_1:
				set_background_mode("solid")
				set_key_color(KEY_PRESETS[0])
			KEY_2, KEY_KP_2:
				set_background_mode("solid")
				set_key_color(KEY_PRESETS[1])
			KEY_3, KEY_KP_3:
				set_background_mode("solid")
				set_key_color(KEY_PRESETS[2])
			KEY_4, KEY_KP_4:
				set_background_mode("solid")
				set_key_color(KEY_PRESETS[3])
			KEY_T:
				show_tags = not show_tags
				save_config()
			KEY_C:
				add_character()
			KEY_X:
				if characters.size() > 1:
					remove_character(characters.size() - 1)
			KEY_F1:
				if control_window != null:
					control_window.visible = not control_window.visible
			KEY_ESCAPE:
				if context_menu != null and context_menu.visible:
					_close_context_menu()
				elif ball_dialog != null and ball_dialog.visible:
					_close_ball_dialog()
				elif box_dialog != null and box_dialog.visible:
					_close_box_dialog()
				elif slime_dialog != null and slime_dialog.visible:
					_close_slime_dialog()
				elif stage_conductor_panel != null and stage_conductor_panel.visible:
					stage_conductor_panel.visible = false
				elif stage_control_panel != null and stage_control_panel.visible:
					stage_control_panel.visible = false
				else:
					get_tree().quit()
			_:
				return
		_close_context_menu()
		_sync_control_panels()
		queue_redraw()


# ---------------------------------------------------------------------------
# Context menu
# ---------------------------------------------------------------------------

func _create_context_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 20
	add_child(menu_layer)
	context_menu = PanelContainer.new()
	context_menu.theme = Win95Theme.build_theme()
	context_menu.add_theme_stylebox_override("panel", Win95Theme.raised_box(3, 3, 3, 3))
	context_menu.visible = false
	menu_layer.add_child(context_menu)
	_menu_box = VBoxContainer.new()
	_menu_box.add_theme_constant_override("separation", 0)
	context_menu.add_child(_menu_box)
	context_menu.custom_minimum_size.x = 230


func _menu_item(text: String, callback: Callable, disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = disabled
	b.add_theme_stylebox_override("normal", Win95Theme.empty_box(10, 4, 10, 4))
	b.add_theme_stylebox_override("hover", Win95Theme.flat_box(Color("000080"), 10, 4, 10, 4))
	b.add_theme_stylebox_override("pressed", Win95Theme.flat_box(Color("000080"), 10, 4, 10, 4))
	b.add_theme_stylebox_override("disabled", Win95Theme.empty_box(10, 4, 10, 4))
	b.add_theme_stylebox_override("focus", Win95Theme.empty_box())
	b.add_theme_color_override("font_color", Color("000000"))
	b.add_theme_color_override("font_hover_color", Color("ffffff"))
	b.add_theme_color_override("font_pressed_color", Color("ffffff"))
	b.add_theme_color_override("font_hover_pressed_color", Color("ffffff"))
	b.add_theme_color_override("font_focus_color", Color("000000"))
	b.add_theme_color_override("font_disabled_color", Color("808080"))
	if callback.is_valid():
		b.pressed.connect(callback)
	return b


func _ball_at(pos: Vector2) -> int:
	var ground_y := _ground_y()
	for i in range(balls.size() - 1, -1, -1):
		var b: Dictionary = balls[i]
		var center := Vector2(float(b["x"]), ground_y - float(b["y"]))
		if center.distance_squared_to(pos) <= float(b["r"]) * float(b["r"]):
			return i
	return -1


func _open_context_menu(pos: Vector2) -> void:
	_close_ball_dialog()
	_close_box_dialog()
	_close_slime_dialog()
	exit_hover = false
	_menu_pos = pos
	var ball_idx := _ball_at(pos)
	if ball_idx >= 0:
		_menu_kind = "ball"
		_menu_index = ball_idx
	else:
		var slime_idx := _slime_at(pos)
		if slime_idx >= 0:
			_menu_kind = "slime"
			_menu_index = slime_idx
		else:
			var box_idx := _box_at(pos)
			if box_idx >= 0:
				_menu_kind = "box"
				_menu_index = box_idx
			else:
				_menu_kind = "background"
				_menu_index = -1
	for child in _menu_box.get_children():
		_menu_box.remove_child(child)
		child.queue_free()
	match _menu_kind:
		"ball":
			_menu_box.add_child(_menu_item("Delete ball", _on_menu_delete_ball))
			_menu_box.add_child(_menu_item("Ball settings...", _on_menu_ball_settings))
		"slime":
			var nm := str(characters[_menu_index]["name"])
			_menu_box.add_child(_menu_item("Slime: %s" % nm, Callable(), true))
			_menu_box.add_child(_menu_item("Slime settings...", _on_menu_slime_settings))
		"box":
			_menu_box.add_child(_menu_item("Delete box", _on_menu_delete_box))
			_menu_box.add_child(_menu_item("Box settings...", _on_menu_box_settings))
		_:
			_menu_box.add_child(_menu_item("Open control panel", _on_menu_open_stage_controls))
			_menu_box.add_child(_menu_item("Open conductor", _on_menu_open_stage_conductor))
			_menu_box.add_child(_menu_item("Open control panel (detached)", _on_menu_open_controls))
			_menu_box.add_child(_menu_item("Open conductor (detached)", _on_menu_open_conductor))
			_menu_box.add_child(_menu_item("Spawn slime", _on_menu_spawn_slime))
			_menu_box.add_child(_menu_item("Spawn ball", _on_menu_spawn_ball))
			_menu_box.add_child(_menu_item("Spawn box", _on_menu_spawn_box))
			_menu_box.add_child(_menu_item("About", _on_menu_about))
			var exit_item := _menu_item("Exit", _on_menu_exit)
			exit_item.mouse_entered.connect(func(): exit_hover = true)
			exit_item.mouse_exited.connect(func(): exit_hover = false)
			_menu_box.add_child(exit_item)
	context_menu.visible = true
	context_menu.move_to_front()
	context_menu.size = context_menu.get_combined_minimum_size()
	var vs := get_viewport_rect().size
	var msize := context_menu.size
	context_menu.position = Vector2(
		clampf(pos.x, 4.0, maxf(4.0, vs.x - msize.x - 4.0)),
		clampf(pos.y, 4.0, maxf(4.0, vs.y - msize.y - 4.0))
	)


func _close_context_menu() -> void:
	exit_hover = false
	if context_menu != null:
		context_menu.visible = false


func _on_menu_open_stage_controls() -> void:
	_close_context_menu()
	_show_stage_panel(stage_control_panel, Vector2i(1100, 690))


func _on_menu_open_stage_conductor() -> void:
	_close_context_menu()
	_show_stage_panel(stage_conductor_panel, Vector2i(480, 300))


func _show_stage_panel(panel: Control, default_size: Vector2i) -> void:
	if panel == null:
		return
	panel.visible = true
	var vs := get_viewport_rect().size
	if not panel.has_meta("placed"):
		panel.set_meta("placed", true)
		var w: int = mini(default_size.x, maxi(320, int(vs.x) - 40))
		var h: int = mini(default_size.y, maxi(240, int(vs.y) - 40))
		panel.size = Vector2(w, h)
		panel.position = Vector2(
			maxf(0.0, (vs.x - panel.size.x) * 0.5),
			maxf(0.0, (vs.y - panel.size.y) * 0.5)
		)
	if panel == stage_control_panel and stage_control_panel != null:
		stage_control_panel.sync()
	elif panel == stage_conductor_panel and stage_conductor_panel != null:
		stage_conductor_panel.sync()


func _on_menu_open_controls() -> void:
	_close_context_menu()
	if control_window != null:
		control_window.show()
	_sync_control_panels()


func _on_menu_open_conductor() -> void:
	_close_context_menu()
	if conductor_window != null:
		conductor_window.show()
	_sync_conductor_panels()


func _on_menu_about() -> void:
	_close_context_menu()
	_open_about_dialog()


func _on_menu_exit() -> void:
	_close_context_menu()
	get_tree().quit()


func _on_menu_spawn_ball() -> void:
	_close_context_menu()
	spawn_ball(_menu_pos)


func _on_menu_spawn_box() -> void:
	_close_context_menu()
	spawn_box(_menu_pos)


func _on_menu_spawn_slime() -> void:
	var click_x := _menu_pos.x
	_close_context_menu()
	var idx := add_character(click_x)
	if control_panel != null:
		control_panel.sync()
		control_panel.select_character(idx)


func _on_menu_slime_settings() -> void:
	var idx := _menu_index
	var pos := _menu_pos
	_close_context_menu()
	_open_slime_dialog(idx, pos)


func _on_menu_delete_ball() -> void:
	var idx := _menu_index
	_close_context_menu()
	_delete_ball(idx)


func _on_menu_ball_settings() -> void:
	var idx := _menu_index
	var pos := _menu_pos
	_close_context_menu()
	_open_ball_dialog(idx, pos)


func _on_menu_delete_box() -> void:
	var idx := _menu_index
	_close_context_menu()
	_delete_box(idx)


func _on_menu_box_settings() -> void:
	var idx := _menu_index
	var pos := _menu_pos
	_close_context_menu()
	_open_box_dialog(idx, pos)


func _latest_changelog_lines() -> Array[String]:
	var lines: Array[String] = []
	if not FileAccess.file_exists("res://CHANGELOG.md"):
		return lines
	var f := FileAccess.open("res://CHANGELOG.md", FileAccess.READ)
	if f == null:
		return lines
	var in_latest := false
	while not f.eof_reached():
		var line := f.get_line().strip_edges()
		if line.begins_with("## "):
			if in_latest:
				break
			in_latest = true
			continue
		if in_latest and line.begins_with("- "):
			lines.append(line.substr(2).strip_edges())
	return lines


func _create_about_dialog() -> void:
	about_dialog = PanelContainer.new()
	about_dialog.theme = Win95Theme.build_theme()
	about_dialog.add_theme_stylebox_override("panel", Win95Theme.raised_box(6, 6, 6, 6))
	about_dialog.visible = false
	menu_layer.add_child(about_dialog)
	about_dialog.custom_minimum_size.x = 520

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	about_dialog.add_child(box)

	var bar := TitleBarScript.new()
	bar.title = "About Slime Party"
	bar.drag_target = about_dialog
	bar.close_pressed.connect(_close_about_dialog)
	box.add_child(bar)

	var splash := PanelContainer.new()
	splash.add_theme_stylebox_override("panel", Win95Theme.flat_box(Color("000080"), 14, 10, 14, 10))
	box.add_child(splash)

	var splash_box := VBoxContainer.new()
	splash_box.add_theme_constant_override("separation", 4)
	splash.add_child(splash_box)

	var logo := AboutLogoScript.new()
	logo.slime_texture = _slime_texture(Color("5bc0eb"), false, false, true)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	splash_box.add_child(logo)

	var title := Label.new()
	title.text = "Slime Party"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("ffd166"))
	splash_box.add_child(title)

	var tagline := Label.new()
	tagline.text = "Green Screen Character Simulation Engine"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 16)
	tagline.add_theme_color_override("font_color", Color("ffffff"))
	splash_box.add_child(tagline)

	var version := Label.new()
	var app_version := str(ProjectSettings.get_setting("application/config/version", "0.4"))
	version.text = "Version %s  •  2026 custom.fish" % app_version
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 14)
	version.add_theme_color_override("font_color", Color("a0e7e5"))
	splash_box.add_child(version)

	var changes := _latest_changelog_lines()
	if not changes.is_empty():
		var changes_margin := MarginContainer.new()
		changes_margin.add_theme_constant_override("margin_left", 14)
		changes_margin.add_theme_constant_override("margin_top", 2)
		changes_margin.add_theme_constant_override("margin_right", 14)
		changes_margin.add_theme_constant_override("margin_bottom", 2)
		box.add_child(changes_margin)
		var changes_box := VBoxContainer.new()
		changes_box.add_theme_constant_override("separation", 4)
		changes_margin.add_child(changes_box)
		var changes_heading := Label.new()
		changes_heading.text = "Latest changes"
		changes_heading.add_theme_font_size_override("font_size", 15)
		changes_heading.add_theme_color_override("font_color", Color("000080"))
		changes_box.add_child(changes_heading)
		for change in changes:
			var change_label := Label.new()
			change_label.text = "• " + change
			change_label.add_theme_font_size_override("font_size", 15)
			change_label.add_theme_color_override("font_color", Color("1a1a1a"))
			changes_box.add_child(change_label)

	var footer := HBoxContainer.new()
	box.add_child(footer)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var ok_btn := Button.new()
	ok_btn.text = "OK"
	ok_btn.custom_minimum_size.x = 84
	ok_btn.pressed.connect(_close_about_dialog)
	footer.add_child(ok_btn)


func _create_welcome_dialog() -> void:
	welcome_dialog = PanelContainer.new()
	welcome_dialog.theme = Win95Theme.build_theme()
	welcome_dialog.add_theme_stylebox_override("panel", Win95Theme.raised_box(6, 6, 6, 6))
	welcome_dialog.visible = false
	menu_layer.add_child(welcome_dialog)
	welcome_dialog.custom_minimum_size.x = 520

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	welcome_dialog.add_child(box)

	var bar := TitleBarScript.new()
	bar.title = "Welcome to Slime Party"
	bar.drag_target = welcome_dialog
	bar.close_pressed.connect(_close_welcome_dialog)
	box.add_child(bar)

	var splash := PanelContainer.new()
	splash.add_theme_stylebox_override("panel", Win95Theme.flat_box(Color("000080"), 14, 10, 14, 10))
	box.add_child(splash)

	var splash_box := VBoxContainer.new()
	splash_box.add_theme_constant_override("separation", 4)
	splash.add_child(splash_box)

	var logo := AboutLogoScript.new()
	logo.slime_texture = _slime_texture(Color("5bc0eb"), false, false, true)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	splash_box.add_child(logo)

	var title := Label.new()
	title.text = "Slime Party"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("ffd166"))
	splash_box.add_child(title)

	var tagline := Label.new()
	tagline.text = "Green Screen Character Simulation Engine"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 16)
	tagline.add_theme_color_override("font_color", Color("ffffff"))
	splash_box.add_child(tagline)

	var tip_margin := MarginContainer.new()
	tip_margin.add_theme_constant_override("margin_left", 14)
	tip_margin.add_theme_constant_override("margin_top", 2)
	tip_margin.add_theme_constant_override("margin_right", 14)
	tip_margin.add_theme_constant_override("margin_bottom", 2)
	box.add_child(tip_margin)
	var tip_box := VBoxContainer.new()
	tip_box.add_theme_constant_override("separation", 4)
	tip_margin.add_child(tip_box)
	var tip_heading := Label.new()
	tip_heading.text = "Tip"
	tip_heading.add_theme_font_size_override("font_size", 15)
	tip_heading.add_theme_color_override("font_color", Color("000080"))
	tip_box.add_child(tip_heading)
	var tip_label := Label.new()
	tip_label.text = "Right-click the stage or press F1 to open the control panel."
	tip_label.add_theme_font_size_override("font_size", 15)
	tip_label.add_theme_color_override("font_color", Color("1a1a1a"))
	tip_box.add_child(tip_label)

	var footer := HBoxContainer.new()
	box.add_child(footer)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var ok_btn := Button.new()
	ok_btn.text = "OK"
	ok_btn.custom_minimum_size.x = 84
	ok_btn.pressed.connect(_close_welcome_dialog)
	footer.add_child(ok_btn)


func _open_welcome_dialog() -> void:
	if welcome_dialog == null:
		return
	welcome_dialog.visible = true
	welcome_dialog.size = welcome_dialog.get_combined_minimum_size()
	var vs := get_viewport_rect().size
	welcome_dialog.position = Vector2(
		maxf(0.0, (vs.x - welcome_dialog.size.x) * 0.5),
		maxf(0.0, (vs.y - welcome_dialog.size.y) * 0.5)
	)


func _close_welcome_dialog() -> void:
	if welcome_dialog == null or not welcome_dialog.visible:
		return
	welcome_dialog.visible = false
	announce("Welcome to Slime Party!")


func _open_about_dialog() -> void:
	if about_dialog == null:
		return
	about_dialog.visible = true
	about_dialog.size = about_dialog.get_combined_minimum_size()
	var vs := get_viewport_rect().size
	about_dialog.position = Vector2(
		maxf(0.0, (vs.x - about_dialog.size.x) * 0.5),
		maxf(0.0, (vs.y - about_dialog.size.y) * 0.5)
	)


func _close_about_dialog() -> void:
	if about_dialog != null:
		about_dialog.visible = false


func _delete_ball(index: int) -> void:
	if index < 0 or index >= balls.size():
		return
	if _dialog_ball_index == index:
		_close_ball_dialog()
	elif _dialog_ball_index > index:
		_dialog_ball_index -= 1
	if drag_ball_index == index:
		drag_ball_index = -1
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	elif drag_ball_index > index:
		drag_ball_index -= 1
	balls.remove_at(index)


func _delete_box(index: int) -> void:
	if index < 0 or index >= boxes.size():
		return
	if _box_dialog_index == index:
		_close_box_dialog()
	elif _box_dialog_index > index:
		_box_dialog_index -= 1
	if drag_box_index == index:
		drag_box_index = -1
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	elif drag_box_index > index:
		drag_box_index -= 1
	boxes.remove_at(index)


# ---------------------------------------------------------------------------
# Ball settings dialog
# ---------------------------------------------------------------------------

func _create_ball_dialog() -> void:
	ball_dialog = PanelContainer.new()
	ball_dialog.theme = Win95Theme.build_theme()
	ball_dialog.add_theme_stylebox_override("panel", Win95Theme.raised_box(6, 6, 6, 6))
	ball_dialog.visible = false
	menu_layer.add_child(ball_dialog)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	ball_dialog.add_child(box)
	var bar := TitleBarScript.new()
	bar.title = "Ball settings"
	bar.drag_target = ball_dialog
	bar.close_pressed.connect(_close_ball_dialog)
	box.add_child(bar)

	_dialog_scale_slider = HSlider.new()
	_dialog_scale_slider.min_value = 0.3
	_dialog_scale_slider.max_value = 3.0
	_dialog_scale_slider.step = 0.05
	_dialog_scale_label = Label.new()
	_dialog_scale_slider.value_changed.connect(func(v: float): _on_dialog_param_changed("scale", v, _dialog_scale_label, "%.2fx"))
	box.add_child(_ball_setting_row("Scale", _dialog_scale_slider, _dialog_scale_label))

	_dialog_gravity_slider = HSlider.new()
	_dialog_gravity_slider.min_value = 0.0
	_dialog_gravity_slider.max_value = 2.5
	_dialog_gravity_slider.step = 0.05
	_dialog_gravity_label = Label.new()
	_dialog_gravity_slider.value_changed.connect(func(v: float): _on_dialog_param_changed("gravity", v, _dialog_gravity_label, "%.2f"))
	box.add_child(_ball_setting_row("Gravity", _dialog_gravity_slider, _dialog_gravity_label))

	_dialog_bounce_slider = HSlider.new()
	_dialog_bounce_slider.min_value = 0.0
	_dialog_bounce_slider.max_value = 1.0
	_dialog_bounce_slider.step = 0.05
	_dialog_bounce_label = Label.new()
	_dialog_bounce_slider.value_changed.connect(func(v: float): _on_dialog_param_changed("bounce", v, _dialog_bounce_label, "%.2f"))
	box.add_child(_ball_setting_row("Bounce", _dialog_bounce_slider, _dialog_bounce_label))

	_dialog_friction_slider = HSlider.new()
	_dialog_friction_slider.min_value = 0.0
	_dialog_friction_slider.max_value = 5.0
	_dialog_friction_slider.step = 0.1
	_dialog_friction_label = Label.new()
	_dialog_friction_slider.value_changed.connect(func(v: float): _on_dialog_param_changed("friction", v, _dialog_friction_label, "%.1f"))
	box.add_child(_ball_setting_row("Friction", _dialog_friction_slider, _dialog_friction_label))




func _ball_setting_row(title: String, slider: HSlider, value_label: Label) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var lbl := Label.new()
	lbl.text = title
	lbl.custom_minimum_size.x = 80
	row.add_child(lbl)
	slider.custom_minimum_size.x = 180
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	value_label.custom_minimum_size.x = 64
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	return row


func _open_ball_dialog(index: int, pos: Vector2) -> void:
	if index < 0 or index >= balls.size():
		return
	_dialog_ball_index = index
	var b: Dictionary = balls[index]
	_dialog_loading = true
	_dialog_scale_slider.value = float(b["scale"])
	_dialog_scale_label.text = "%.2fx" % float(b["scale"])
	_dialog_gravity_slider.value = float(b["gravity"])
	_dialog_gravity_label.text = "%.2f" % float(b["gravity"])
	_dialog_bounce_slider.value = float(b["bounce"])
	_dialog_bounce_label.text = "%.2f" % float(b["bounce"])
	_dialog_friction_slider.value = float(b["friction"])
	_dialog_friction_label.text = "%.1f" % float(b["friction"])
	_dialog_loading = false
	ball_dialog.visible = true
	ball_dialog.size = ball_dialog.get_combined_minimum_size()
	var vs := get_viewport_rect().size
	var dsize := ball_dialog.size
	ball_dialog.position = Vector2(
		clampf(pos.x, 4.0, maxf(4.0, vs.x - dsize.x - 4.0)),
		clampf(pos.y, 4.0, maxf(4.0, vs.y - dsize.y - 4.0))
	)


func _close_ball_dialog() -> void:
	if ball_dialog != null:
		ball_dialog.visible = false
	_dialog_ball_index = -1


func _on_dialog_param_changed(key: String, value: float, label: Label, fmt: String) -> void:
	label.text = fmt % value
	if _dialog_loading or _dialog_ball_index < 0 or _dialog_ball_index >= balls.size():
		return
	var b: Dictionary = balls[_dialog_ball_index]
	b[key] = value
	if key == "scale":
		b["r"] = BALL_RADIUS * value


# ---------------------------------------------------------------------------
# Box settings dialog
# ---------------------------------------------------------------------------

func _create_box_dialog() -> void:
	box_dialog = PanelContainer.new()
	box_dialog.theme = Win95Theme.build_theme()
	box_dialog.add_theme_stylebox_override("panel", Win95Theme.raised_box(6, 6, 6, 6))
	box_dialog.visible = false
	menu_layer.add_child(box_dialog)
	var root_box := VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 7)
	box_dialog.add_child(root_box)
	var bar := TitleBarScript.new()
	bar.title = "Box settings"
	bar.drag_target = box_dialog
	bar.close_pressed.connect(_close_box_dialog)
	root_box.add_child(bar)

	_box_w_slider = HSlider.new()
	_box_w_slider.min_value = 40.0
	_box_w_slider.max_value = 600.0
	_box_w_slider.step = 5.0
	_box_w_label = Label.new()
	_box_w_slider.value_changed.connect(func(v: float): _on_box_param_changed("w", v, _box_w_label, "%.0fpx"))
	root_box.add_child(_ball_setting_row("Width", _box_w_slider, _box_w_label))

	_box_h_slider = HSlider.new()
	_box_h_slider.min_value = 10.0
	_box_h_slider.max_value = 300.0
	_box_h_slider.step = 5.0
	_box_h_label = Label.new()
	_box_h_slider.value_changed.connect(func(v: float): _on_box_param_changed("h", v, _box_h_label, "%.0fpx"))
	root_box.add_child(_ball_setting_row("Height", _box_h_slider, _box_h_label))




func _open_box_dialog(index: int, pos: Vector2) -> void:
	if index < 0 or index >= boxes.size():
		return
	_box_dialog_index = index
	var b: Dictionary = boxes[index]
	_box_dialog_loading = true
	_box_w_slider.value = float(b["w"])
	_box_w_label.text = "%.0fpx" % float(b["w"])
	_box_h_slider.value = float(b["h"])
	_box_h_label.text = "%.0fpx" % float(b["h"])
	_box_dialog_loading = false
	box_dialog.visible = true
	box_dialog.size = box_dialog.get_combined_minimum_size()
	var vs := get_viewport_rect().size
	var dsize := box_dialog.size
	box_dialog.position = Vector2(
		clampf(pos.x, 4.0, maxf(4.0, vs.x - dsize.x - 4.0)),
		clampf(pos.y, 4.0, maxf(4.0, vs.y - dsize.y - 4.0))
	)


func _close_box_dialog() -> void:
	if box_dialog != null:
		box_dialog.visible = false
	_box_dialog_index = -1


func _on_box_param_changed(key: String, value: float, label: Label, fmt: String) -> void:
	label.text = fmt % value
	if _box_dialog_loading or _box_dialog_index < 0 or _box_dialog_index >= boxes.size():
		return
	var b: Dictionary = boxes[_box_dialog_index]
	b[key] = value


# ---------------------------------------------------------------------------
# Slime settings dialog
# ---------------------------------------------------------------------------

func _create_slime_dialog() -> void:
	slime_dialog = PanelContainer.new()
	slime_dialog.theme = Win95Theme.build_theme()
	slime_dialog.add_theme_stylebox_override("panel", Win95Theme.raised_box(6, 6, 6, 6))
	slime_dialog.custom_minimum_size.x = 620
	slime_dialog.visible = false
	menu_layer.add_child(slime_dialog)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	slime_dialog.add_child(box)
	var bar := TitleBarScript.new()
	bar.title = "Slime settings"
	bar.drag_target = slime_dialog
	bar.close_pressed.connect(_close_slime_dialog)
	box.add_child(bar)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	box.add_child(name_row)
	var name_lbl := Label.new()
	name_lbl.text = "Name"
	name_lbl.custom_minimum_size.x = 80
	name_row.add_child(name_lbl)
	_slime_name_edit = LineEdit.new()
	_slime_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slime_name_edit.placeholder_text = "Name tag text"
	_slime_name_edit.text_changed.connect(_on_slime_name_changed)
	name_row.add_child(_slime_name_edit)

	_slime_speed_slider = HSlider.new()
	_slime_speed_slider.min_value = 20.0
	_slime_speed_slider.max_value = 250.0
	_slime_speed_slider.step = 5.0
	_slime_speed_slider.value_changed.connect(_on_slime_speed_changed)
	_slime_speed_label = Label.new()
	box.add_child(_ball_setting_row("Speed", _slime_speed_slider, _slime_speed_label))

	_slime_jump_slider = HSlider.new()
	_slime_jump_slider.min_value = 20.0
	_slime_jump_slider.max_value = 250.0
	_slime_jump_slider.step = 5.0
	_slime_jump_slider.value_changed.connect(_on_slime_jump_changed)
	_slime_jump_label = Label.new()
	box.add_child(_ball_setting_row("Jump", _slime_jump_slider, _slime_jump_label))

	_slime_scale_slider = HSlider.new()
	_slime_scale_slider.min_value = 0.5
	_slime_scale_slider.max_value = 2.0
	_slime_scale_slider.step = 0.05
	_slime_scale_slider.value_changed.connect(_on_slime_scale_changed)
	_slime_scale_label = Label.new()
	box.add_child(_ball_setting_row("Scale", _slime_scale_slider, _slime_scale_label))

	var hat_row := HBoxContainer.new()
	hat_row.add_theme_constant_override("separation", 8)
	box.add_child(hat_row)
	var hat_lbl := Label.new()
	hat_lbl.text = "Hat"
	hat_lbl.custom_minimum_size.x = 80
	hat_row.add_child(hat_lbl)
	_slime_hat_option = OptionButton.new()
	_refresh_slime_cosmetic_options()
	_slime_hat_option.item_selected.connect(_on_slime_hat_selected)
	hat_row.add_child(_slime_hat_option)

	var accessory_row := HBoxContainer.new()
	accessory_row.add_theme_constant_override("separation", 8)
	box.add_child(accessory_row)
	var accessory_lbl := Label.new()
	accessory_lbl.text = "Accessory"
	accessory_lbl.custom_minimum_size.x = 80
	accessory_row.add_child(accessory_lbl)
	_slime_accessory_option = OptionButton.new()
	_slime_accessory_option.item_selected.connect(_on_slime_accessory_selected)
	accessory_row.add_child(_slime_accessory_option)
	_refresh_slime_cosmetic_options()

	var sprite_row := HBoxContainer.new()
	sprite_row.add_theme_constant_override("separation", 7)
	box.add_child(sprite_row)
	var sprite_lbl := Label.new()
	sprite_lbl.text = "Sprite"
	sprite_lbl.custom_minimum_size.x = 80
	sprite_row.add_child(sprite_lbl)
	_slime_sprite_edit = LineEdit.new()
	_slime_sprite_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slime_sprite_edit.placeholder_text = "PNG / JPG / WebP path (optional)"
	_slime_sprite_edit.text_changed.connect(_on_slime_sprite_path_changed)
	sprite_row.add_child(_slime_sprite_edit)
	_slime_sprite_browse = Button.new()
	_slime_sprite_browse.text = "Browse..."
	_slime_sprite_browse.pressed.connect(_on_slime_browse.bind("sprite"))
	sprite_row.add_child(_slime_sprite_browse)
	_slime_sprite_clear = Button.new()
	_slime_sprite_clear.text = "Clear"
	_slime_sprite_clear.pressed.connect(_set_slime_sprite_variant.bind("sprite", ""))
	sprite_row.add_child(_slime_sprite_clear)

	var blink_row := HBoxContainer.new()
	blink_row.add_theme_constant_override("separation", 7)
	box.add_child(blink_row)
	_slime_sprite_blink_check = CheckBox.new()
	_slime_sprite_blink_check.text = "Blink"
	_slime_sprite_blink_check.custom_minimum_size.x = 80
	_slime_sprite_blink_check.toggled.connect(_on_slime_sprite_blink_toggled)
	blink_row.add_child(_slime_sprite_blink_check)
	_slime_sprite_blink_edit = LineEdit.new()
	_slime_sprite_blink_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slime_sprite_blink_edit.placeholder_text = "Blink image (optional)"
	_slime_sprite_blink_edit.text_changed.connect(_on_slime_sprite_variant_changed.bind("sprite_blink"))
	blink_row.add_child(_slime_sprite_blink_edit)
	_slime_sprite_blink_browse = Button.new()
	_slime_sprite_blink_browse.text = "Browse..."
	_slime_sprite_blink_browse.pressed.connect(_on_slime_browse.bind("sprite_blink"))
	blink_row.add_child(_slime_sprite_blink_browse)
	_slime_sprite_blink_clear = Button.new()
	_slime_sprite_blink_clear.text = "Clear"
	_slime_sprite_blink_clear.pressed.connect(_set_slime_sprite_variant.bind("sprite_blink", ""))
	blink_row.add_child(_slime_sprite_blink_clear)

	var ouch_row := HBoxContainer.new()
	ouch_row.add_theme_constant_override("separation", 7)
	box.add_child(ouch_row)
	_slime_sprite_ouch_check = CheckBox.new()
	_slime_sprite_ouch_check.text = "Ouch"
	_slime_sprite_ouch_check.custom_minimum_size.x = 80
	_slime_sprite_ouch_check.toggled.connect(_on_slime_sprite_ouch_toggled)
	ouch_row.add_child(_slime_sprite_ouch_check)
	_slime_sprite_ouch_edit = LineEdit.new()
	_slime_sprite_ouch_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slime_sprite_ouch_edit.placeholder_text = "Ouch image (optional)"
	_slime_sprite_ouch_edit.text_changed.connect(_on_slime_sprite_variant_changed.bind("sprite_ouch"))
	ouch_row.add_child(_slime_sprite_ouch_edit)
	_slime_sprite_ouch_browse = Button.new()
	_slime_sprite_ouch_browse.text = "Browse..."
	_slime_sprite_ouch_browse.pressed.connect(_on_slime_browse.bind("sprite_ouch"))
	ouch_row.add_child(_slime_sprite_ouch_browse)
	_slime_sprite_ouch_clear = Button.new()
	_slime_sprite_ouch_clear.text = "Clear"
	_slime_sprite_ouch_clear.pressed.connect(_set_slime_sprite_variant.bind("sprite_ouch", ""))
	ouch_row.add_child(_slime_sprite_ouch_clear)

	var happy_row := HBoxContainer.new()
	happy_row.add_theme_constant_override("separation", 7)
	box.add_child(happy_row)
	_slime_sprite_happy_check = CheckBox.new()
	_slime_sprite_happy_check.text = "Happy"
	_slime_sprite_happy_check.custom_minimum_size.x = 80
	_slime_sprite_happy_check.toggled.connect(_on_slime_sprite_happy_toggled)
	happy_row.add_child(_slime_sprite_happy_check)
	_slime_sprite_happy_edit = LineEdit.new()
	_slime_sprite_happy_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slime_sprite_happy_edit.placeholder_text = "Happy image (optional)"
	_slime_sprite_happy_edit.text_changed.connect(_on_slime_sprite_variant_changed.bind("sprite_happy"))
	happy_row.add_child(_slime_sprite_happy_edit)
	_slime_sprite_happy_browse = Button.new()
	_slime_sprite_happy_browse.text = "Browse..."
	_slime_sprite_happy_browse.pressed.connect(_on_slime_browse.bind("sprite_happy"))
	happy_row.add_child(_slime_sprite_happy_browse)
	_slime_sprite_happy_clear = Button.new()
	_slime_sprite_happy_clear.text = "Clear"
	_slime_sprite_happy_clear.pressed.connect(_set_slime_sprite_variant.bind("sprite_happy", ""))
	happy_row.add_child(_slime_sprite_happy_clear)

	_slime_attachment_section = VBoxContainer.new()
	_slime_attachment_section.visible = false
	_slime_attachment_section.add_theme_constant_override("separation", 7)
	box.add_child(_slime_attachment_section)
	_slime_attachment_selector = AttachmentSelectorScript.new()
	_slime_attachment_selector.attachment_changed.connect(_on_slime_attachment_changed)
	_slime_attachment_selector.attachment_finished.connect(_on_slime_attachment_finished)
	_slime_attachment_section.add_child(_slime_attachment_selector)

	_slime_hat_scale_slider = HSlider.new()
	_slime_hat_scale_slider.min_value = 0.25
	_slime_hat_scale_slider.max_value = 3.0
	_slime_hat_scale_slider.step = 0.05
	_slime_hat_scale_slider.value_changed.connect(_on_slime_hat_scale_changed)
	_slime_hat_scale_label = Label.new()
	_slime_attachment_section.add_child(_ball_setting_row("Hat scale", _slime_hat_scale_slider, _slime_hat_scale_label))

	_slime_accessory_scale_slider = HSlider.new()
	_slime_accessory_scale_slider.min_value = 0.25
	_slime_accessory_scale_slider.max_value = 3.0
	_slime_accessory_scale_slider.step = 0.05
	_slime_accessory_scale_slider.value_changed.connect(_on_slime_accessory_scale_changed)
	_slime_accessory_scale_label = Label.new()
	_slime_attachment_section.add_child(_ball_setting_row("Accessory scale", _slime_accessory_scale_slider, _slime_accessory_scale_label))

	var body_row := HBoxContainer.new()
	body_row.add_theme_constant_override("separation", 8)
	box.add_child(body_row)
	var body_lbl := Label.new()
	body_lbl.text = "Body"
	body_lbl.custom_minimum_size.x = 80
	body_row.add_child(body_lbl)
	_slime_body_picker = ColorPickerButton.new()
	_slime_body_picker.edit_alpha = false
	_slime_body_picker.custom_minimum_size = Vector2(84, 40)
	_slime_body_picker.color_changed.connect(_on_slime_body_changed)
	var body_popup = _slime_body_picker.get_popup()
	if body_popup != null:
		body_popup.theme = Win95Theme.build_theme()
	body_row.add_child(_slime_body_picker)


func _create_slime_file_dialog() -> void:
	_slime_file_dialog = FileDialog.new()
	_slime_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_slime_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_slime_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	_slime_file_dialog.size = Vector2i(900, 600)
	_slime_file_dialog.theme = Win95Theme.build_theme()
	_slime_file_dialog.file_selected.connect(_on_slime_file_selected)
	add_child(_slime_file_dialog)


func _update_slime_dialog_sprite_controls() -> void:
	var has_sprite := false
	if _slime_dialog_index >= 0 and _slime_dialog_index < characters.size():
		var sprite_path := str(characters[_slime_dialog_index]["sprite"])
		has_sprite = sprite_path != "" and texture_for(sprite_path) != null
	_slime_sprite_blink_check.disabled = not has_sprite
	_slime_sprite_ouch_check.disabled = not has_sprite
	_slime_sprite_happy_check.disabled = not has_sprite
	_slime_sprite_blink_edit.editable = has_sprite
	_slime_sprite_ouch_edit.editable = has_sprite
	_slime_sprite_happy_edit.editable = has_sprite
	_slime_sprite_blink_browse.disabled = not has_sprite
	_slime_sprite_blink_clear.disabled = not has_sprite
	_slime_sprite_ouch_browse.disabled = not has_sprite
	_slime_sprite_ouch_clear.disabled = not has_sprite
	_slime_sprite_happy_browse.disabled = not has_sprite
	_slime_sprite_happy_clear.disabled = not has_sprite
	_slime_sprite_blink_edit.modulate = Color(1, 1, 1, 1.0 if has_sprite else 0.55)
	_slime_sprite_ouch_edit.modulate = Color(1, 1, 1, 1.0 if has_sprite else 0.55)
	_slime_sprite_happy_edit.modulate = Color(1, 1, 1, 1.0 if has_sprite else 0.55)
	_refresh_slime_attachment_selector()


func _refresh_slime_attachment_selector() -> void:
	if _slime_attachment_selector == null or _slime_attachment_section == null:
		return
	var prev_visible: bool = _slime_attachment_section.visible
	if _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		_slime_attachment_section.visible = false
		return
	var c: Dictionary = characters[_slime_dialog_index]
	var path: String = str(c["sprite"])
	var tex: Texture2D = texture_for(path) if path != "" else null
	if tex == null:
		_slime_attachment_section.visible = false
	else:
		var hat_key: String = str(c.get("hat", ""))
		var accessory_key: String = str(c.get("accessory", ""))
		var hat_tex: Texture2D = _hat_texture(hat_key) if hat_key != "" else null
		var acc_tex: Texture2D = _accessory_texture(accessory_key) if accessory_key != "" else null
		_slime_attachment_section.visible = true
		_slime_attachment_selector.set_data(tex, hat_tex, acc_tex, float(c.get("hat_x", 0.5)), float(c.get("hat_y", 0.12)), float(c.get("accessory_x", 0.5)), float(c.get("accessory_y", 0.42)), float(c.get("hat_scale", 1.0)), float(c.get("accessory_scale", 1.0)), true, _cosmetic_draw_scale(hat_tex), _cosmetic_draw_scale(acc_tex))
		var prev_loading: bool = _slime_dialog_loading
		_slime_dialog_loading = true
		_slime_hat_scale_slider.value = float(c.get("hat_scale", 1.0))
		_slime_hat_scale_label.text = "%.2f x" % float(c.get("hat_scale", 1.0))
		_slime_accessory_scale_slider.value = float(c.get("accessory_scale", 1.0))
		_slime_accessory_scale_label.text = "%.2f x" % float(c.get("accessory_scale", 1.0))
		_slime_dialog_loading = prev_loading
	if prev_visible != _slime_attachment_section.visible and slime_dialog != null and slime_dialog.visible:
		slime_dialog.size = slime_dialog.get_combined_minimum_size()
		var vs := get_viewport_rect().size
		slime_dialog.position.x = clampf(slime_dialog.position.x, 4.0, maxf(4.0, vs.x - slime_dialog.size.x - 4.0))
		slime_dialog.position.y = clampf(slime_dialog.position.y, 4.0, maxf(4.0, vs.y - slime_dialog.size.y - 4.0))


func _on_slime_attachment_changed(which: String, x: float, y: float) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	var c: Dictionary = characters[_slime_dialog_index]
	if which == "hat":
		c["hat_x"] = x
		c["hat_y"] = y
	else:
		c["accessory_x"] = x
		c["accessory_y"] = y
	queue_redraw()


func _on_slime_attachment_finished() -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	_after_slime_dialog_edit()


func _on_slime_hat_scale_changed(v: float) -> void:
	_slime_hat_scale_label.text = "%.2f x" % v
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["hat_scale"] = v
	_slime_attachment_selector.hat_scale = v
	_slime_attachment_selector.queue_redraw()
	_after_slime_dialog_edit()


func _on_slime_accessory_scale_changed(v: float) -> void:
	_slime_accessory_scale_label.text = "%.2f x" % v
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["accessory_scale"] = v
	_slime_attachment_selector.accessory_scale = v
	_slime_attachment_selector.queue_redraw()
	_after_slime_dialog_edit()


func _load_slime_dialog(index: int) -> void:
	if index < 0 or index >= characters.size():
		return
	_slime_dialog_loading = true
	var c: Dictionary = characters[index]
	_slime_name_edit.text = str(c["name"])
	_slime_speed_slider.value = float(c["speed"])
	_slime_speed_label.text = "%d%%" % int(round(float(c["speed"])))
	_slime_jump_slider.value = float(c["jump"])
	_slime_jump_label.text = "%d%%" % int(round(float(c["jump"])))
	_slime_scale_slider.value = float(c["scale"])
	_slime_scale_label.text = "%.2f x" % float(c["scale"])
	_refresh_slime_cosmetic_options()
	var hat_key: String = str(c.get("hat", ""))
	var hat_ids: Array[String] = hat_keys()
	var hat_idx: int = hat_ids.find(hat_key)
	if hat_idx < 0:
		hat_idx = 0
	_slime_hat_option.select(hat_idx)
	var accessory_key: String = str(c.get("accessory", ""))
	var accessory_ids: Array[String] = accessory_keys()
	var accessory_idx: int = accessory_ids.find(accessory_key)
	if accessory_idx < 0:
		accessory_idx = 0
	_slime_accessory_option.select(accessory_idx)
	_slime_sprite_edit.text = str(c["sprite"])
	_slime_sprite_blink_edit.text = str(c.get("sprite_blink", ""))
	_slime_sprite_blink_check.button_pressed = bool(c.get("sprite_blink_on", false))
	_slime_sprite_ouch_edit.text = str(c.get("sprite_ouch", ""))
	_slime_sprite_ouch_check.button_pressed = bool(c.get("sprite_ouch_on", false))
	_slime_sprite_happy_edit.text = str(c.get("sprite_happy", ""))
	_slime_sprite_happy_check.button_pressed = bool(c.get("sprite_happy_on", false))
	_slime_body_picker.color = c["body"]
	_slime_dialog_loading = false
	_update_slime_dialog_sprite_controls()


func _open_slime_dialog(index: int, pos: Vector2) -> void:
	if index < 0 or index >= characters.size():
		return
	_slime_dialog_index = index
	if control_panel != null:
		control_panel.select_character(index)
	_load_slime_dialog(index)
	slime_dialog.visible = true
	slime_dialog.size = slime_dialog.get_combined_minimum_size()
	var vs := get_viewport_rect().size
	var dsize := slime_dialog.size
	slime_dialog.position = Vector2(
		clampf(pos.x, 4.0, maxf(4.0, vs.x - dsize.x - 4.0)),
		clampf(pos.y, 4.0, maxf(4.0, vs.y - dsize.y - 4.0))
	)


func _close_slime_dialog() -> void:
	if slime_dialog != null:
		slime_dialog.visible = false
	_slime_dialog_index = -1


func sync_slime_dialog() -> void:
	if _slime_dialog_suppress_sync:
		return
	if slime_dialog == null or not slime_dialog.visible or control_panel == null:
		return
	var idx: int = control_panel.selected_index()
	if idx < 0 or idx >= characters.size():
		_close_slime_dialog()
		return
	_slime_dialog_index = idx
	_load_slime_dialog(idx)


func _after_slime_dialog_edit() -> void:
	queue_redraw()
	queue_save_config()
	_update_slime_dialog_sprite_controls()
	if control_panel != null:
		_slime_dialog_suppress_sync = true
		control_panel.refresh_from_stage()
		_slime_dialog_suppress_sync = false


func _on_slime_name_changed(text: String) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["name"] = text
	_after_slime_dialog_edit()


func _on_slime_speed_changed(v: float) -> void:
	_slime_speed_label.text = "%d%%" % int(round(v))
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["speed"] = v
	_after_slime_dialog_edit()


func _on_slime_jump_changed(v: float) -> void:
	_slime_jump_label.text = "%d%%" % int(round(v))
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["jump"] = v
	_after_slime_dialog_edit()


func _on_slime_scale_changed(v: float) -> void:
	_slime_scale_label.text = "%.2f x" % v
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["scale"] = v
	_after_slime_dialog_edit()


func _on_slime_sprite_path_changed(text: String) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["sprite"] = text
	_after_slime_dialog_edit()


func _on_slime_sprite_variant_changed(text: String, key: String) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index][key] = text
	_after_slime_dialog_edit()


func _on_slime_sprite_blink_toggled(pressed: bool) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["sprite_blink_on"] = pressed
	_after_slime_dialog_edit()


func _on_slime_sprite_ouch_toggled(pressed: bool) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["sprite_ouch_on"] = pressed
	_after_slime_dialog_edit()


func _on_slime_sprite_happy_toggled(pressed: bool) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["sprite_happy_on"] = pressed
	_after_slime_dialog_edit()


func _on_slime_hat_selected(idx: int) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	var ids: Array[String] = hat_keys()
	if idx < 0 or idx >= ids.size():
		return
	characters[_slime_dialog_index]["hat"] = ids[idx]
	_after_slime_dialog_edit()


func _on_slime_accessory_selected(idx: int) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	var ids: Array[String] = accessory_keys()
	if idx < 0 or idx >= ids.size():
		return
	characters[_slime_dialog_index]["accessory"] = ids[idx]
	_after_slime_dialog_edit()


func _on_slime_body_changed(color: Color) -> void:
	if _slime_dialog_loading or _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index]["body"] = color
	_after_slime_dialog_edit()


func _on_slime_browse(key: String) -> void:
	if _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	_slime_file_target = key
	var titles := {
		"sprite": "Choose a character image",
		"sprite_blink": "Choose a blink image",
		"sprite_ouch": "Choose an ouch image",
		"sprite_happy": "Choose a happy image",
	}
	_slime_file_dialog.title = str(titles.get(key, "Choose a character image"))
	var cur := str(characters[_slime_dialog_index].get(key, ""))
	if cur != "" and FileAccess.file_exists(cur):
		_slime_file_dialog.current_path = cur
	_slime_file_dialog.popup_centered()


func _on_slime_file_selected(path: String) -> void:
	_set_slime_sprite_variant(_slime_file_target, path)


func _set_slime_sprite_variant(key: String, path: String) -> void:
	if _slime_dialog_index < 0 or _slime_dialog_index >= characters.size():
		return
	characters[_slime_dialog_index][key] = path
	_slime_dialog_loading = true
	if key == "sprite":
		_slime_sprite_edit.text = path
	elif key == "sprite_blink":
		_slime_sprite_blink_edit.text = path
	elif key == "sprite_ouch":
		_slime_sprite_ouch_edit.text = path
	elif key == "sprite_happy":
		_slime_sprite_happy_edit.text = path
	_slime_dialog_loading = false
	_after_slime_dialog_edit()


# ---------------------------------------------------------------------------
# Balls
# ---------------------------------------------------------------------------

func spawn_box(pos: Vector2) -> void:
	var w: float = BOX_WIDTH
	var h: float = BOX_HEIGHT
	var width := _stage_width()
	var bx := clampf(pos.x, w * 0.5, maxf(w * 0.5, width - w * 0.5))
	boxes.append({
		"x": bx,
		"y": 0.0,
		"w": w,
		"h": h,
		"vx": 0.0,
		"vy": 0.0,
	})


func _update_boxes(delta: float) -> void:
	if boxes.is_empty():
		return
	var width := _stage_width()
	var ground_y := _ground_y()
	for bi in boxes.size():
		if bi == drag_box_index:
			continue
		var b: Dictionary = boxes[bi]
		var vx: float = float(b.get("vx", 0.0))
		var vy: float = float(b.get("vy", 0.0))
		if absf(vx) < 0.01 and absf(vy) < 0.01:
			b["vx"] = 0.0
			b["vy"] = 0.0
			continue
		var w: float = float(b["w"])
		var h: float = float(b["h"])
		var min_x: float = w * 0.5
		var max_x: float = maxf(min_x, width - w * 0.5)
		var nx: float = float(b["x"]) + vx * delta
		if nx < min_x:
			nx = min_x
			vx = 0.0
		elif nx > max_x:
			nx = max_x
			vx = 0.0
		var max_y: float = maxf(0.0, ground_y - h)
		var ny: float = float(b["y"]) + vy * delta
		if ny < 0.0:
			ny = 0.0
			vy = 0.0
		elif ny > max_y:
			ny = max_y
			vy = 0.0
		b["x"] = nx
		b["y"] = ny
		var damping: float = exp(-BOX_IMPULSE_DAMPING * delta)
		vx *= damping
		vy *= damping
		if absf(vx) < 0.5:
			vx = 0.0
		if absf(vy) < 0.5:
			vy = 0.0
		b["vx"] = vx
		b["vy"] = vy


func spawn_ball(pos: Vector2) -> void:
	var ground_y := _ground_y()
	var r := BALL_RADIUS
	var width := _stage_width()
	var bx := clampf(pos.x, r, maxf(r, width - r))
	var cy := clampf(ground_y - pos.y, r, maxf(r, ground_y - r))
	balls.append({
		"x": bx,
		"y": cy,
		"vx": 0.0,
		"vy": 0.0,
		"r": r,
		"scale": 1.0,
		"gravity": 1.0,
		"bounce": 0.55,
		"friction": 1.6,
		"color": BALL_COLORS[rng.randi() % BALL_COLORS.size()],
	})


func _update_balls(delta: float) -> void:
	if balls.is_empty():
		return
	var width := _stage_width()
	var ground_y := _ground_y()
	for bi in balls.size():
		var ball: Dictionary = balls[bi]
		var is_dragged: bool = bi == drag_ball_index
		var r: float = float(ball["r"])
		var prev_ball_x: float = float(ball["x"])
		var prev_ball_y: float = float(ball["y"])
		if is_dragged:
			var mouse := get_local_mouse_position()
			var target_x: float = clampf(mouse.x + drag_offset.x, r, maxf(r, width - r))
			var target_y: float = clampf(ground_y - (mouse.y + drag_offset.y), r, maxf(r, ground_y - r))
			var desired_vx: float = clampf((target_x - float(ball["x"])) * DRAG_FOLLOW, -DRAG_MAX_SPEED, DRAG_MAX_SPEED)
			var desired_vy: float = clampf((target_y - float(ball["y"])) * DRAG_FOLLOW, -DRAG_MAX_SPEED, DRAG_MAX_SPEED)
			var rate: float = 1.0 - exp(-DRAG_RESPONSE * delta)
			ball["vx"] = lerpf(float(ball["vx"]), desired_vx, rate)
			ball["vy"] = lerpf(float(ball["vy"]), desired_vy, rate)
		else:
			ball["vy"] = float(ball["vy"]) - GRAVITY * float(ball["gravity"]) * delta
		ball["x"] = float(ball["x"]) + float(ball["vx"]) * delta
		ball["y"] = float(ball["y"]) + float(ball["vy"]) * delta
		if float(ball["x"]) < r:
			ball["x"] = r
			if float(ball["vx"]) < 0.0:
				ball["vx"] = -float(ball["vx"]) * float(ball["bounce"])
		elif float(ball["x"]) > width - r:
			ball["x"] = width - r
			if float(ball["vx"]) > 0.0:
				ball["vx"] = -float(ball["vx"]) * float(ball["bounce"])
		if float(ball["y"]) < r:
			ball["y"] = r
			if float(ball["vy"]) < 0.0:
				ball["vy"] = -float(ball["vy"]) * float(ball["bounce"])
				if float(ball["vy"]) < 30.0:
					ball["vy"] = 0.0
			ball["vx"] = float(ball["vx"]) * maxf(0.0, 1.0 - float(ball["friction"]) * delta)
			if absf(float(ball["vx"])) < 2.0:
				ball["vx"] = 0.0
		for box in boxes:
			var bx_left: float = float(box["x"]) - float(box["w"]) * 0.5
			var bx_right: float = float(box["x"]) + float(box["w"]) * 0.5
			var by_bottom: float = float(box["y"])
			var by_top: float = float(box["y"]) + float(box["h"])
			var over_x_ball: bool = float(ball["x"]) + r * 0.7 > bx_left and float(ball["x"]) - r * 0.7 < bx_right
			if prev_ball_y >= by_top + r - 1.0 and float(ball["y"]) < by_top + r and over_x_ball:
				ball["y"] = by_top + r
				if float(ball["vy"]) < 0.0:
					ball["vy"] = -float(ball["vy"]) * float(ball["bounce"])
					if float(ball["vy"]) < 30.0:
						ball["vy"] = 0.0
				ball["vx"] = float(ball["vx"]) * maxf(0.0, 1.0 - float(ball["friction"]) * delta)
				continue
			if over_x_ball and prev_ball_y <= by_bottom - r + 1.0 and float(ball["y"]) > by_bottom - r:
				ball["y"] = by_bottom - r
				if float(ball["vy"]) > 0.0:
					ball["vy"] = -float(ball["vy"]) * float(ball["bounce"])
				continue
			var vertical_overlap_ball: bool = float(ball["y"]) + r * 0.7 > by_bottom and float(ball["y"]) - r * 0.7 < by_top
			if vertical_overlap_ball:
				if prev_ball_x <= bx_left - r and float(ball["x"]) > bx_left - r:
					ball["x"] = bx_left - r
					if float(ball["vx"]) > 0.0:
						ball["vx"] = -float(ball["vx"]) * float(ball["bounce"])
					continue
				if prev_ball_x >= bx_right + r and float(ball["x"]) < bx_right + r:
					ball["x"] = bx_right + r
					if float(ball["vx"]) < 0.0:
						ball["vx"] = -float(ball["vx"]) * float(ball["bounce"])
					continue
			var closest_x: float = clampf(float(ball["x"]), bx_left, bx_right)
			var closest_y: float = clampf(float(ball["y"]), by_bottom, by_top)
			var bdx: float = float(ball["x"]) - closest_x
			var bdy: float = float(ball["y"]) - closest_y
			var bdist: float = sqrt(bdx * bdx + bdy * bdy)
			if bdist < r:
				var bnx: float = 0.0
				var bny: float = 1.0
				if bdist > 0.001:
					bnx = bdx / bdist
					bny = bdy / bdist
				ball["x"] = float(ball["x"]) + bnx * (r - bdist)
				ball["y"] = float(ball["y"]) + bny * (r - bdist)
				var bvn: float = float(ball["vx"]) * bnx + float(ball["vy"]) * bny
				if bvn < 0.0:
					var bimp: float = -(1.0 + float(ball["bounce"])) * bvn
					ball["vx"] = float(ball["vx"]) + bimp * bnx
					ball["vy"] = float(ball["vy"]) + bimp * bny
				if bny > 0.7:
					ball["vx"] = float(ball["vx"]) * maxf(0.0, 1.0 - float(ball["friction"]) * delta)
		for c in characters:
			var sw: float = _character_width(c)
			var sh: float = _character_height(c)
			var sr: float = maxf(sw, sh) * 0.38
			var scx: float = float(c["x"])
			var scy: float = float(c["y"]) + sh * 0.45
			var dx: float = float(ball["x"]) - scx
			var dy: float = float(ball["y"]) - scy
			var dist: float = sqrt(dx * dx + dy * dy)
			var min_d: float = sr + r
			if dist < min_d and dist > 0.001:
				var nx: float = dx / dist
				var ny: float = dy / dist
				ball["x"] = float(ball["x"]) + nx * (min_d - dist)
				ball["y"] = float(ball["y"]) + ny * (min_d - dist)
				var slime_vx: float = float(c["vx"]) if float(c["y"]) > 0.0 else 0.0
				var slime_vy: float = float(c["vy"]) if float(c["y"]) > 0.0 else 0.0
				var rvx: float = float(ball["vx"]) - slime_vx
				var rvy: float = float(ball["vy"]) - slime_vy
				var vn: float = rvx * nx + rvy * ny
				if vn < 0.0:
					var impulse: float = -(1.0 + 0.55) * vn
					ball["vx"] = float(ball["vx"]) + impulse * nx
					ball["vy"] = float(ball["vy"]) + impulse * ny
					_trigger_ouch(c, -vn)
				if float(ball["y"]) < r:
					ball["y"] = r
		if float(ball["y"]) > ground_y - r:
			ball["y"] = ground_y - r
			if float(ball["vy"]) > 0.0:
				ball["vy"] = -float(ball["vy"]) * float(ball["bounce"])
	for i in balls.size():
		for j in range(i + 1, balls.size()):
			var a: Dictionary = balls[i]
			var b: Dictionary = balls[j]
			var dx: float = float(b["x"]) - float(a["x"])
			var dy: float = float(b["y"]) - float(a["y"])
			var dist: float = sqrt(dx * dx + dy * dy)
			var min_d: float = float(a["r"]) + float(b["r"])
			if dist < min_d and dist > 0.001:
				var nx: float = dx / dist
				var ny: float = dy / dist
				var overlap: float = min_d - dist
				a["x"] = float(a["x"]) - nx * overlap * 0.5
				a["y"] = float(a["y"]) - ny * overlap * 0.5
				b["x"] = float(b["x"]) + nx * overlap * 0.5
				b["y"] = float(b["y"]) + ny * overlap * 0.5
				var rvx: float = float(b["vx"]) - float(a["vx"])
				var rvy: float = float(b["vy"]) - float(a["vy"])
				var vn: float = rvx * nx + rvy * ny
				if vn < 0.0:
					var impulse2: float = -(1.0 + 0.7) * vn * 0.5
					a["vx"] = float(a["vx"]) - impulse2 * nx
					a["vy"] = float(a["vy"]) - impulse2 * ny
					b["vx"] = float(b["vx"]) + impulse2 * nx
					b["vy"] = float(b["vy"]) + impulse2 * ny


# ---------------------------------------------------------------------------
# Overlay events (announcements, speech bubbles, emotes)
# ---------------------------------------------------------------------------

func _character_index_of(c: Dictionary) -> int:
	for i in characters.size():
		if is_same(characters[i], c):
			return i
	return -1


func _resolve_character_index(target: Variant) -> int:
	if target is int:
		var idx: int = target
		if idx >= 0 and idx < characters.size():
			return idx
		return -1
	if target is Dictionary:
		return _character_index_of(target)
	return -1


func _make_char_overlay(index: int, text: String, texture: Texture2D, duration: float, opts: Dictionary) -> Dictionary:
	return {
		"kind": "char",
		"char_index": index,
		"text": text,
		"texture": texture,
		"age": 0.0,
		"life": maxf(0.1, duration),
		"rise": float(opts.get("rise", 24.0)),
		"font_size": int(opts.get("font_size", 22)),
		"color": opts.get("color", Color(0.0, 0.0, 0.0)),
		"bubble": bool(opts.get("bubble", true)),
		"bubble_scale": float(opts.get("bubble_scale", speech_bubble_scale)),
		"image_height": float(opts.get("image_height", 32.0)),
		"offset": opts.get("offset", Vector2(0.0, -4.0)),
	}


func speak(target: Variant, text: String, duration: float = 1.6, opts: Dictionary = {}) -> void:
	var index: int = _resolve_character_index(target)
	if index < 0 or text.strip_edges() == "":
		return
	overlay_events.append(_make_char_overlay(index, text, null, duration, opts))


func emote(target: Variant, image: Variant, duration: float = 1.4, opts: Dictionary = {}) -> void:
	var index: int = _resolve_character_index(target)
	if index < 0:
		return
	var tex: Texture2D = null
	if image is Texture2D:
		tex = image
	elif image is String:
		tex = texture_for(str(image))
	if tex == null:
		return
	overlay_events.append(_make_char_overlay(index, "", tex, duration, opts))


func _make_announce_overlay(text: String, duration: float, opts: Dictionary) -> Dictionary:
	return {
		"kind": "announce",
		"text": text,
		"age": 0.0,
		"life": maxf(0.1, duration),
		"rise": float(opts.get("rise", 22.0)),
		"font_size": int(opts.get("font_size", 46)),
		"color": opts.get("color", Color(1.0, 1.0, 1.0)),
		"anchor": opts.get("anchor", Vector2(get_viewport_rect().size.x * 0.5, 130.0)),
	}


func announce(text: String, duration: float = 2.6, opts: Dictionary = {}) -> void:
	if text.strip_edges() == "":
		return
	var ev: Dictionary = _make_announce_overlay(text, duration, opts)
	var active := false
	for e in overlay_events:
		if str(e["kind"]) == "announce":
			active = true
			break
	if active:
		announce_queue.append(ev)
	else:
		overlay_events.append(ev)


func _update_party_mode(delta: float) -> void:
	if not party_mode_active:
		return
	party_time += delta
	var size := get_viewport_rect().size
	party_confetti_acc += delta * PARTY_CONFETTI_RATE
	while party_confetti_acc >= 1.0 and party_confetti.size() < PARTY_CONFETTI_MAX:
		party_confetti_acc -= 1.0
		party_confetti.append({
			"x": rng.randf_range(-10.0, size.x + 10.0),
			"y": rng.randf_range(-40.0, -8.0),
			"vy": rng.randf_range(65.0, 145.0),
			"vx": rng.randf_range(-25.0, 25.0),
			"size": rng.randf_range(5.0, 10.0),
			"rot": rng.randf_range(0.0, TAU),
			"spin": rng.randf_range(-4.0, 4.0),
			"phase": rng.randf_range(0.0, TAU),
			"color": PARTY_CONFETTI_COLORS[rng.randi() % PARTY_CONFETTI_COLORS.size()],
		})
	if party_confetti.size() >= PARTY_CONFETTI_MAX:
		party_confetti_acc = 0.0
	for i in range(party_confetti.size() - 1, -1, -1):
		var p: Dictionary = party_confetti[i]
		p["x"] = float(p["x"]) + (float(p["vx"]) + sin(party_time * 2.4 + float(p["phase"])) * 18.0) * delta
		p["y"] = float(p["y"]) + float(p["vy"]) * delta
		p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
		if float(p["y"]) > size.y + 30.0:
			party_confetti.remove_at(i)


func _update_overlays(delta: float) -> void:
	for ev in overlay_events:
		ev["age"] = float(ev["age"]) + delta
	for i in range(overlay_events.size() - 1, -1, -1):
		if float(overlay_events[i]["age"]) >= float(overlay_events[i]["life"]):
			overlay_events.remove_at(i)
	var active_announce := false
	for ev in overlay_events:
		if str(ev["kind"]) == "announce":
			active_announce = true
			break
	if not active_announce and not announce_queue.is_empty():
		overlay_events.append(announce_queue.pop_front())


func _draw_background(size: Vector2) -> void:
	if background_mode == "image":
		var tex: Texture2D = texture_for(background_image_path) if background_image_path != "" else null
		if tex != null:
			var ts := tex.get_size()
			if ts.x > 0.0 and ts.y > 0.0:
				if background_image_fit == "stretch":
					draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
				else:
					var cover: float = maxf(size.x / ts.x, size.y / ts.y)
					var draw_size := ts * cover
					draw_texture_rect(tex, Rect2((size - draw_size) * 0.5, draw_size), false)
				return
		draw_rect(Rect2(Vector2.ZERO, size), key_color, true)
		return
	if background_mode == "animated":
		_ensure_environment()
		if _environment != null:
			_environment.draw_on(self, size)
		return
	draw_rect(Rect2(Vector2.ZERO, size), key_color, true)


func _draw() -> void:
	# World rendering lives in StageView inside StageViewport; this root viewport
	# draws only the stage background, with UI drawn on menu_layer above it.
	_draw_background(get_viewport_rect().size)


func texture_for(path: String) -> Texture2D:
	if path == "" or not FileAccess.file_exists(path):
		return null
	if _textures.has(path):
		return _textures[path]
	var img := Image.new()
	if img.load(path) != OK:
		return null
	var tex := ImageTexture.create_from_image(img)
	_textures[path] = tex
	return tex


func _afterimage_texture(tex: Texture2D, gold_mix: float) -> Texture2D:
	if tex == null:
		return null
	var mix_value: float = clampf(gold_mix, 0.0, 1.0)
	if mix_value <= 0.001:
		return tex
	var level: int = clampi(int(round(mix_value * float(AFTERIMAGE_GOLD_STEPS))), 1, AFTERIMAGE_GOLD_STEPS)
	var key := "%s|%d" % [str(tex.get_instance_id()), level]
	if _afterimage_textures.has(key):
		return _afterimage_textures[key]
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		if img.decompress() != OK:
			return tex
	img.convert(Image.FORMAT_RGBA8)
	var mix: float = float(level) / float(AFTERIMAGE_GOLD_STEPS)
	for y in img.get_height():
		for x in img.get_width():
			var col: Color = img.get_pixel(x, y)
			if col.a <= 0.0:
				continue
			img.set_pixel(x, y, Color(
				lerpf(col.r, AFTERIMAGE_GOLD.r, mix),
				lerpf(col.g, AFTERIMAGE_GOLD.g, mix),
				lerpf(col.b, AFTERIMAGE_GOLD.b, mix),
				col.a
			))
	var out := ImageTexture.create_from_image(img)
	_afterimage_textures[key] = out
	return out


func _silhouette_texture(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var key := str(tex.get_instance_id())
	if _silhouette_textures.has(key):
		return _silhouette_textures[key]
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		if img.decompress() != OK:
			return tex
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var col: Color = img.get_pixel(x, y)
			if col.a <= 0.0:
				continue
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, col.a))
	var out := ImageTexture.create_from_image(img)
	_silhouette_textures[key] = out
	return out


func _slime_pixel_size(s: float) -> float:
	return maxf(3.0, round(SLIME_PIXEL * s))


func _hat_texture(kind: String) -> Texture2D:
	if kind == "":
		return null
	if _hat_textures.has(kind):
		return _hat_textures[kind]
	if not HAT_OPTIONS.has(kind):
		var custom_item := find_custom_cosmetic("hat", kind)
		if custom_item.is_empty():
			return null
		var custom_texture: Texture2D = texture_for(str(custom_item.get("path", "")))
		if custom_texture == null:
			return null
		_hat_textures[kind] = custom_texture
		return custom_texture
	var rows: Array[String] = []
	if kind == "santa":
		rows = SANTA_ROWS
	elif kind == "crown":
		rows = CROWN_ROWS
	elif kind == "gibus":
		rows = GIBUS_ROWS
	else:
		return null
	if rows.is_empty():
		return null
	var img := Image.create(16, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row: String = rows[y]
		for x in 16:
			var ch := row.substr(x, 1)
			var col := Color(0, 0, 0, 0)
			match ch:
				"R":
					col = Color("d62828")
				"W":
					col = Color("ffffff")
				"G":
					col = Color("ffd23f")
				"J":
					col = Color("ff5d73")
				"K":
					col = Color("2e2a38")
				"H":
					col = Color("4d475a")
				"B":
					col = Color("8a8696")
				"D":
					if kind == "crown":
						col = Color("b8860b")
					elif kind == "gibus":
						col = Color("1e1b26")
					else:
						col = Color("9d1f24")
				_:
					continue
			img.set_pixel(x, y, col)
	var tex := ImageTexture.create_from_image(img)
	_hat_textures[kind] = tex
	return tex


func _accessory_texture(kind: String) -> Texture2D:
	if kind == "":
		return null
	if _accessory_textures.has(kind):
		return _accessory_textures[kind]
	if not ACCESSORY_OPTIONS.has(kind):
		var custom_item := find_custom_cosmetic("accessory", kind)
		if custom_item.is_empty():
			return null
		var custom_texture: Texture2D = texture_for(str(custom_item.get("path", "")))
		if custom_texture == null:
			return null
		_accessory_textures[kind] = custom_texture
		return custom_texture
	var rows: Array[String] = []
	if kind == "sunglasses":
		rows = SUNGLASSES_ROWS
	else:
		return null
	if rows.is_empty():
		return null
	var img := Image.create(SLIME_W, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row: String = rows[y]
		for x in SLIME_W:
			var ch := row.substr(x, 1)
			var col := Color(0, 0, 0, 0)
			match ch:
				"K":
					col = Color("15151d")
				"S":
					col = Color("6d6d7e")
				_:
					continue
			img.set_pixel(x, y, col)
	var tex := ImageTexture.create_from_image(img)
	_accessory_textures[kind] = tex
	return tex


# ---------------------------------------------------------------------------
# Cosmetics (built-in pixel maps plus user-imported hat/accessory images)
# ---------------------------------------------------------------------------

func is_builtin_cosmetic(category: String, id: String) -> bool:
	if id == "":
		return false
	if category == "hat":
		return HAT_OPTIONS.has(id)
	if category == "accessory":
		return ACCESSORY_OPTIONS.has(id)
	return false


func _builtin_cosmetic_label(category: String, id: String) -> String:
	if category == "hat":
		var hat_idx: int = HAT_OPTIONS.find(id)
		if hat_idx >= 0 and hat_idx < HAT_LABELS.size():
			return HAT_LABELS[hat_idx]
	elif category == "accessory":
		var accessory_idx: int = ACCESSORY_OPTIONS.find(id)
		if accessory_idx >= 0 and accessory_idx < ACCESSORY_LABELS.size():
			return ACCESSORY_LABELS[accessory_idx]
	return id


func _custom_cosmetic_list(category: String) -> Array[Dictionary]:
	if category == "hat":
		return custom_hats
	return custom_accessories


func find_custom_cosmetic(category: String, id: String) -> Dictionary:
	if id == "":
		return {}
	for item in _custom_cosmetic_list(category):
		if str(item.get("id", "")) == id:
			return item
	return {}


func is_custom_cosmetic(category: String, id: String) -> bool:
	return not find_custom_cosmetic(category, id).is_empty()


func _cosmetic_display_name(category: String, id: String) -> String:
	if id == "":
		return "None"
	if is_builtin_cosmetic(category, id):
		return _builtin_cosmetic_label(category, id)
	var item := find_custom_cosmetic(category, id)
	if item.is_empty():
		return "(missing)"
	var nm := str(item.get("name", "")).strip_edges()
	if nm == "":
		return "(unnamed hat)" if category == "hat" else "(unnamed accessory)"
	return nm


func cosmetic_entries(category: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var ids: Array[String] = HAT_OPTIONS if category == "hat" else ACCESSORY_OPTIONS
	for id in ids:
		if id == "":
			continue
		entries.append({"id": id, "label": _builtin_cosmetic_label(category, id), "builtin": true, "path": ""})
	for item in _custom_cosmetic_list(category):
		var id := str(item.get("id", ""))
		if id == "":
			continue
		entries.append({"id": id, "label": _cosmetic_display_name(category, id), "builtin": false, "path": str(item.get("path", ""))})
	return entries


func cosmetic_entry(category: String, id: String) -> Dictionary:
	if id == "":
		return {}
	if is_builtin_cosmetic(category, id):
		return {"id": id, "label": _builtin_cosmetic_label(category, id), "builtin": true, "path": ""}
	var item := find_custom_cosmetic(category, id)
	if item.is_empty():
		return {}
	return {"id": id, "label": _cosmetic_display_name(category, id), "builtin": false, "path": str(item.get("path", "")), "settings": item.get("settings", {})}


func cosmetic_choice_keys(category: String) -> Array[String]:
	var keys: Array[String] = [""]
	for entry in cosmetic_entries(category):
		keys.append(str(entry["id"]))
	return keys


func cosmetic_choice_labels(category: String) -> Array[String]:
	var labels: Array[String] = ["None"]
	for entry in cosmetic_entries(category):
		labels.append(str(entry["label"]))
	return labels


func hat_keys() -> Array[String]:
	return cosmetic_choice_keys("hat")


func hat_labels() -> Array[String]:
	return cosmetic_choice_labels("hat")


func accessory_keys() -> Array[String]:
	return cosmetic_choice_keys("accessory")


func accessory_labels() -> Array[String]:
	return cosmetic_choice_labels("accessory")


func cosmetic_preview_texture(category: String, id: String) -> Texture2D:
	if category == "hat":
		return _hat_texture(id)
	if category == "accessory":
		return _accessory_texture(id)
	return null


func _cosmetic_draw_scale(tex: Texture2D) -> float:
	# Built-in pixel maps are 16 texels across. Imported images are scaled so
	# their longest side is 16 texels, matching the default cosmetics.
	if tex == null:
		return 1.0
	var longest: float = maxf(float(tex.get_width()), float(tex.get_height()))
	if longest <= 0.0:
		return 1.0
	return float(SLIME_W) / longest


func _invalidate_cosmetic_textures() -> void:
	_hat_textures.clear()
	_accessory_textures.clear()
	_afterimage_textures.clear()
	_silhouette_textures.clear()
	_buff_icon_textures.clear()


func _cosmetic_slug(text: String) -> String:
	var out := ""
	var lower := text.to_lower()
	for i in lower.length():
		var ch := lower.substr(i, 1)
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			out += ch
		elif out != "" and not out.ends_with("_"):
			out += "_"
	while out.ends_with("_"):
		out = out.substr(0, out.length() - 1)
	if out == "":
		out = "item"
	return out


func _cosmetic_id_taken(category: String, id: String) -> bool:
	return is_builtin_cosmetic(category, id) or is_custom_cosmetic(category, id)


func _cosmetic_name_taken(category: String, name_text: String) -> bool:
	var wanted := name_text.strip_edges().to_lower()
	for entry in cosmetic_entries(category):
		if str(entry["label"]).strip_edges().to_lower() == wanted:
			return true
	return false


func add_custom_cosmetic(category: String, image_path: String) -> Dictionary:
	if category != "hat" and category != "accessory":
		return {"ok": false, "message": "Unknown cosmetic type."}
	var path := image_path.strip_edges()
	if path == "" or not FileAccess.file_exists(path):
		return {"ok": false, "message": "Image not found: " + path}
	if texture_for(path) == null:
		return {"ok": false, "message": "Could not load image: " + path}
	var kind_word := "hat" if category == "hat" else "accessory"
	var base_name := path.get_file().get_basename().strip_edges()
	if base_name == "":
		base_name = "Custom " + kind_word
	var display_name := base_name
	var suffix := 2
	while _cosmetic_name_taken(category, display_name):
		display_name = "%s %d" % [base_name, suffix]
		suffix += 1
	var base_id := "custom:" + _cosmetic_slug(display_name)
	var id := base_id
	suffix = 2
	while _cosmetic_id_taken(category, id):
		id = "%s_%d" % [base_id, suffix]
		suffix += 1
	var list := _custom_cosmetic_list(category)
	list.append({"id": id, "name": display_name, "path": path, "settings": {}})
	_invalidate_cosmetic_textures()
	save_config()
	queue_redraw()
	return {"ok": true, "id": id, "name": display_name, "message": "Added custom %s \"%s\"." % [kind_word, display_name]}


func rename_custom_cosmetic(category: String, id: String, new_name: String) -> bool:
	var item := find_custom_cosmetic(category, id)
	if item.is_empty():
		return false
	var clean := new_name.strip_edges()
	if str(item.get("name", "")) == clean:
		return false
	item["name"] = clean
	queue_save_config()
	queue_redraw()
	return true


func set_custom_cosmetic_path(category: String, id: String, path: String) -> bool:
	var item := find_custom_cosmetic(category, id)
	if item.is_empty():
		return false
	var clean := path.strip_edges()
	if str(item.get("path", "")) == clean:
		return false
	item["path"] = clean
	_invalidate_cosmetic_textures()
	queue_save_config()
	queue_redraw()
	return true


func remove_custom_cosmetic(category: String, id: String) -> Dictionary:
	var kind_word := "hat" if category == "hat" else "accessory"
	var plural_word := "hats" if category == "hat" else "accessories"
	if is_builtin_cosmetic(category, id):
		return {"ok": false, "message": "Default %s cannot be removed." % plural_word}
	var list := _custom_cosmetic_list(category)
	for i in list.size():
		if str(list[i].get("id", "")) != id:
			continue
		list.remove_at(i)
		_invalidate_cosmetic_textures()
		for c in characters:
			if category == "hat" and str(c.get("hat", "")) == id:
				c["hat"] = ""
			elif category == "accessory" and str(c.get("accessory", "")) == id:
				c["accessory"] = ""
		save_config()
		queue_redraw()
		return {"ok": true, "message": "Removed custom %s." % kind_word}
	return {"ok": false, "message": "Select a custom %s first." % kind_word}


func _parse_custom_cosmetics(value, category: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if typeof(value) != TYPE_ARRAY:
		return out
	for raw in value:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = raw
		var id := str(item.get("id", "")).strip_edges()
		if id == "" or is_builtin_cosmetic(category, id):
			continue
		var duplicate := false
		for existing in out:
			if str(existing["id"]) == id:
				duplicate = true
				break
		if duplicate:
			continue
		var name_text := str(item.get("name", "")).strip_edges()
		if name_text == "":
			name_text = "Custom hat" if category == "hat" else "Custom accessory"
		var settings = item.get("settings", {})
		if typeof(settings) != TYPE_DICTIONARY:
			settings = {}
		out.append({"id": id, "name": name_text, "path": str(item.get("path", "")), "settings": settings})
	return out


func _apply_custom_cosmetics(data: Dictionary) -> void:
	if data.has("custom_hats"):
		custom_hats = _parse_custom_cosmetics(data["custom_hats"], "hat")
	if data.has("custom_accessories"):
		custom_accessories = _parse_custom_cosmetics(data["custom_accessories"], "accessory")


func _sanitize_character_cosmetics() -> void:
	for c in characters:
		var hat_id := str(c.get("hat", ""))
		if hat_id != "" and not HAT_OPTIONS.has(hat_id) and find_custom_cosmetic("hat", hat_id).is_empty():
			c["hat"] = ""
		var accessory_id := str(c.get("accessory", ""))
		if accessory_id != "" and not ACCESSORY_OPTIONS.has(accessory_id) and find_custom_cosmetic("accessory", accessory_id).is_empty():
			c["accessory"] = ""


func _refresh_slime_cosmetic_options() -> void:
	if _slime_hat_option != null:
		_slime_hat_option.clear()
		for label in hat_labels():
			_slime_hat_option.add_item(label)
	if _slime_accessory_option != null:
		_slime_accessory_option.clear()
		for label in accessory_labels():
			_slime_accessory_option.add_item(label)


func _slime_texture(body: Color, blink: bool, ouch: bool = false, happy: bool = false) -> Texture2D:
	var eye := Color(0, 0, 0)
	var mode := "open"
	if ouch:
		mode = "ouch"
	elif happy:
		mode = "happy"
	elif blink:
		mode = "blink"
	var key := "%s|%s" % [body.to_html(false), mode]
	if _slime_textures.has(key):
		return _slime_textures[key]
	var img := Image.create(SLIME_W, SLIME_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var shade := body.darkened(0.30)
	var hi := body.lightened(0.62)
	var white := Color(1, 1, 1, 1)
	var blush := Color("ff9bb3")
	var mouth := eye.darkened(0.05)
	for y in SLIME_H:
		var row: String = SLIME_ROWS[y]
		for x in SLIME_W:
			var ch := row.substr(x, 1)
			var col := Color(0, 0, 0, 0)
			match ch:
				"B":
					col = body
				"D":
					col = shade
				"H":
					col = hi
				"E":
					col = eye
				"W":
					col = white
				"P":
					col = blush
				"M":
					col = mouth
				_:
					continue
			img.set_pixel(x, y, col)
	if ouch:
		for rx in [4, 10]:
			for yy in range(5, 8):
				for xx in range(rx, rx + 2):
					img.set_pixel(xx, yy, body)
		# > . < pinched eyes
		img.set_pixel(4, 5, eye)
		img.set_pixel(5, 6, eye)
		img.set_pixel(4, 7, eye)
		img.set_pixel(11, 5, eye)
		img.set_pixel(10, 6, eye)
		img.set_pixel(11, 7, eye)
	elif happy:
		for yy in range(5, 8):
			for xx in range(3, 6):
				img.set_pixel(xx, yy, body)
			for xx in range(10, 13):
				img.set_pixel(xx, yy, body)
		# ^ . ^ happy eyes
		img.set_pixel(4, 5, eye)
		img.set_pixel(3, 6, eye)
		img.set_pixel(5, 6, eye)
		img.set_pixel(11, 5, eye)
		img.set_pixel(10, 6, eye)
		img.set_pixel(12, 6, eye)
	elif blink:
		for rx in [4, 10]:
			for yy in range(5, 8):
				for xx in range(rx, rx + 2):
					img.set_pixel(xx, yy, body)
			img.set_pixel(rx, 6, eye)
			img.set_pixel(rx + 1, 6, eye)
	var tex := ImageTexture.create_from_image(img)
	_slime_textures[key] = tex
	return tex


func _character_width(c: Dictionary) -> float:
	var s: float = _character_scale(c)
	var tex: Texture2D = texture_for(str(c["sprite"]))
	if tex != null:
		var h: float = 112.0 * s
		return h * float(tex.get_width()) / float(tex.get_height())
	return SLIME_W * _slime_pixel_size(s)


func _character_height(c: Dictionary) -> float:
	var s: float = _character_scale(c)
	if texture_for(str(c["sprite"])) != null:
		return 112.0 * s
	return SLIME_H * _slime_pixel_size(s)
