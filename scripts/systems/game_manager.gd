extends Node
## Global game state for the Undertale-style prototype.
##
## Autoloaded as [code]GameManager[/code]. It keeps a reference to the active
## player, lets any system temporarily block player input (dialogue, menus),
## and stores one-shot story flags so triggers only fire once.

## Emitted when a player node registers itself (see [method register_player]).
signal player_registered(new_player: Node2D)

## Emitted when the first control lock is taken or the last one is released.
signal controls_lock_changed(locked: bool)

## Reference to the player currently in the room, if any.
var player: Node2D = null

## One-shot story flags, for example [code]&"met_flower"[/code].
var flags: Dictionary = {}

var _control_locks: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## True while at least one system has locked player input.
func controls_locked() -> bool:
	return _control_locks > 0


## Registers the room's player so other systems can reach it.
func register_player(new_player: Node2D) -> void:
	player = new_player
	player_registered.emit(new_player)


## Blocks player input. Every call must be paired with [method unlock_controls].
func lock_controls() -> void:
	_control_locks += 1
	if _control_locks == 1:
		controls_lock_changed.emit(true)


## Releases a single control lock.
func unlock_controls() -> void:
	_control_locks = maxi(0, _control_locks - 1)
	if _control_locks == 0:
		controls_lock_changed.emit(false)


## Releases every control lock, for example when a room is reloaded.
func clear_control_locks() -> void:
	if _control_locks == 0:
		return
	_control_locks = 0
	controls_lock_changed.emit(false)


## Raises a one-shot flag.
func set_flag(flag_name: StringName) -> void:
	flags[flag_name] = true


## True if the given one-shot flag was already raised.
func has_flag(flag_name: StringName) -> bool:
	return flags.has(flag_name)


## Clears every story flag.
func reset_flags() -> void:
	flags.clear()
