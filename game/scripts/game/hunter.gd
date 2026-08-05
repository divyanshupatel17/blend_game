class_name Hunter
extends Node2D
## The abstract hunter: a tall dark figure with a hat and one big searching
## eye, drawn procedurally. Origin at the feet. The level awaits
## play_sequence(); this script only performs the show.

const BODY_COLOR: Color = Color(0.29, 0.25, 0.33)
const DARK_COLOR: Color = Color(0.21, 0.18, 0.24)
const INK: Color = Color(0.13, 0.11, 0.14)
const CONE_COLOR: Color = Color(0.97, 0.85, 0.55, 0.16)

var _eye_dir: float = 0.0  # -1 looking left .. 1 looking right
var _cone: Polygon2D
var _sb_body: StyleBoxFlat
var _sb_hat: StyleBoxFlat


func _ready() -> void:
	_sb_body = StyleBoxFlat.new()
	_sb_body.set_corner_radius_all(55)
	_sb_hat = StyleBoxFlat.new()
	_sb_hat.set_corner_radius_all(16)
	_cone = Polygon2D.new()
	# Flashlight fan, apex at the eye; rotation 0 points into the room (right).
	_cone.polygon = PackedVector2Array([
		Vector2.ZERO, Vector2(640, -190), Vector2(700, 0), Vector2(640, 190),
	])
	_cone.color = CONE_COLOR
	_cone.position = Vector2(46, -318)
	_cone.modulate.a = 0.0
	add_child(_cone)
	visible = false


## Full scan performance. `target` is the player's world position, `caught`
## decides the ending, `suspense` (0..1) lengthens the suspicious pause.
## Total duration ~4.5–6.5 s.
func play_sequence(target: Vector2, caught: bool, suspense: float) -> void:
	visible = true
	var entry_x: float = position.x
	position.x = entry_x - 420.0
	modulate.a = 0.0

	# Enter with stepped bobs.
	var enter: Tween = create_tween()
	enter.tween_property(self, "modulate:a", 1.0, 0.2)
	for i: int in 4:
		enter.parallel().tween_property(self, "position:x", entry_x - 315.0 + i * 105.0, 0.28) \
			.set_delay(i * 0.28)
		enter.parallel().tween_property(self, "position:y", position.y - 9.0, 0.14) \
			.set_delay(i * 0.28)
		enter.parallel().tween_property(self, "position:y", position.y, 0.14) \
			.set_delay(i * 0.28 + 0.14)
		enter.parallel().tween_callback(Sfx.play.bind("footstep")).set_delay(i * 0.28)
	await enter.finished

	# Flashlight on, sweep right then back left.
	Sfx.play("scan")
	var sweep: Tween = create_tween()
	sweep.tween_property(_cone, "modulate:a", 1.0, 0.25)
	sweep.parallel().tween_method(_set_eye_dir, 0.0, 1.0, 0.3)
	sweep.tween_property(_cone, "rotation", 0.52, 1.1) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sweep.tween_method(_set_eye_dir, 1.0, -1.0, 0.4)
	sweep.tween_property(_cone, "rotation", -0.28, 0.95) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await sweep.finished

	# Suspicious pause: aim the beam straight at the player's spot.
	var aim_angle: float = (target - _cone.global_position).angle()
	var pause: Tween = create_tween()
	pause.tween_property(_cone, "rotation", aim_angle, 0.45) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pause.parallel().tween_method(_set_eye_dir, -1.0, signf(target.x - global_position.x), 0.45)
	pause.tween_interval(lerpf(0.35, 1.3, clampf(suspense, 0.0, 1.0)))
	await pause.finished

	if caught:
		await _play_caught_ending(target)
	else:
		await _play_giveup_ending()


func _play_caught_ending(target: Vector2) -> void:
	# Beam narrows and brightens on the player, hunter leans in.
	var tween: Tween = create_tween()
	tween.tween_property(_cone, "scale", Vector2(1.0, 0.45), 0.22) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_cone, "color", Color(0.97, 0.85, 0.55, 0.34), 0.22)
	tween.parallel().tween_property(self, "position:x",
		position.x + signf(target.x - global_position.x) * 60.0, 0.3)
	await tween.finished


func _play_giveup_ending() -> void:
	# Shrug the beam off, turn around, walk out.
	var tween: Tween = create_tween()
	tween.tween_property(_cone, "rotation", -0.1, 0.3)
	tween.tween_property(_cone, "modulate:a", 0.0, 0.25)
	tween.parallel().tween_method(_set_eye_dir, 1.0, -1.0, 0.3)
	tween.tween_property(self, "scale:x", -absf(scale.x), 0.15)
	for i: int in 3:
		tween.tween_callback(Sfx.play.bind("footstep"))
		tween.tween_property(self, "position:x", position.x - (i + 1) * 130.0, 0.24)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.25)
	await tween.finished
	visible = false


func _set_eye_dir(value: float) -> void:
	_eye_dir = value
	queue_redraw()


func _draw() -> void:
	# Legs
	draw_rect(Rect2(-46, -34, 34, 34), DARK_COLOR)
	draw_rect(Rect2(12, -34, 34, 34), DARK_COLOR)
	# Coat/body
	_sb_body.bg_color = BODY_COLOR
	draw_style_box(_sb_body, Rect2(-76, -292, 152, 262))
	# Head
	draw_circle(Vector2(0, -330), 56.0, BODY_COLOR.lightened(0.06))
	# Searching eye
	var eye_center: Vector2 = Vector2(_eye_dir * 16.0 + 8.0, -334)
	draw_circle(eye_center, 25.0, Color(0.98, 0.96, 0.92))
	draw_circle(eye_center + Vector2(_eye_dir * 11.0, 0), 10.0, INK)
	# Hat
	_sb_hat.bg_color = DARK_COLOR
	draw_style_box(_sb_hat, Rect2(-72, -392, 144, 16))
	draw_style_box(_sb_hat, Rect2(-44, -448, 88, 60))
