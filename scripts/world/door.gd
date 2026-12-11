class_name Door
extends Area2D
## A walk-through room transition, or a locked passage that only talks back.
##
## Place it on top of a doorway drawn in the background art. The player walks
## into the area and, if the optional [member required_direction] matches, the
## target room loads. A door the player spawns inside stays inert until they
## step out of it, so coming back through a door never bounces straight back.
##
## Doors talk to the [code]SceneChanger[/code] autoload to swap rooms.

## Room to load, for example [code]res://scenes/rooms/CaveEntrance.tscn[/code].
@export_file("*.tscn") var target_scene: String = ""
## SpawnPoint name in the target room. Empty uses the room's default spawn.
@export var target_spawn: StringName = &""
## Size of the trigger area in pixels.
@export var area_size: Vector2 = Vector2(90, 50):
	set(value):
		area_size = value
		_apply_area_size()
## When set, the player has to move this way to trigger the door. Use
## [code]Vector2(0, -1)[/code] for a doorway you walk up into.
@export var required_direction: Vector2 = Vector2.ZERO
## When true the door never changes rooms: it only shows [member locked_lines].
@export var locked: bool = false
## Speaker name shown by the locked door. Empty hides the name.
@export var locked_speaker: String = ""
## Lines a locked door shows instead of loading the target room.
@export var locked_lines: PackedStringArray = PackedStringArray()

var _armed: bool = false


func _ready() -> void:
	add_to_group(&"door")
	_apply_area_size()
	body_entered.connect(_on_body_entered)


func _physics_process(_delta: float) -> void:
	if _armed:
		return
	# The player standing in the doorway right after spawning must not
	# re-trigger it, so wait until the area is clear once.
	if not has_overlapping_bodies():
		_armed = true


func _on_body_entered(body: Node2D) -> void:
	if not _armed or is_changing():
		return
	if not body is Player:
		return
	if required_direction != Vector2.ZERO:
		var movement: Vector2 = (body as Player).velocity
		if movement.length() < 1.0:
			return
		if movement.normalized().dot(required_direction.normalized()) < 0.5:
			return

	if locked:
		_show_locked_message()
		return
	SceneChanger.change_room(target_scene, target_spawn)


func is_changing() -> bool:
	return SceneChanger.is_changing


func _show_locked_message() -> void:
	if locked_lines.is_empty():
		return
	var box: DialogueBox = get_tree().get_first_node_in_group(&"dialogue_box") as DialogueBox
	if box == null or box.is_active:
		return
	box.start(locked_speaker, locked_lines)


## Keeps the trigger area in sync with [member area_size], giving every door
## instance its own shape resource instead of editing the shared one.
func _apply_area_size() -> void:
	var shape_node: CollisionShape2D = get_node_or_null("Shape") as CollisionShape2D
	if shape_node == null:
		return
	if shape_node.shape == null:
		shape_node.shape = RectangleShape2D.new()
	elif not shape_node.shape.resource_local_to_scene:
		shape_node.shape = shape_node.shape.duplicate()
	(shape_node.shape as RectangleShape2D).size = area_size
