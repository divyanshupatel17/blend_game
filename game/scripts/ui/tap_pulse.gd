extends Control
## Lightweight tap feedback: an expanding, fading ring drawn with primitives.
## Call play() to trigger. Cheap enough for mobile — one arc per pulse.

const RING_COLOR: Color = Color(0.87, 0.48, 0.35)
const MAX_RADIUS: float = 220.0
const DURATION: float = 0.45

var _progress: float = -1.0  # negative means idle (nothing drawn)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func play() -> void:
	var tween: Tween = create_tween()
	tween.tween_method(_set_progress, 0.0, 1.0, DURATION)
	tween.tween_callback(func() -> void: _progress = -1.0; queue_redraw())


func _set_progress(value: float) -> void:
	_progress = value
	queue_redraw()


func _draw() -> void:
	if _progress < 0.0:
		return
	var eased: float = ease(_progress, 0.35)  # fast start, gentle settle
	var color: Color = RING_COLOR
	color.a = 0.5 * (1.0 - eased)
	draw_arc(size * 0.5, 60.0 + eased * MAX_RADIUS, 0.0, TAU, 64, color, 6.0, true)
