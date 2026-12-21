extends RefCounted
## Windows 95 style Theme and tiny 9-slice texture generators for the control panel.

const FACE := Color("c0c0c0")
const LIGHT := Color("e8e8e8")
const WHITE := Color("ffffff")
const SHADOW := Color("a4a4a4")
const OUTER_SHADE := Color("8e8e8e")
const DARK := Color("000000")
const NAVY := Color("000080")
const TEXT := Color("000000")
const DISABLED := Color("808080")


static func _bevel_image(w: int, h: int, fill: Color, outer_tl: Color, inner_tl: Color, inner_br: Color, outer_br: Color) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(fill)
	for x in w:
		img.set_pixel(x, 0, outer_tl)
		img.set_pixel(x, 1, inner_tl)
		img.set_pixel(x, h - 2, inner_br)
		img.set_pixel(x, h - 1, outer_br)
	for y in h:
		img.set_pixel(0, y, outer_tl)
		img.set_pixel(1, y, inner_tl)
		img.set_pixel(w - 2, y, inner_br)
		img.set_pixel(w - 1, y, outer_br)
	return img


static func _raised_tex(fill: Color = FACE, w: int = 8, h: int = 8) -> ImageTexture:
	return ImageTexture.create_from_image(_bevel_image(w, h, fill, WHITE, LIGHT, SHADOW, OUTER_SHADE))


static func _sunken_tex(fill: Color = WHITE, w: int = 8, h: int = 8) -> ImageTexture:
	return ImageTexture.create_from_image(_bevel_image(w, h, fill, SHADOW, OUTER_SHADE, LIGHT, WHITE))


static func _tex_box(tex: Texture2D, cl: int = 0, ct: int = 0, cr: int = 0, cb: int = 0, margin: int = 2) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = margin
	sb.texture_margin_right = margin
	sb.texture_margin_top = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = cl
	sb.content_margin_right = cr
	sb.content_margin_top = ct
	sb.content_margin_bottom = cb
	return sb


static func raised_box(cl: int = 11, ct: int = 6, cr: int = 11, cb: int = 6, fill: Color = FACE) -> StyleBoxTexture:
	return _tex_box(_raised_tex(fill), cl, ct, cr, cb)


static func sunken_box(cl: int = 7, ct: int = 4, cr: int = 7, cb: int = 4, fill: Color = WHITE) -> StyleBoxTexture:
	return _tex_box(_sunken_tex(fill), cl, ct, cr, cb)


static func frame_box() -> StyleBoxTexture:
	return _tex_box(_raised_tex(FACE), 5, 5, 5, 5)


