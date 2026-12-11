class_name Npc
extends StaticBody2D
## A stationary character the player can talk to.
##
## Carries its own dialogue lines, blocks the player's path, offers an
## [Area2D] the player's interaction zone can detect, and idles with a small
## up-and-down bob so it feels alive.

@export var speaker_name: String = ""
## Lines shown the first time the player talks to this NPC.
@export var first_lines: PackedStringArray = PackedStringArray()
## Shorter lines shown on every following talk. Falls back to [member first_lines].
@export var repeat_lines: PackedStringArray = PackedStringArray()
## Idle bob amplitude in pixels (0 disables the bob).
@export var bob_height: float = 2.0
## Idle bob speed multiplier.
@export var bob_speed: float = 2.0
## When true the bob uses a hop (only up) instead of a full sway.
@export var bob_is_hop: bool = false
## Flips the sprite horizontally.
@export var flip_sprite: bool = false
## Optional sprite override, so one scene can back several different NPCs.
@export var sprite_texture: Texture2D = null
## When set, "already talked to" is remembered in [code]GameManager.flags[/code]
## under this name, so the NPC still greets you briefly after you leave the
## room and come back.
@export var remember_flag: StringName = &""

var has_talked: bool = false

@onready var _sprite: Sprite2D = $Sprite2D

var _sprite_base_y: float = 0.0
var _bob_time: float = 0.0


func _ready() -> void:
	add_to_group(&"interactable")
	if remember_flag != &"" and GameManager.has_flag(remember_flag):
		has_talked = true
	if sprite_texture != null:
		_sprite.texture = sprite_texture
	_sprite.flip_h = flip_sprite
	_sprite_base_y = _sprite.position.y
	_bob_time = randf() * TAU


func _process(delta: float) -> void:
	if is_zero_approx(bob_height):
		return
	_bob_time += delta * bob_speed
	# A hop only goes up; a sway floats both ways.
	var wave: float = absf(sin(_bob_time)) if bob_is_hop else sin(_bob_time)
	_sprite.position.y = _sprite_base_y - wave * bob_height


## Turns towards the talker and opens the dialogue box.
## Returns true when dialogue was actually started.
func interact(talker: Node2D) -> bool:
	if talker != null:
		_sprite.flip_h = talker.global_position.x < global_position.x
	var lines: PackedStringArray = first_lines
	if has_talked and not repeat_lines.is_empty():
		lines = repeat_lines
	if lines.is_empty():
		return false
	var box: Node = get_tree().get_first_node_in_group(&"dialogue_box")
	if box == null:
		push_warning("Npc '%s' found no dialogue box in group 'dialogue_box'." % name)
		return false
	has_talked = true
	if remember_flag != &"":
		GameManager.set_flag(remember_flag)
	(box as DialogueBox).start(speaker_name, lines)
	return true
