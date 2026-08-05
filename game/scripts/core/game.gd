extends Node
## Autoload "Game": local save data, last round result, and fade transitions.
## Deliberately small — not a framework.

const SAVE_PATH: String = "user://blend_save.json"
const SAVE_VERSION: int = 1
const FADE_TIME: float = 0.18

const SCENE_HOME: String = "res://scenes/ui/home_screen.tscn"
const SCENE_BEDROOM: String = "res://scenes/game/bedroom_level.tscn"
const SCENE_RESULT: String = "res://scenes/ui/result_screen.tscn"
const SCENE_DEVICE_TEST: String = "res://scenes/boot/boot_screen.tscn"

var best_score: int = 0
var attempts: int = 0
var survives: int = 0
var tutorial_done: bool = false
var sound_on: bool = true

## Result of the most recent round, read by the result screen.
## Keys: score, color, position, exposure, survived, new_best (all set together).
var last_result: Dictionary = {}

var _fade_rect: ColorRect
var _transitioning: bool = false


func _ready() -> void:
	load_save()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.16, 0.13, 0.11, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade_rect)
	add_child(layer)


func goto_scene(path: String) -> void:
	if _transitioning:
		return
	_transitioning = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween: Tween = create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, FADE_TIME)
	await tween.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	var out: Tween = create_tween()
	out.tween_property(_fade_rect, "color:a", 0.0, FADE_TIME)
	await out.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false


## Called by the level when a round resolves. Updates stats and persists.
func record_round(score: int, parts: Dictionary, survived: bool) -> void:
	attempts += 1
	if survived:
		survives += 1
	var new_best: bool = score > best_score
	best_score = maxi(best_score, score)
	last_result = {
		"score": score,
		"color": int(parts.get("color", 0)),
		"position": int(parts.get("position", 0)),
		"exposure": int(parts.get("exposure", 0)),
		"survived": survived,
		"new_best": new_best,
	}
	save_game()


func save_game() -> void:
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"best_score": best_score,
		"attempts": attempts,
		"survives": survives,
		"tutorial_done": tutorial_done,
		"sound_on": sound_on,
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Blend: could not write save file (%s)" % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(data))


func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return  # first run — keep defaults
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Blend: could not read save file, using defaults")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Blend: save file malformed, using defaults")
		return
	var data: Dictionary = parsed
	best_score = clampi(_as_int(data.get("best_score"), 0), 0, 100)
	attempts = maxi(0, _as_int(data.get("attempts"), 0))
	survives = clampi(_as_int(data.get("survives"), 0), 0, maxi(attempts, 0))
	tutorial_done = bool(data.get("tutorial_done", false))
	sound_on = bool(data.get("sound_on", true))


## Debug helper (bound to F12 on the home screen in debug builds only).
func reset_save() -> void:
	best_score = 0
	attempts = 0
	survives = 0
	tutorial_done = false
	sound_on = true
	last_result = {}
	save_game()


func _as_int(value: Variant, fallback: int) -> int:
	match typeof(value):
		TYPE_INT: return value
		TYPE_FLOAT: return int(value)
		_: return fallback
