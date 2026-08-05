extends Node2D
## Bedroom round orchestrator: input, hide timer, tutorial, scoring, hunter
## sequence, and handoff to the result screen.
##
## All pointer input is handled here via mouse events — Godot emulates mouse
## from touch on Android by default, so one code path serves both platforms
## with no duplicate activations.

enum Phase { TUTORIAL, HIDING, SCANNING, RESOLVED }

const HIDE_TIME: int = 14
const URGENT_TIME: int = 4
const DRAG_START_DIST: float = 26.0
## Where the character's center may be dragged (keeps the body in the room).
const PLAYER_BOUNDS: Rect2 = Rect2(110, 1050, 860, 560)
const CAMERA_HOME: Vector2 = Vector2(540, 960)

var phase: Phase = Phase.TUTORIAL
var time_left: int = HIDE_TIME

var _pressing: bool = false
var _dragging: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _press_region: String = ""
var _grab_offset: Vector2 = Vector2.ZERO

@onready var _room: BedroomRoom = %Room
@onready var _player: PlayerCharacter = %Player
@onready var _hunter: Hunter = %HunterNode
@onready var _camera: Camera2D = %Camera
@onready var _timer: Timer = %HideTimer
@onready var _time_label: Label = %TimeLabel
@onready var _time_bar: ProgressBar = %TimeBar
@onready var _hint_label: Label = %HintLabel
@onready var _ready_button: Button = %ReadyButton
@onready var _hud_controls: Control = %HudControls
@onready var _tutorial: Control = %TutorialOverlay
@onready var _got_it_button: Button = %GotItButton
@onready var _debug_panel: PanelContainer = %DebugPanel
@onready var _debug_label: Label = %DebugLabel


func _ready() -> void:
	_ready_button.pressed.connect(_on_ready_pressed)
	_got_it_button.pressed.connect(_on_tutorial_done)
	_timer.timeout.connect(_on_second_passed)
	_time_bar.max_value = HIDE_TIME
	_update_time_display()
	_debug_panel.visible = false

	if Game.tutorial_done:
		_tutorial.visible = false
		_start_hiding()
	else:
		_tutorial.visible = true
		_tutorial.modulate.a = 0.0
		create_tween().tween_property(_tutorial, "modulate:a", 1.0, 0.25)


func _on_tutorial_done() -> void:
	Sfx.play("tap")
	Game.tutorial_done = true
	Game.save_game()
	var tween: Tween = create_tween()
	tween.tween_property(_tutorial, "modulate:a", 0.0, 0.2)
	tween.tween_callback(_tutorial.hide)
	_start_hiding()


func _start_hiding() -> void:
	phase = Phase.HIDING
	_timer.start(1.0)
	_set_hint("Tap a body part, then tap something in the room")


# --- Input ---------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if phase == Phase.HIDING:
		_hiding_input(event)
	elif event is InputEventKey and event.pressed and not event.echo:
		_debug_key(event)


func _hiding_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_on_press(get_global_mouse_position())
		else:
			_on_release(get_global_mouse_position())
	elif event is InputEventMouseMotion and _pressing:
		_on_move(get_global_mouse_position())
	elif event is InputEventKey and event.pressed and not event.echo:
		_debug_key(event)


func _on_press(point: Vector2) -> void:
	_pressing = true
	_dragging = false
	_press_pos = point
	_press_region = _player.region_at_point(point)
	if _press_region != "":
		_grab_offset = _player.position - point


func _on_move(point: Vector2) -> void:
	if _press_region == "":
		return
	if not _dragging and point.distance_to(_press_pos) > DRAG_START_DIST:
		_dragging = true
		_player.begin_drag()
	if _dragging:
		var target: Vector2 = point + _grab_offset
		_player.position = target.clamp(
			PLAYER_BOUNDS.position, PLAYER_BOUNDS.end)


func _on_release(point: Vector2) -> void:
	if not _pressing:
		return
	_pressing = false
	if _dragging:
		_dragging = false
		_player.end_drag()
	elif _press_region != "":
		_player.set_selected_region(_press_region)
		Sfx.play("select")
		_set_hint("Now tap a surface to copy its color")
	else:
		_try_copy_surface(point)
	_refresh_debug()


