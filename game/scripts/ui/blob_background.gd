extends Control
## Abstract warm background: a few large, soft translucent discs that drift
## very slowly. Drawn with primitives — no textures, no particles.

const BLOB_COLORS: Array[Color] = [
	Color(0.93, 0.62, 0.42, 0.16),  # peach
	Color(0.62, 0.72, 0.55, 0.14),  # sage
	Color(0.87, 0.48, 0.35, 0.10),  # terracotta
	Color(0.55, 0.62, 0.72, 0.08),  # dusty blue
]
# Anchor points and radii as fractions of the control's size, so the
# composition holds up across aspect ratios.
const BLOB_ANCHORS: Array[Vector2] = [
	Vector2(0.15, 0.12), Vector2(0.9, 0.3), Vector2(0.1, 0.78), Vector2(0.85, 0.9),
]
const BLOB_RADII: Array[float] = [0.34, 0.28, 0.3, 0.24]
const DRIFT_AMPLITUDE: float = 28.0
const DRIFT_PERIOD: float = 16.0

var _phase: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	var tween: Tween = create_tween().set_loops()
	tween.tween_method(_set_phase, 0.0, TAU, DRIFT_PERIOD)


func _set_phase(value: float) -> void:
	_phase = value
	queue_redraw()


func _draw() -> void:
	var base: float = minf(size.x, size.y)
	for i: int in BLOB_ANCHORS.size():
		# Offset each disc on its own slow orbit so the motion never syncs up.
		var offset: Vector2 = Vector2(
			sin(_phase + i * 1.7), cos(_phase * 0.8 + i * 2.3)
		) * DRIFT_AMPLITUDE
		draw_circle(BLOB_ANCHORS[i] * size + offset, BLOB_RADII[i] * base, BLOB_COLORS[i])
