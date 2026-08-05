class_name SafeAreaContainer
extends MarginContainer
## Reusable UI root that keeps its children inside the display safe area
## (notches, punch-holes, gesture bars). Place one as the top-level container
## of any full-screen UI, anchored to the full rect.
##
## On desktop the safe area equals the window, so margins collapse to zero
## and the container behaves like a plain full-rect MarginContainer.

func _ready() -> void:
	_apply_safe_area()
	get_tree().root.size_changed.connect(_apply_safe_area)


func _apply_safe_area() -> void:
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var window_position: Vector2i = DisplayServer.window_get_position()
	var window_size: Vector2i = DisplayServer.window_get_size()

	# Insets in physical window pixels (safe area is in screen coordinates).
	var left: float = maxf(0.0, safe.position.x - window_position.x)
	var top: float = maxf(0.0, safe.position.y - window_position.y)
	var right: float = maxf(0.0, (window_position.x + window_size.x) - (safe.position.x + safe.size.x))
	var bottom: float = maxf(0.0, (window_position.y + window_size.y) - (safe.position.y + safe.size.y))

	# The stretch mode scales canvas units relative to physical pixels, so
	# convert insets into canvas units before applying them as margins.
	var canvas_scale: Vector2 = get_viewport().get_final_transform().get_scale()
	if canvas_scale.x <= 0.0 or canvas_scale.y <= 0.0:
		return

	add_theme_constant_override("margin_left", int(left / canvas_scale.x))
	add_theme_constant_override("margin_top", int(top / canvas_scale.y))
	add_theme_constant_override("margin_right", int(right / canvas_scale.x))
	add_theme_constant_override("margin_bottom", int(bottom / canvas_scale.y))


## Human-readable summary for diagnostics (used by the Phase 1 debug card).
func get_safe_area_text() -> String:
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	return "%d,%d  %dx%d" % [safe.position.x, safe.position.y, safe.size.x, safe.size.y]
