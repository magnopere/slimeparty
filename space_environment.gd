extends "res://background_environment.gd"

const STAR_COUNT := 190
const STAR_COLORS: Array[Color] = [
	Color("ffffff"), Color("ffe8a3"), Color("9ed8ff"), Color("d6c6ff"),
]

var _stars: Array[Dictionary] = []
var _time := 0.0


func setup(stage_node) -> void:
	super.setup(stage_node)
	_init_stars()


func _init_stars() -> void:
	if not _stars.is_empty():
		return
	var star_rng := RandomNumberGenerator.new()
	star_rng.seed = 0x51A7E
	for i in STAR_COUNT:
		var base := 1
		if star_rng.randf() < 0.38:
			base = 2
		_stars.append({
			"x": star_rng.randf(),
			"y": star_rng.randf(),
			"base": base,
			"phase": star_rng.randf_range(0.0, TAU),
			"speed": star_rng.randf_range(0.7, 2.4),
			"color": STAR_COLORS[star_rng.randi() % STAR_COLORS.size()],
		})


func update(delta: float, _size: Vector2) -> void:
	_time += delta


func draw_on(canvas: CanvasItem, size: Vector2) -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("070b18"), true)
	for star in _stars:
		var px: float = float(star["x"]) * size.x
		var py: float = float(star["y"]) * size.y
		var twinkle: float = 0.5 + 0.5 * sin(_time * float(star["speed"]) + float(star["phase"]))
		var sp: int = int(star["base"]) + (1 if twinkle > 0.55 else 0)
		var col: Color = star["color"]
		col.a = 0.45 + 0.55 * twinkle
		var p := Vector2(floor(px), floor(py))
		canvas.draw_rect(Rect2(p, Vector2(sp, sp)), col, true)
		if sp >= 3:
			canvas.draw_rect(Rect2(p.x - sp, p.y + sp * 0.5, sp * 3, 1), col, true)
			canvas.draw_rect(Rect2(p.x + sp * 0.5, p.y - sp, 1, sp * 3), col, true)
