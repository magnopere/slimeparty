extends RefCounted
## Base class for animated stage backgrounds.

var stage


func setup(stage_node) -> void:
	stage = stage_node


func update(_delta: float, _size: Vector2) -> void:
	pass


func draw_on(_canvas: CanvasItem, _size: Vector2) -> void:
	pass


## Override to react to stage events (character_jump, character_land, jump_all, ...).
func on_event(_event_name: String, _data: Dictionary = {}) -> void:
	pass
