extends Control
## Phase 1 temporary boot/test screen. Proves the foundation works:
## portrait scaling, safe area, mouse + touch input, and basic polish.
## This scene carries no gameplay and will be replaced in later phases.

const PRESS_COOLDOWN_MS: int = 150

var _tap_count: int = 0
var _last_input_kind: String = "None yet"
var _last_press_ms: int = -PRESS_COOLDOWN_MS
var _squash_tween: Tween

@onready var _safe_area: SafeAreaContainer = %SafeArea
@onready var _status_label: Label = %StatusLabel
@onready var _title_label: Label = %TitleLabel
@onready var _subtitle_label: Label = %SubtitleLabel
@onready var _test_button: Button = %TestButton
@onready var _tap_pulse: Control = %TapPulse
@onready var _feedback_label: Label = %FeedbackLabel
@onready var _debug_card: PanelContainer = %DebugCard
@onready var _viewport_label: Label = %ViewportLabel
@onready var _platform_label: Label = %PlatformLabel
@onready var _input_label: Label = %InputLabel
@onready var _safe_area_label: Label = %SafeAreaLabel
@onready var _footer_label: Label = %FooterLabel


func _ready() -> void:
	_test_button.pressed.connect(_on_test_button_pressed)
	get_tree().root.size_changed.connect(_update_device_info)
	_update_device_info()
	_play_entrance()


func _input(event: InputEvent) -> void:
	# Touch is checked first: on Android a tap also produces an emulated
	# mouse event (device == DEVICE_ID_EMULATION), which must not count as mouse.
	if event is InputEventScreenTouch and event.pressed:
		_set_input_kind("Touch")
	elif event is InputEventMouseButton and event.pressed \
			and event.device != InputEvent.DEVICE_ID_EMULATION:
		_set_input_kind("Mouse")


func _set_input_kind(kind: String) -> void:
	if _last_input_kind == kind:
		return
	_last_input_kind = kind
	_update_device_info()


func _on_test_button_pressed() -> void:
	# Guard against duplicate activations from a single physical interaction
	# (e.g. a touch and its emulated mouse event arriving back to back).
	var now: int = Time.get_ticks_msec()
	if now - _last_press_ms < PRESS_COOLDOWN_MS:
		return
	_last_press_ms = now

	_tap_count += 1
	_feedback_label.text = "Input %d confirmed via %s" % [_tap_count, _last_input_kind.to_lower()]
	_update_device_info()
	_play_squash()
	_tap_pulse.play()


func _play_squash() -> void:
	if _squash_tween and _squash_tween.is_valid():
		_squash_tween.kill()
	_test_button.pivot_offset = _test_button.size * 0.5
	_squash_tween = create_tween()
	_squash_tween.tween_property(_test_button, "scale", Vector2(1.06, 0.88), 0.07) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_squash_tween.tween_property(_test_button, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play_entrance() -> void:
	var faders: Array[Control] = [
		_status_label, _title_label, _subtitle_label, _test_button,
		_feedback_label, _debug_card, _footer_label,
	]
	for node: Control in faders:
		node.modulate.a = 0.0

	# Wait one frame so container layout has run and sizes/pivots are valid.
	await get_tree().process_frame
	_title_label.pivot_offset = _title_label.size * 0.5
	_title_label.scale = Vector2(1.08, 1.08)
	_test_button.pivot_offset = _test_button.size * 0.5
	_test_button.scale = Vector2(0.88, 0.88)

	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_status_label, "modulate:a", 1.0, 0.25)
	tween.tween_property(_title_label, "modulate:a", 1.0, 0.3).set_delay(0.05)
	tween.tween_property(_title_label, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_delay(0.05)
	tween.tween_property(_subtitle_label, "modulate:a", 1.0, 0.3).set_delay(0.18)
	tween.tween_property(_test_button, "modulate:a", 1.0, 0.25).set_delay(0.28)
	tween.tween_property(_test_button, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.28)
	tween.tween_property(_feedback_label, "modulate:a", 1.0, 0.25).set_delay(0.4)
	tween.tween_property(_debug_card, "modulate:a", 1.0, 0.3).set_delay(0.45)
	tween.tween_property(_footer_label, "modulate:a", 1.0, 0.3).set_delay(0.5)


func _update_device_info() -> void:
	var canvas_size: Vector2 = get_viewport_rect().size
	var window_size: Vector2i = DisplayServer.window_get_size()
	_viewport_label.text = "Viewport  %d x %d (window %d x %d)" % [
		int(canvas_size.x), int(canvas_size.y), window_size.x, window_size.y,
	]

	var platform: String = OS.get_name()
	var model: String = OS.get_model_name()
	if model != "GenericDevice":
		platform += "  •  " + model
	_platform_label.text = "Platform  " + platform

	_input_label.text = "Input  %s" % _last_input_kind
	_safe_area_label.text = "Safe area  " + _safe_area.get_safe_area_text()
