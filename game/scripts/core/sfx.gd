extends Node
## Autoload "Sfx": audio + haptic hooks. Final audio assets do not exist yet —
## events whose file is missing are silently skipped, so the game runs mute.
## Drop .ogg files into assets/audio/ with these names to enable sound.

const EVENT_PATHS: Dictionary = {
	"tap": "res://assets/audio/tap.ogg",            # generic button press
	"select": "res://assets/audio/select.ogg",      # body region selected
	"copy": "res://assets/audio/copy.ogg",          # color copied to a region
	"tick": "res://assets/audio/tick.ogg",          # countdown urgency
	"ready": "res://assets/audio/ready.ogg",        # READY confirmed
	"door": "res://assets/audio/door.ogg",          # hunter door cue
	"footstep": "res://assets/audio/footstep.ogg",  # hunter footsteps
	"scan": "res://assets/audio/scan.ogg",          # flashlight sweep
	"survive": "res://assets/audio/survive.ogg",    # round won
	"caught": "res://assets/audio/caught.ogg",      # round lost
}
const PLAYER_POOL_SIZE: int = 4

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	for event: String in EVENT_PATHS:
		var path: String = EVENT_PATHS[event]
		if ResourceLoader.exists(path):
			_streams[event] = load(path)
	for i: int in PLAYER_POOL_SIZE:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func play(event: String) -> void:
	if not Game.sound_on or not _streams.has(event):
		return
	for player: AudioStreamPlayer in _players:
		if not player.playing:
			player.stream = _streams[event]
			player.play()
			return
	# All players busy — steal the first one.
	_players[0].stream = _streams[event]
	_players[0].play()


## Short haptic pulse. No-op on desktop. Used sparingly: button confirm,
## READY, and the caught payoff only.
func vibrate(duration_ms: int) -> void:
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(duration_ms)
