class_name Room
extends Node2D
## Shared behaviour of every playable room.
##
## A room owns its background, walls, doors and NPCs, starts its own music,
## places the player at the right [SpawnPoint] and shows an optional hint.
## Rooms are plain scenes with this script on the root; use [code]doors[/code]
## to move between them.

## Music loop played while the room is loaded.
@export var music: AudioStream = null
@export var music_volume_db: float = -12.0
## SpawnPoint used when the room loads without a pending room change.
@export var default_spawn: StringName = &""
## Hint shown for a few seconds after the room loads. Empty hides the label.
@export_multiline var hint: String = ""
@export var hint_seconds: float = 7.0

@onready var _hint_label: Label = get_node_or_null("UI/Hint") as Label


func _ready() -> void:
	if music != null:
		AudioManager.play_music(music, music_volume_db)
	_place_player()
	_update_hint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		get_tree().quit()


## Moves the player to the SpawnPoint requested by the door it came through.
func _place_player() -> void:
	var wanted: StringName = SceneChanger.next_spawn
	if wanted == &"":
		wanted = default_spawn
	SceneChanger.next_spawn = &""
	if wanted == &"":
		return
	var player: Player = GameManager.player
	if player == null:
		return
	var marker: SpawnPoint = find_spawn(wanted)
	if marker == null:
		push_warning("Room '%s' has no SpawnPoint named '%s'." % [name, wanted])
		return
	player.global_position = marker.global_position


## Finds a SpawnPoint by name in this room.
func find_spawn(spawn_name: StringName) -> SpawnPoint:
	for child in get_children():
		if child is SpawnPoint and (child as SpawnPoint).spawn_name == spawn_name:
			return child as SpawnPoint
	return null


func _update_hint() -> void:
	if _hint_label == null:
		return
	if hint.is_empty():
		_hint_label.hide()
		return
	_hint_label.text = hint
	_hint_label.modulate.a = 1.0
	_hint_label.show()
	var tween: Tween = create_tween()
	tween.tween_interval(hint_seconds)
	tween.tween_property(_hint_label, "modulate:a", 0.0, 1.5)
	tween.tween_callback(_hint_label.hide)
