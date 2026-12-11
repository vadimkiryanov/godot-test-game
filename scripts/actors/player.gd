class_name Player
extends CharacterBody2D
## Playable character (Undertale-style top-down walker).
##
## Moves on a flat 2D plane with four-direction sprites, a simple walk bob with
## footstep sounds, and an interaction zone used to talk to nearby [Npc]s.
## Input is ignored while [method GameManager.controls_locked] is true.

signal interacted_with(npc: Npc)

const TEXTURE_FRONT: Texture2D = preload("res://assets/generated/kid_front.png")
const TEXTURE_BACK: Texture2D = preload("res://assets/generated/kid_back.png")
const TEXTURE_SIDE: Texture2D = preload("res://assets/generated/kid_side.png")

const SFX_FOOTSTEP_A: AudioStream = preload("res://assets/audio/sfx/footstep_1.wav")
const SFX_FOOTSTEP_B: AudioStream = preload("res://assets/audio/sfx/footstep_2.wav")

const STEP_INTERVAL := 0.18
const STEP_BOB_PIXELS := 2.0

enum Facing { DOWN, UP, LEFT, RIGHT }

@export var move_speed: float = 110.0

var facing: Facing = Facing.DOWN

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _interact_zone: Area2D = $InteractZone

var _sprite_base_y: float = 0.0
var _step_timer: float = 0.0
var _step_up: bool = false


func _ready() -> void:
	add_to_group(&"player")
	_sprite_base_y = _sprite.position.y
	GameManager.register_player(self)
	_apply_facing()


func _physics_process(delta: float) -> void:
	var direction: Vector2 = _read_direction()
	velocity = direction * move_speed
	move_and_slide()
	_update_facing(direction)
	_update_walk(delta, direction)


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.controls_locked():
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"confirm"):
		if _try_interact():
			get_viewport().set_input_as_handled()


## Plays the dialogue of the nearest [Npc] inside the interaction zone.
## Returns true when an NPC was found and started talking.
func _try_interact() -> bool:
	var nearest: Npc = null
	var nearest_distance: float = INF
	for area: Area2D in _interact_zone.get_overlapping_areas():
		var candidate: Node = area.get_parent()
		if candidate is Npc:
			var npc: Npc = candidate as Npc
			var distance: float = global_position.distance_squared_to(npc.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = npc
	if nearest == null:
		return false
	if nearest.interact(self):
		interacted_with.emit(nearest)
		return true
	return false


func _read_direction() -> Vector2:
	if GameManager.controls_locked():
		return Vector2.ZERO
	var direction := Vector2(
		Input.get_axis(&"move_left", &"move_right"),
		Input.get_axis(&"move_up", &"move_down")
	)
	return direction.normalized()


func _update_facing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	var new_facing: Facing = facing
	if absf(direction.x) > absf(direction.y):
		new_facing = Facing.RIGHT if direction.x > 0.0 else Facing.LEFT
	else:
		new_facing = Facing.DOWN if direction.y > 0.0 else Facing.UP
	if new_facing == facing:
		return
	facing = new_facing
	_apply_facing()


func _apply_facing() -> void:
	match facing:
		Facing.DOWN:
			_sprite.texture = TEXTURE_FRONT
			_sprite.flip_h = false
		Facing.UP:
			_sprite.texture = TEXTURE_BACK
			_sprite.flip_h = false
		Facing.LEFT:
			_sprite.texture = TEXTURE_SIDE
			_sprite.flip_h = true
		Facing.RIGHT:
			_sprite.texture = TEXTURE_SIDE
			_sprite.flip_h = false


## Fake two-frame walk cycle: the sprite lifts by a couple of pixels on every
## step and a footstep sound plays.
func _update_walk(delta: float, direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		_step_timer = 0.0
		_step_up = false
		_sprite.position.y = _sprite_base_y
		return
	_step_timer += delta
	if _step_timer >= STEP_INTERVAL:
		_step_timer -= STEP_INTERVAL
		_step_up = not _step_up
		AudioManager.play_sfx_varied(
			SFX_FOOTSTEP_A if _step_up else SFX_FOOTSTEP_B, -16.0, 0.1
		)
	_sprite.position.y = _sprite_base_y - (STEP_BOB_PIXELS if _step_up else 0.0)
