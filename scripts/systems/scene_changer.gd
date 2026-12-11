extends Node
## Global room switcher, autoloaded as [code]SceneChanger[/code].
##
## Fades the screen to black, swaps the room scene and fades back in, while
## player input stays locked during the change. The name of the [SpawnPoint]
## the next room should place the player at travels in [member next_spawn].

## Emitted right before a room change starts (after the target was validated).
signal room_change_started(scene_path: String)
## Emitted after the new room is loaded and the screen faded in again.
signal room_change_finished(scene_path: String)

const FADE_LAYER := 100
const FADE_OUT_SECONDS := 0.32
const FADE_IN_SECONDS := 0.42
const BOOT_FADE_SECONDS := 0.6

## SpawnPoint name the next room must place the player at. Empty means
## "use the room's default spawn".
var next_spawn: StringName = &""
## True while a room change is in progress.
var is_changing: bool = false

var _fade: ColorRect = null
var _tween: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.clear_control_locks()

	var layer := CanvasLayer.new()
	layer.name = "FadeLayer"
	layer.layer = FADE_LAYER
	add_child(layer)

	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0, 0, 0, 1)
	_fade.anchor_right = 1.0
	_fade.anchor_bottom = 1.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)

	# Fade in from black when the game boots.
	await _fade_to(0.0, BOOT_FADE_SECONDS)


## Loads [param scene_path] and places the player at the given spawn point.
func change_room(scene_path: String, spawn: StringName = &"") -> void:
	if is_changing:
		return
	if not ResourceLoader.exists(scene_path):
		push_error("SceneChanger: scene '%s' does not exist." % scene_path)
		return

	is_changing = true
	next_spawn = spawn
	room_change_started.emit(scene_path)
	GameManager.lock_controls()

	await _fade_to(1.0, FADE_OUT_SECONDS)

	var error: int = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("SceneChanger: change_scene_to_file('%s') failed (%d)." % [scene_path, error])
		await _fade_to(0.0, FADE_IN_SECONDS)
		GameManager.unlock_controls()
		is_changing = false
		return

	# Let the new room run _ready (and place the player) before fading in.
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, FADE_IN_SECONDS)

	GameManager.unlock_controls()
	is_changing = false
	room_change_finished.emit(scene_path)


## Fades the screen to black.
func fade_out(duration: float = FADE_OUT_SECONDS) -> void:
	await _fade_to(1.0, duration)


## Fades the screen back to the room.
func fade_in(duration: float = FADE_IN_SECONDS) -> void:
	await _fade_to(0.0, duration)


func _fade_to(target_alpha: float, duration: float) -> void:
	if _fade == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_fade, "color:a", target_alpha, duration)
	await _tween.finished
