class_name PlayerCharacter
extends Node2D
## The cute pale mascot. Entirely procedural: shapes are drawn in _draw from
## local-space constants, animations are tween-driven parameters. Origin is
## the torso center so Node2D scale reads as body squash/stretch.
##
## The character does NOT handle input itself — the level owns all input and
## calls region_at_point / set_selected_region / blend_region / begin_drag etc.

const REGIONS: Array[String] = ["head", "torso", "arms", "legs"]

# Local-space geometry (origin = torso center). Total height ~306 px.
const HEAD_CENTER: Vector2 = Vector2(0, -118)
const HEAD_RADIUS: float = 58.0
const TORSO_RECT: Rect2 = Rect2(-58, -62, 116, 134)
const LEFT_ARM_RECT: Rect2 = Rect2(-92, -40, 30, 96)
const RIGHT_ARM_RECT: Rect2 = Rect2(62, -40, 30, 96)
const LEFT_LEG_RECT: Rect2 = Rect2(-46, 68, 38, 60)
const RIGHT_LEG_RECT: Rect2 = Rect2(8, 68, 38, 60)

const INK: Color = Color(0.227, 0.196, 0.169)
const SELECT_COLOR: Color = Color(1.0, 0.98, 0.94)

## Current gameplay colors per region — read by CamoScore.
var region_colors: Dictionary = {
	"head": Color(0.945, 0.902, 0.827),
	"torso": Color(0.929, 0.875, 0.788),
	"arms": Color(0.914, 0.855, 0.761),
	"legs": Color(0.898, 0.835, 0.737),
}

var selected_region: String = ""

# Animation parameters (tween-driven; each change triggers one redraw).
var _eye_open: float = 1.0
var _select_pulse: float = 0.0
var _nervous_phase: float = -1.0  # < 0 means calm
var _arms_lift: float = 0.0
var _dead_eyes: bool = false

var _blink_timer: Timer
var _breath_tween: Tween
var _pulse_tween: Tween
var _sb_torso: StyleBoxFlat
var _sb_arm: StyleBoxFlat
var _sb_leg: StyleBoxFlat


func _ready() -> void:
	_sb_torso = _make_stylebox(42)
	_sb_arm = _make_stylebox(15)
	_sb_leg = _make_stylebox(17)
	_blink_timer = Timer.new()
	_blink_timer.one_shot = true
	_blink_timer.timeout.connect(_blink)
	add_child(_blink_timer)
	_schedule_blink()
	_start_breathing()


