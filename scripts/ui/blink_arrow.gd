class_name BlinkArrow
extends Control
## Small hand-drawn triangle used as the "press to continue" indicator.
## Drawn in code because the default project font has no arrow glyphs.

@export var color: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var blink_speed: float = 5.0

var _is_active: bool = false
var _time: float = 0.0


func set_active(active: bool) -> void:
	_is_active = active
	visible = active
	_time = 0.0
	modulate.a = 1.0


func _process(delta: float) -> void:
	if not _is_active:
		return
	_time += delta
	modulate.a = 0.25 + 0.75 * (0.5 + 0.5 * sin(_time * blink_speed))


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var points := PackedVector2Array([
		Vector2(0.0, h * 0.28),
		Vector2(w, h * 0.28),
		Vector2(w * 0.5, h * 0.82),
	])
	draw_colored_polygon(points, color)