static func flat_box(color: Color, cl: int = 0, ct: int = 0, cr: int = 0, cb: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.anti_aliasing = false
	sb.content_margin_left = cl
	sb.content_margin_right = cr
	sb.content_margin_top = ct
	sb.content_margin_bottom = cb
	return sb


static func empty_box(cl: int = 0, ct: int = 0, cr: int = 0, cb: int = 0) -> StyleBoxEmpty:
	var sb := StyleBoxEmpty.new()
	sb.content_margin_left = cl
	sb.content_margin_right = cr
	sb.content_margin_top = ct
	sb.content_margin_bottom = cb
	return sb


static func _checkbox_tex(checked: bool, disabled: bool = false) -> ImageTexture:
	var s := 17
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(WHITE if not disabled else FACE)
	var outer := SHADOW if not disabled else LIGHT
	var inner := OUTER_SHADE if not disabled else SHADOW
	var light := LIGHT
	var white := WHITE if not disabled else LIGHT
	for x in s:
		img.set_pixel(x, 0, outer)
		img.set_pixel(x, 1, inner)
		img.set_pixel(x, s - 2, light)
		img.set_pixel(x, s - 1, white)
	for y in s:
		img.set_pixel(0, y, outer)
		img.set_pixel(1, y, inner)
		img.set_pixel(s - 2, y, light)
		img.set_pixel(s - 1, y, white)
	if checked:
		var col := DARK if not disabled else SHADOW
		var pts: Array[Vector2i] = [
			Vector2i(4, 8), Vector2i(5, 9), Vector2i(6, 10), Vector2i(7, 11),
			Vector2i(8, 12), Vector2i(9, 11), Vector2i(10, 10), Vector2i(11, 9),
			Vector2i(12, 8), Vector2i(13, 7),
		]
		for p in pts:
			for dx in 2:
				for dy in 2:
					var xx := p.x + dx
					var yy := p.y + dy
					if xx >= 0 and xx < s and yy >= 0 and yy < s:
						img.set_pixel(xx, yy, col)
	return ImageTexture.create_from_image(img)


static func _arrow_tex() -> ImageTexture:
	var size := 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for c in 6:
		var half := 5 - c
		for x in range(8 - half, 8 + half + 1):
			img.set_pixel(x, 4 + c, DARK)
	return ImageTexture.create_from_image(img)


static func _scroll_arrow_tex(direction: int) -> ImageTexture:
	# direction: 0 = down, 1 = up, 2 = left, 3 = right
	var s := 22
	var img := _bevel_image(s, s, FACE, WHITE, LIGHT, SHADOW, OUTER_SHADE)
	for c in 6:
		if direction == 0:
			var half := 5 - c
			for x in range(11 - half, 11 + half + 1):
				img.set_pixel(x, 8 + c, DARK)
		elif direction == 1:
			var half := 5 - c
			for x in range(11 - half, 11 + half + 1):
				img.set_pixel(x, 13 - c, DARK)
		elif direction == 2:
			var half := c
			for y in range(11 - half, 11 + half + 1):
				img.set_pixel(8 + c, y, DARK)
		else:
			var half := c
			for y in range(11 - half, 11 + half + 1):
				img.set_pixel(13 - c, y, DARK)
	return ImageTexture.create_from_image(img)


static func _grabber_tex() -> ImageTexture:
	return ImageTexture.create_from_image(_bevel_image(14, 24, FACE, WHITE, LIGHT, SHADOW, OUTER_SHADE))


static func build_theme() -> Theme:
	var t := Theme.new()
	var font := FontFile.new()
	font.load_dynamic_font("res://fonts/ChiKareGo.ttf")
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	t.default_font = font
	t.default_font_size = 16

	var btn_normal := raised_box(11, 6, 11, 6)
	var btn_pressed := sunken_box(12, 7, 10, 5, FACE)
	var field := sunken_box(7, 4, 7, 4, WHITE)
	var empty := empty_box()

	# ---- Label ----
	t.set_color("font_color", "Label", TEXT)

	# ---- Buttons ----
	for type_name in ["Button", "OptionButton", "ColorPickerButton"]:
		t.set_stylebox("normal", type_name, btn_normal)
		t.set_stylebox("hover", type_name, btn_normal)
		t.set_stylebox("pressed", type_name, btn_pressed)
		t.set_stylebox("hover_pressed", type_name, btn_pressed)
		t.set_stylebox("disabled", type_name, btn_normal)
		t.set_stylebox("focus", type_name, empty)
		t.set_color("font_color", type_name, TEXT)
		t.set_color("font_hover_color", type_name, TEXT)
		t.set_color("font_pressed_color", type_name, TEXT)
		t.set_color("font_hover_pressed_color", type_name, TEXT)
		t.set_color("font_focus_color", type_name, TEXT)
		t.set_color("font_disabled_color", type_name, DISABLED)
	t.set_constant("h_separation", "Button", 6)
	t.set_icon("arrow", "OptionButton", _arrow_tex())
	t.set_constant("arrow_margin", "OptionButton", 8)

	# ---- CheckBox ----
	t.set_icon("unchecked", "CheckBox", _checkbox_tex(false))
	t.set_icon("checked", "CheckBox", _checkbox_tex(true))
	t.set_icon("unchecked_disabled", "CheckBox", _checkbox_tex(false, true))
	t.set_icon("checked_disabled", "CheckBox", _checkbox_tex(true, true))
	t.set_icon("radio_unchecked", "CheckBox", _checkbox_tex(false))
	t.set_icon("radio_checked", "CheckBox", _checkbox_tex(true))
	t.set_icon("radio_unchecked_disabled", "CheckBox", _checkbox_tex(false, true))
	t.set_icon("radio_checked_disabled", "CheckBox", _checkbox_tex(true, true))
	t.set_stylebox("normal", "CheckBox", empty_box(0, 3, 0, 3))
	t.set_stylebox("hover", "CheckBox", empty_box(0, 3, 0, 3))
	t.set_stylebox("pressed", "CheckBox", empty_box(0, 3, 0, 3))
	t.set_stylebox("hover_pressed", "CheckBox", empty_box(0, 3, 0, 3))
	t.set_stylebox("disabled", "CheckBox", empty_box(0, 3, 0, 3))
	t.set_stylebox("focus", "CheckBox", empty)
	t.set_color("font_color", "CheckBox", TEXT)
	t.set_color("font_hover_color", "CheckBox", TEXT)
	t.set_color("font_pressed_color", "CheckBox", TEXT)
	t.set_color("font_hover_pressed_color", "CheckBox", TEXT)
	t.set_color("font_focus_color", "CheckBox", TEXT)
	t.set_color("font_disabled_color", "CheckBox", DISABLED)
	t.set_constant("h_separation", "CheckBox", 9)

	# ---- LineEdit ----
	t.set_stylebox("normal", "LineEdit", field)
	t.set_stylebox("focus", "LineEdit", field)
	t.set_stylebox("read_only", "LineEdit", field)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("font_selected_color", "LineEdit", WHITE)
	t.set_color("font_placeholder_color", "LineEdit", SHADOW)
	t.set_color("font_uneditable_color", "LineEdit", DISABLED)
	t.set_color("caret_color", "LineEdit", TEXT)
	t.set_color("selection_color", "LineEdit", NAVY)

	# ---- ItemList ----
	t.set_stylebox("panel", "ItemList", sunken_box(5, 3, 5, 3, WHITE))
	t.set_stylebox("focus", "ItemList", empty)
	t.set_stylebox("selected", "ItemList", flat_box(NAVY, 5, 2, 5, 2))
	t.set_stylebox("selected_focus", "ItemList", flat_box(NAVY, 5, 2, 5, 2))
	t.set_stylebox("hovered", "ItemList", flat_box(Color("d6d6d6"), 5, 2, 5, 2))
	t.set_stylebox("hovered_selected", "ItemList", flat_box(NAVY, 5, 2, 5, 2))
	t.set_stylebox("hovered_selected_focus", "ItemList", flat_box(NAVY, 5, 2, 5, 2))
	t.set_stylebox("cursor", "ItemList", empty)
	t.set_stylebox("cursor_unfocused", "ItemList", empty)
	t.set_color("font_color", "ItemList", TEXT)
	t.set_color("font_selected_color", "ItemList", WHITE)
	t.set_color("font_hovered_color", "ItemList", TEXT)
	t.set_color("font_hovered_selected_color", "ItemList", WHITE)
	t.set_color("guide_color", "ItemList", SHADOW)

	# ---- ScrollBars ----
	for bar in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", bar, sunken_box(0, 0, 0, 0, FACE))
		t.set_stylebox("scroll_focus", bar, sunken_box(0, 0, 0, 0, FACE))
		t.set_stylebox("grabber", bar, raised_box(0, 0, 0, 0))
		t.set_stylebox("grabber_highlight", bar, raised_box(0, 0, 0, 0))
		t.set_stylebox("grabber_pressed", bar, sunken_box(0, 0, 0, 0, FACE))
		if bar == "VScrollBar":
			t.set_icon("increment", bar, _scroll_arrow_tex(0))
			t.set_icon("increment_highlight", bar, _scroll_arrow_tex(0))
			t.set_icon("increment_pressed", bar, _scroll_arrow_tex(0))
			t.set_icon("decrement", bar, _scroll_arrow_tex(1))
			t.set_icon("decrement_highlight", bar, _scroll_arrow_tex(1))
			t.set_icon("decrement_pressed", bar, _scroll_arrow_tex(1))
		else:
			t.set_icon("increment", bar, _scroll_arrow_tex(3))
			t.set_icon("increment_highlight", bar, _scroll_arrow_tex(3))
			t.set_icon("increment_pressed", bar, _scroll_arrow_tex(3))
			t.set_icon("decrement", bar, _scroll_arrow_tex(2))
			t.set_icon("decrement_highlight", bar, _scroll_arrow_tex(2))
			t.set_icon("decrement_pressed", bar, _scroll_arrow_tex(2))

	# ---- Sliders ----
	t.set_stylebox("slider", "HSlider", sunken_box(0, 5, 0, 5, FACE))
	t.set_stylebox("grabber_area", "HSlider", empty)
	t.set_stylebox("grabber_area_highlight", "HSlider", empty)
	var grabber := _grabber_tex()
	t.set_icon("grabber", "HSlider", grabber)
	t.set_icon("grabber_highlight", "HSlider", grabber)
	t.set_icon("grabber_disabled", "HSlider", grabber)
	t.set_constant("grabber_offset", "HSlider", 0)

	# ---- Popups / menus ----
	t.set_stylebox("panel", "PopupMenu", raised_box(4, 4, 4, 4))
	t.set_stylebox("hover", "PopupMenu", flat_box(NAVY, 6, 2, 6, 2))
	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", WHITE)
	t.set_color("font_disabled_color", "PopupMenu", DISABLED)
	t.set_color("font_accelerator_color", "PopupMenu", SHADOW)
	t.set_color("font_separator_color", "PopupMenu", SHADOW)
	t.set_constant("v_separation", "PopupMenu", 7)
	t.set_constant("h_separation", "PopupMenu", 6)
	t.set_stylebox("panel", "PopupPanel", raised_box(6, 6, 6, 6))
	t.set_stylebox("panel", "TooltipPanel", raised_box(6, 3, 6, 3))
	t.set_color("font_color", "TooltipLabel", TEXT)

	# ---- Separators ----
	var sep := StyleBoxLine.new()
	sep.color = SHADOW
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)

	return t