func _try_copy_surface(point: Vector2) -> void:
	var surface: CamoSurface = null
	for i: int in range(_room.surfaces.size() - 1, -1, -1):
		var s: CamoSurface = _room.surfaces[i]
		if s.selectable and s.has_world_point(point):
			surface = s
			break
	if surface == null:
		return
	if _player.selected_region == "":
		_set_hint("Tap a body part first")
		return
	_player.blend_region(_player.selected_region, surface.game_color)
	surface.flash_selected()
	Sfx.play("copy")


func _set_hint(text: String) -> void:
	_hint_label.text = text


# --- Timer -----------------------------------------------------------------------

func _on_second_passed() -> void:
	time_left -= 1
	_update_time_display()
	if time_left <= 0:
		_begin_scan()
	elif time_left <= URGENT_TIME:
		Sfx.play("tick")
		var tween: Tween = create_tween()
		_time_label.pivot_offset = _time_label.size * 0.5
		tween.tween_property(_time_label, "scale", Vector2(1.25, 1.25), 0.1)
		tween.tween_property(_time_label, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _update_time_display() -> void:
	_time_label.text = str(maxi(time_left, 0))
	var urgent: bool = time_left <= URGENT_TIME
	_time_label.modulate = Color(0.85, 0.42, 0.26) if urgent else Color.WHITE
	create_tween().tween_property(_time_bar, "value", float(time_left), 0.4)


func _on_ready_pressed() -> void:
	Sfx.play("ready")
	Sfx.vibrate(30)
	_begin_scan()


# --- Hunter phase -----------------------------------------------------------------

func _begin_scan() -> void:
	if phase != Phase.HIDING:
		return
	phase = Phase.SCANNING
	_timer.stop()
	_pressing = false
	if _dragging:
		_dragging = false
		_player.end_drag()
	_player.set_selected_region("")
	var hud_out: Tween = create_tween()
	hud_out.tween_property(_hud_controls, "modulate:a", 0.0, 0.25)
	hud_out.tween_callback(_hud_controls.hide)

	# Deterministic outcome, computed before the show starts.
	var result: Dictionary = CamoScore.evaluate(_player, _room.surfaces)
	_run_hunter_sequence(result)


func _run_hunter_sequence(result: Dictionary) -> void:
	await get_tree().create_timer(0.45).timeout  # beat of silence
	Sfx.play("door")
	_room.play_door_cue()
	await get_tree().create_timer(0.55).timeout
	_player.start_nervous()

	# Lower scores read as more suspicious: the beam lingers longer.
	var suspense: float = clampf((88.0 - result["score"]) / 30.0, 0.0, 1.0)
	await _hunter.play_sequence(_player.global_position, not result["survived"], suspense)
	_resolve(result)


func _resolve(result: Dictionary) -> void:
	phase = Phase.RESOLVED
	var survived: bool = result["survived"]
	if survived:
		Sfx.play("survive")
		_player.celebrate()
		_camera_focus(1.06, 0.12)
	else:
		Sfx.play("caught")
		Sfx.vibrate(60)
		_player.play_caught()
		_camera_focus(1.16, 0.35)
		_camera_shake()
	_refresh_debug()
	await get_tree().create_timer(1.5 if survived else 1.7).timeout
	Game.record_round(result["score"], result, survived)
	Game.goto_scene(Game.SCENE_RESULT)


func _camera_focus(zoom: float, pull: float) -> void:
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_camera, "zoom", Vector2(zoom, zoom), 0.35) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_camera, "position",
		CAMERA_HOME.lerp(_player.position, pull), 0.35) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _camera_shake() -> void:
	var tween: Tween = create_tween()
	var offsets: Array[Vector2] = [
		Vector2(9, -6), Vector2(-8, 5), Vector2(6, 4), Vector2(-4, -3), Vector2.ZERO,
	]
	for offset: Vector2 in offsets:
		tween.tween_property(_camera, "offset", offset, 0.05)


# --- Debug (development builds only) ------------------------------------------------

func _debug_key(event: InputEventKey) -> void:
	if not OS.is_debug_build():
		return
	if event.keycode == KEY_F10:
		_debug_panel.visible = not _debug_panel.visible
		_refresh_debug()


func _refresh_debug() -> void:
	if not _debug_panel.visible:
		return
	var result: Dictionary = CamoScore.evaluate(_player, _room.surfaces)
	_debug_label.text = "phase %s\nselected %s\npos %s\nscore %d (c%d p%d e%d)" % [
		Phase.keys()[phase], _player.selected_region,
		_player.position.round(), result["score"],
		result["color"], result["position"], result["exposure"],
	]
