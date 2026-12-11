class_name Main
extends Node2D
## First room of the prototype: the Ruins flower chamber.
##
## Starts the music, shows a short control hint, and lets Escape quit the game.

const MUSIC: AudioStream = preload("res://assets/audio/music/ruins_theme.ogg")
const HINT_TEXT := "WASD / стрелки — идти    E или Z — поговорить    Esc — выход"
const HINT_HOLD_SECONDS := 7.0

@onready var _hint: Label = $UI/Hint


func _ready() -> void:
	GameManager.clear_control_locks()
	GameManager.reset_flags()
	AudioManager.play_music(MUSIC, -12.0)
	_show_hint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		get_tree().quit()


func _show_hint() -> void:
	_hint.text = HINT_TEXT
	_hint.modulate.a = 1.0
	var tween: Tween = create_tween()
	tween.tween_interval(HINT_HOLD_SECONDS)
	tween.tween_property(_hint, "modulate:a", 0.0, 1.5)
	tween.tween_callback(_hint.hide)
