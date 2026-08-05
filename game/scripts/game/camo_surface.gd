class_name CamoSurface
extends Polygon2D
## A room surface that participates in camouflage. Carries the gameplay color
## the player can copy, plus hiding/cover values used by CamoScore.
## Input is handled centrally by the level; this node only stores data and
## renders selection feedback.

var surface_name: String = ""
var game_color: Color = Color.WHITE
var hide_quality: float = 0.0  # 0..1 — how plausible a hiding spot this is
var cover_value: float = 0.0   # 0..1 — how much standing over it conceals you
var selectable: bool = true

var _bounds: Rect2
var _outline: Line2D


func _ready() -> void:
	_bounds = Rect2(polygon[0], Vector2.ZERO)
	for point: Vector2 in polygon:
		_bounds = _bounds.expand(point)
	_outline = Line2D.new()
	_outline.points = polygon
	_outline.closed = true
	_outline.width = 9.0
	_outline.joint_mode = Line2D.LINE_JOINT_ROUND
	_outline.default_color = Color(1.0, 0.98, 0.94, 0.0)
	add_child(_outline)


func has_world_point(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(to_local(point), polygon)


func is_near_world_point(point: Vector2, margin: float) -> bool:
	return _bounds.grow(margin).has_point(to_local(point))


## Bright outline pulse + brief brightness flash when the player copies
## this surface's color.
func flash_selected() -> void:
	var tween: Tween = create_tween().set_parallel(true)
	_outline.default_color.a = 0.95
	tween.tween_property(_outline, "default_color:a", 0.0, 0.55) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	self_modulate = Color(1.18, 1.15, 1.1)
	tween.tween_property(self, "self_modulate", Color.WHITE, 0.45)
