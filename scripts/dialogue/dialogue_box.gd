class_name DialogueBox
extends Control
## Undertale-style dialogue box: white-bordered black panel, typewriter text
## with a per-character blip, speaker name, and a blinking "continue" arrow.
##
## Usage: call [method start] with a speaker and the lines to show. While the
## box is open player input is locked through [GameManager].

signal dialogue_started
signal dialogue_finished

const SFX_BLIP: AudioStream = preload("res://assets/audio/sfx/blip1.wav")
const SFX_ADVANCE: AudioStream = preload("res://assets/audio/sfx/menu_move.wav")
const SFX_CLOSE: AudioStream = preload("res://assets/audio/sfx/menu_select.wav")

const CHARS_PER_SECOND := 34.0
const BLIP_EVERY_N_CHARS := 3
## Ignored for this long after opening, so the key press that started the
## conversation cannot skip the first line.
const INPUT_COOLDOWN := 0.22

@onready var _text: Label = $Panel/Text
@onready var _speaker: Label = $Speaker
@onready var _arrow: BlinkArrow = $Panel/Arrow

var is_active: bool = false

var _lines: PackedStringArray = PackedStringArray()
var _line_index: int = 0
var _revealed_chars: float = 0.0
var _last_blip_char: int = -1
var _input_cooldown: float = 0.0


func _ready() -> void:
	add_to_group(&"dialogue_box")
	hide()


## Opens the box and starts typing the given lines.
func start(speaker: String, lines: PackedStringArray) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_line_index = 0
	_speaker.text = speaker
	is_active = true
	_input_cooldown = INPUT_COOLDOWN
	GameManager.lock_controls()
	show()
	_show_line(0)
	dialogue_started.emit()


func _process(delta: float) -> void:
	if not is_active:
		return
	if _input_cooldown > 0.0:
		_input_cooldown -= delta
	if _is_typing():
		_type_characters(delta)
	else:
		_arrow.set_active(true)


func _unhandled_input(event: InputEvent) -> void:
	if not is_active or _input_cooldown > 0.0:
		return
	var advance: bool = (
		event.is_action_pressed(&"confirm")
		or event.is_action_pressed(&"interact")
		or event.is_action_pressed(&"ui_accept")
	)
	if not advance:
		return
	get_viewport().set_input_as_handled()
	_advance()


func _is_typing() -> bool:
	return _revealed_chars < float(_text.get_total_character_count())


func _type_characters(delta: float) -> void:
	_revealed_chars = minf(
		_revealed_chars + CHARS_PER_SECOND * delta,
		float(_text.get_total_character_count())
	)
	var shown: int = int(_revealed_chars)
	_text.visible_characters = shown
	if shown != _last_blip_char and shown % BLIP_EVERY_N_CHARS == 0:
		_last_blip_char = shown
		AudioManager.play_sfx_varied(SFX_BLIP, -14.0, 0.06)


func _advance() -> void:
	if _is_typing():
		_revealed_chars = float(_text.get_total_character_count())
		_text.visible_characters = -1
		_arrow.set_active(true)
		return
	if _line_index + 1 < _lines.size():
		_line_index += 1
		AudioManager.play_sfx(SFX_ADVANCE, -12.0)
		_show_line(_line_index)
		return
	_close()


func _show_line(index: int) -> void:
	_text.text = _lines[index]
	_text.visible_characters = 0
	_revealed_chars = 0.0
	_last_blip_char = -1
	_arrow.set_active(false)


func _close() -> void:
	is_active = false
	AudioManager.play_sfx(SFX_CLOSE, -14.0)
	hide()
	GameManager.unlock_controls()
	dialogue_finished.emit()
