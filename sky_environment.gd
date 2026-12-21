extends "res://background_environment.gd"

const CLOUD_COUNT := 8
const X_MIN := -0.22
const X_SPAN := 1.44
const SKY_TOP := Color("8ad8ff")
const SKY_BOTTOM := Color("4fb3ea")

var _clouds: Array[Dictionary] = []


func setup(stage_node) -> void:
	super.setup(stage_node)
	_init_clouds()


func _init_clouds() -> void:
	if not _clouds.is_empty():
		return
	var cloud_rng := RandomNumberGenerator.new()
	cloud_rng.seed = 0x5C10D
	for i in CLOUD_COUNT:
		var dir: float = 1.0 if cloud_rng.randf() < 0.5 else -1.0
		var speed: float = cloud_rng.randf_range(0.005, 0.012)
		var cloud_scale: float = cloud_rng.randf_range(0.55, 1.15)
		var y: float = cloud_rng.randf_range(0.12, 0.58)
		# Start each cloud off screen, then pre-age by a random amount so the
		# sky already has clouds drifting through it while still spawning off screen.
		var age: float = cloud_rng.randf_range(0.0, 140.0)
		var x := X_MIN + fposmod(speed * age, X_SPAN)
		if dir < 0.0:
			x = X_MIN + X_SPAN - fposmod(speed * age, X_SPAN)
		_clouds.append({
			"x": x,
			"y": y,
			"dir": dir,
			"speed": speed,
			"scale": cloud_scale,
		})


func update(delta: float, _size: Vector2) -> void:
	if _clouds.is_empty():
		_init_clouds()
	for cloud in _clouds:
		var x: float = float(cloud["x"]) + float(cloud["dir"]) * float(cloud["speed"]) * delta
		if x > X_MIN + X_SPAN:
			x -= X_SPAN
		elif x < X_MIN:
			x += X_SPAN
		cloud["x"] = x


func draw_on(canvas: CanvasItem, size: Vector2) -> void:
	var bands := 16
	for i in bands:
		var t: float = float(i) / float(bands - 1)
		var band_h: float = size.y / float(bands)
		canvas.draw_rect(Rect2(0.0, float(i) * band_h, size.x, band_h + 1.0), SKY_TOP.lerp(SKY_BOTTOM, t))
	var u: float = clampf(size.y / 720.0, 0.6, 2.0)
	for cloud in _clouds:
		var center := Vector2(float(cloud["x"]) * size.x, float(cloud["y"]) * size.y)
		_draw_cloud(canvas, center, u * float(cloud["scale"]))


func _draw_cloud(canvas: CanvasItem, center: Vector2, s: float) -> void:
	var u: float = maxf(2.0, round(4.0 * s))
	var white := Color("ffffff")
	var shade := Color("d9f1ff")
	canvas.draw_rect(Rect2(center.x - 16.0 * u, center.y - 2.0 * u, 32.0 * u, 5.0 * u), white)
	canvas.draw_rect(Rect2(center.x - 10.0 * u, center.y - 6.0 * u, 20.0 * u, 7.0 * u), white)
	canvas.draw_rect(Rect2(center.x - 4.0 * u, center.y - 9.0 * u, 10.0 * u, 6.0 * u), white)
	canvas.draw_rect(Rect2(center.x + 8.0 * u, center.y - 4.0 * u, 6.0 * u, 5.0 * u), white)
	canvas.draw_rect(Rect2(center.x - 14.0 * u, center.y + 1.0 * u, 28.0 * u, 2.0 * u), shade)
