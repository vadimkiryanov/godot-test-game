extends Node
## Global audio helper, autoloaded as [code]AudioManager[/code].
##
## Plays one looping music track and a small pool of one-shot sound effects.
## Dedicated [code]Music[/code] and [code]SFX[/code] audio buses are created at
## runtime when missing, so the project needs no bus layout resource.

const SFX_POOL_SIZE = 8

const BUS_MUSIC = &"Music"
const BUS_SFX = &"SFX"

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0

var _current_music: AudioStream = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = BUS_MUSIC
	add_child(_music_player)

	for i in SFX_POOL_SIZE:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SfxPlayer%d" % i
		player.bus = BUS_SFX
		add_child(player)
		_sfx_players.append(player)


## Starts looping music. Calling it again with the same stream does nothing.
func play_music(stream: AudioStream, volume_db: float = -8.0) -> void:
	if stream == null or stream == _current_music and _music_player.playing:
		return
	_current_music = stream
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()


## Stops the current music track.
func stop_music() -> void:
	_current_music = null
	_music_player.stop()


## Plays a one-shot sound effect on the next free pooled player.
func play_sfx(stream: AudioStream, volume_db: float = -6.0, pitch_scale: float = 1.0) -> void:
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.play()


## Plays a one-shot sound effect with a small random pitch variation, which
## keeps repeated sounds such as dialogue blips from feeling robotic.
func play_sfx_varied(stream: AudioStream, volume_db: float = -6.0, spread: float = 0.08) -> void:
	play_sfx(stream, volume_db, randf_range(1.0 - spread, 1.0 + spread))


## Sets the music volume in decibels (0 is full volume, -80 is silent).
func set_music_volume_db(volume_db: float) -> void:
	var bus: int = AudioServer.get_bus_index(BUS_MUSIC)
	if bus != -1:
		AudioServer.set_bus_volume_db(bus, volume_db)


## Sets the sound effect volume in decibels (0 is full volume, -80 is silent).
func set_sfx_volume_db(volume_db: float) -> void:
	var bus: int = AudioServer.get_bus_index(BUS_SFX)
	if bus != -1:
		AudioServer.set_bus_volume_db(bus, volume_db)


func _ensure_buses() -> void:
	for bus_name in [BUS_MUSIC, BUS_SFX]:
		if AudioServer.get_bus_index(bus_name) != -1:
			continue
		AudioServer.add_bus()
		var index: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, &"Master")