func _make_stylebox(radius: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.set_corner_radius_all(radius)
	sb.border_color = Color(INK, 0.16)
	sb.set_border_width_all(3)
	return sb


# --- Region queries (world space) -------------------------------------------

## Which body region is under a world point ("" if none). Head wins over
## torso, arms are outside the torso, legs are below it.
func region_at_point(world_point: Vector2) -> String:
	var p: Vector2 = to_local(world_point)
	if p.distance_to(HEAD_CENTER) <= HEAD_RADIUS + 10.0:
		return "head"
	if LEFT_ARM_RECT.grow(8).has_point(p) or RIGHT_ARM_RECT.grow(8).has_point(p):
		return "arms"
	if TORSO_RECT.grow(6).has_point(p):
		return "torso"
	if LEFT_LEG_RECT.grow(8).has_point(p) or RIGHT_LEG_RECT.grow(8).has_point(p):
		return "legs"
	return ""


## True if the point is anywhere on the body (used to start drags).
func body_has_point(world_point: Vector2) -> bool:
	return region_at_point(world_point) != ""


## Per-region world-space points sampled by the color-match score.
func get_region_sample_points() -> Dictionary:
	return {
		"head": [to_global(HEAD_CENTER)],
		"torso": [to_global(TORSO_RECT.get_center())],
		"arms": [to_global(LEFT_ARM_RECT.get_center()), to_global(RIGHT_ARM_RECT.get_center())],
		"legs": [to_global(LEFT_LEG_RECT.get_center()), to_global(RIGHT_LEG_RECT.get_center())],
	}


## World-space outline points sampled by the exposure score.
func get_silhouette_points() -> Array:
	var locals: Array[Vector2] = [
		HEAD_CENTER + Vector2(0, -HEAD_RADIUS),
		HEAD_CENTER + Vector2(-HEAD_RADIUS, 0),
		HEAD_CENTER + Vector2(HEAD_RADIUS, 0),
		Vector2(LEFT_ARM_RECT.position.x, 10),
		Vector2(RIGHT_ARM_RECT.end.x, 10),
		Vector2(TORSO_RECT.position.x, -40),
		Vector2(TORSO_RECT.end.x, -40),
		Vector2(LEFT_LEG_RECT.get_center().x, LEFT_LEG_RECT.end.y),
		Vector2(RIGHT_LEG_RECT.get_center().x, RIGHT_LEG_RECT.end.y),
		Vector2.ZERO,
	]
	var result: Array = []
	for p: Vector2 in locals:
		result.append(to_global(p))
	return result


# --- Camouflage interaction ---------------------------------------------------

func set_selected_region(region: String) -> void:
	selected_region = region
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
	if region == "":
		_select_pulse = 0.0
		queue_redraw()
		return
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_method(_set_pulse, 0.35, 1.0, 0.45)
	_pulse_tween.tween_method(_set_pulse, 1.0, 0.35, 0.45)


func _set_pulse(value: float) -> void:
	_select_pulse = value
	queue_redraw()


## Smoothly shifts one region's color toward the copied surface color.
func blend_region(region: String, target: Color) -> void:
	var from: Color = region_colors[region]
	var tween: Tween = create_tween()
	tween.tween_method(
		func(c: Color) -> void:
			region_colors[region] = c
			queue_redraw(),
		from, target, 0.35
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# --- Animation states ---------------------------------------------------------

func _start_breathing() -> void:
	if _breath_tween and _breath_tween.is_valid():
		_breath_tween.kill()
	scale = scale.abs()
	var base: Vector2 = scale
	_breath_tween = create_tween().set_loops()
	_breath_tween.tween_property(self, "scale", base * Vector2(1.015, 0.985), 1.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breath_tween.tween_property(self, "scale", base, 1.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _schedule_blink() -> void:
	_blink_timer.start(randf_range(2.2, 4.2))


func _blink() -> void:
	var tween: Tween = create_tween()
	tween.tween_method(_set_eye_open, 1.0, 0.08, 0.09)
	tween.tween_method(_set_eye_open, 0.08, 1.0, 0.11)
	tween.tween_callback(_schedule_blink)


func _set_eye_open(value: float) -> void:
	_eye_open = value
	queue_redraw()


func begin_drag() -> void:
	if _breath_tween and _breath_tween.is_valid():
		_breath_tween.kill()
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.92, 1.08) * _base_scale(), 0.1) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func end_drag() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 0.9) * _base_scale(), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE * _base_scale(), 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_start_breathing)


func _base_scale() -> float:
	# The level may place the character at a non-1 uniform scale.
	return absf(scale.x) if absf(scale.x) > 0.01 else 1.0


## Hunter is scanning: trembling + sweat drops until calm_down()/outcome.
func start_nervous() -> void:
	if _breath_tween and _breath_tween.is_valid():
		_breath_tween.kill()
	var tween: Tween = create_tween().set_loops()
	tween.tween_method(_set_nervous, 0.0, TAU, 0.9)
	_breath_tween = tween


func _set_nervous(value: float) -> void:
	_nervous_phase = value
	queue_redraw()


func celebrate() -> void:
	_stop_state_anims()
	var hop: Tween = create_tween()
	var base_y: float = position.y
	hop.set_parallel(true)
	hop.tween_method(_set_arms_lift, 0.0, 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hop.tween_property(self, "position:y", base_y - 70.0, 0.28) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop.chain().tween_property(self, "position:y", base_y, 0.32) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func play_caught() -> void:
	_stop_state_anims()
	_dead_eyes = true
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.35, 0.55) * _base_scale(), 0.16) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.12, 0.82) * _base_scale(), 0.4) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	queue_redraw()


func _stop_state_anims() -> void:
	if _breath_tween and _breath_tween.is_valid():
		_breath_tween.kill()
	_nervous_phase = -1.0
	set_selected_region("")
	queue_redraw()


