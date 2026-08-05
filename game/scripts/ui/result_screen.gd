extends Control
## Round result: verdict, animated score count-up, subscores, best/attempts,
## and a NEW BEST celebration when earned.

@onready var _verdict_label: Label = %VerdictLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _color_bar: ProgressBar = %ColorBar
@onready var _position_bar: ProgressBar = %PositionBar
@onready var _exposure_bar: ProgressBar = %ExposureBar
@onready var _color_value: Label = %ColorValue
@onready var _position_value: Label = %PositionValue
@onready var _exposure_value: Label = %ExposureValue
@onready var _best_badge: PanelContainer = %BestBadge
@onready var _stats_label: Label = %StatsLabel
@onready var _again_button: Button = %AgainButton
@onready var _home_button: Button = %HomeButton


func _ready() -> void:
	_again_button.pressed.connect(func() -> void:
		Sfx.play("tap")
		Game.goto_scene(Game.SCENE_BEDROOM))
	_home_button.pressed.connect(func() -> void:
		Sfx.play("tap")
		Game.goto_scene(Game.SCENE_HOME))

	# Sane fallback if the scene is run directly with no round played.
	var r: Dictionary = Game.last_result if not Game.last_result.is_empty() else {
		"score": 0, "color": 0, "position": 0, "exposure": 0,
		"survived": false, "new_best": false,
	}
	var survived: bool = r["survived"]
	_verdict_label.text = "SURVIVED!" if survived else "FOUND!"
	_verdict_label.modulate = Color(0.45, 0.58, 0.42) if survived else Color(0.78, 0.36, 0.24)
	_stats_label.text = "BEST %d   •   ROUNDS %d   •   SURVIVED %d" % [
		Game.best_score, Game.attempts, Game.survives,
	]
	_best_badge.visible = false
	_animate_in(r)


func _animate_in(r: Dictionary) -> void:
	_score_label.text = "0"
	for bar: ProgressBar in [_color_bar, _position_bar, _exposure_bar]:
		bar.value = 0
	_color_value.text = ""
	_position_value.text = ""
	_exposure_value.text = ""

	var tween: Tween = create_tween()
	tween.tween_method(_set_score_text, 0, int(r["score"]), 0.7) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_color_bar, "value", float(r["color"]), 0.5).set_delay(0.25)
	tween.parallel().tween_property(_position_bar, "value", float(r["position"]), 0.5).set_delay(0.4)
	tween.parallel().tween_property(_exposure_bar, "value", float(r["exposure"]), 0.5).set_delay(0.55)
	tween.parallel().tween_callback(func() -> void:
		_color_value.text = str(int(r["color"]))).set_delay(0.5)
	tween.parallel().tween_callback(func() -> void:
		_position_value.text = str(int(r["position"]))).set_delay(0.65)
	tween.parallel().tween_callback(func() -> void:
		_exposure_value.text = str(int(r["exposure"]))).set_delay(0.8)
	if r["new_best"]:
		tween.tween_callback(_pop_best_badge)


func _set_score_text(value: int) -> void:
	_score_label.text = str(value)


func _pop_best_badge() -> void:
	_best_badge.visible = true
	_best_badge.pivot_offset = _best_badge.size * 0.5
	_best_badge.scale = Vector2(0.3, 0.3)
	_best_badge.rotation = -0.12
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_best_badge, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_best_badge, "rotation", 0.04, 0.45) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