# --- Drawing -------------------------------------------------------------------

func _draw() -> void:
	var jitter: Vector2 = Vector2.ZERO
	if _nervous_phase >= 0.0:
		jitter = Vector2(sin(_nervous_phase * 7.0) * 2.5, 0)

	var arm_offset: Vector2 = Vector2(0, -46.0 * _arms_lift)
	_sb_leg.bg_color = region_colors["legs"]
	draw_style_box(_sb_leg, LEFT_LEG_RECT)
	draw_style_box(_sb_leg, RIGHT_LEG_RECT)
	_sb_arm.bg_color = region_colors["arms"]
	draw_style_box(_sb_arm, Rect2(LEFT_ARM_RECT.position + arm_offset, LEFT_ARM_RECT.size))
	draw_style_box(_sb_arm, Rect2(RIGHT_ARM_RECT.position + arm_offset, RIGHT_ARM_RECT.size))
	_sb_torso.bg_color = region_colors["torso"]
	draw_style_box(_sb_torso, TORSO_RECT)

	var head: Vector2 = HEAD_CENTER + jitter
	draw_circle(head, HEAD_RADIUS + 2.0, Color(INK, 0.16))
	draw_circle(head, HEAD_RADIUS, region_colors["head"])
	# Little tuft on top keeps the silhouette friendly.
	draw_circle(head + Vector2(0, -HEAD_RADIUS + 2.0), 13.0, region_colors["head"].darkened(0.06))

	_draw_face(head)
	_draw_selection_outline()
	if _nervous_phase >= 0.0:
		_draw_sweat(head)


func _draw_face(head: Vector2) -> void:
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = head + Vector2(side * 21.0, -6.0)
		if _dead_eyes:
			var r: float = 7.0
			draw_line(eye + Vector2(-r, -r), eye + Vector2(r, r), INK, 4.0, true)
			draw_line(eye + Vector2(-r, r), eye + Vector2(r, -r), INK, 4.0, true)
		else:
			draw_set_transform(eye, 0.0, Vector2(1.0, maxf(_eye_open, 0.08)))
			draw_circle(Vector2.ZERO, 7.5, INK)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Blush
		draw_circle(head + Vector2(side * 36.0, 14.0), 9.0, Color(0.85, 0.42, 0.26, 0.22))
	if _dead_eyes:
		draw_arc(head + Vector2(0, 26), 10.0, PI + 0.5, TAU - 0.5, 12, INK, 4.0, true)
	else:
		draw_arc(head + Vector2(0, 14), 11.0, 0.35, PI - 0.35, 14, INK, 4.0, true)


func _draw_selection_outline() -> void:
	if selected_region == "" or _select_pulse <= 0.0:
		return
	var c: Color = Color(SELECT_COLOR, _select_pulse)
	var w: float = 5.0
	match selected_region:
		"head":
			draw_arc(HEAD_CENTER, HEAD_RADIUS + 9.0, 0, TAU, 40, c, w, true)
		"torso":
			draw_rect(TORSO_RECT.grow(9), c, false, w)
		"arms":
			draw_rect(LEFT_ARM_RECT.grow(8), c, false, w)
			draw_rect(RIGHT_ARM_RECT.grow(8), c, false, w)
		"legs":
			draw_rect(LEFT_LEG_RECT.grow(8), c, false, w)
			draw_rect(RIGHT_LEG_RECT.grow(8), c, false, w)


func _draw_sweat(head: Vector2) -> void:
	# Two droplets on alternating phases, sliding down beside the head.
	var t: float = fmod(_nervous_phase / TAU, 1.0)
	var drop_t: float = fmod(t * 2.0, 1.0)
	var side: float = 1.0 if fmod(_nervous_phase, TAU) < PI else -1.0
	var pos: Vector2 = head + Vector2(side * (HEAD_RADIUS - 4.0), -30.0 + drop_t * 46.0)
	draw_circle(pos, 6.5, Color(0.55, 0.72, 0.85, 0.85 * (1.0 - drop_t)))


func _set_arms_lift(value: float) -> void:
	_arms_lift = value
	queue_redraw()
