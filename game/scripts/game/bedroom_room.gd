class_name BedroomRoom
extends Node2D
## Builds the entire bedroom procedurally from the data below — no textures.
## Every camouflage surface is a CamoSurface; decor is plain Polygon2D.
## World space matches the 1080x1920 reference viewport.

const WALL: Color = Color(0.91, 0.863, 0.769)
const WALL_TRIM: Color = Color(0.851, 0.788, 0.675)
const FLOOR: Color = Color(0.769, 0.604, 0.424)
const FLOOR_LINE: Color = Color(0.69, 0.525, 0.333, 0.4)
const DOOR: Color = Color(0.659, 0.475, 0.353)
const DOOR_FRAME: Color = Color(0.557, 0.384, 0.282)
const WARDROBE: Color = Color(0.478, 0.345, 0.263)
const WARDROBE_DETAIL: Color = Color(0.369, 0.263, 0.184)
const SKY: Color = Color(0.718, 0.8, 0.776)
const CURTAIN: Color = Color(0.761, 0.502, 0.408)
const BLANKET: Color = Color(0.431, 0.561, 0.525)
const MATTRESS: Color = Color(0.894, 0.843, 0.749)
const BED_WOOD: Color = Color(0.557, 0.384, 0.282)
const TABLE: Color = Color(0.608, 0.443, 0.314)
const LAMP_SHADE: Color = Color(0.855, 0.604, 0.447)
const RUG: Color = Color(0.824, 0.627, 0.361)
const RUG_INNER: Color = Color(0.753, 0.561, 0.306, 0.55)

## Back-to-front; CamoScore treats later entries as on top.
var surfaces: Array[CamoSurface] = []

var _door_slab: Polygon2D
var _curtain: CamoSurface


func _ready() -> void:
	_build_room()
	_start_ambient_motion()


func _build_room() -> void:
	# Base
	_add_surface("wall", Vector2.ZERO, _rect(1080, 1190), WALL, 0.15, 0.1)
	_add_surface("floor", Vector2(0, 1190), _rect(1080, 730), FLOOR, 0.0, 0.0)
	_decor(Vector2(0, 1176), _rect(1080, 18), WALL_TRIM)  # baseboard
	for i: int in 5:
		_decor(Vector2(0, 1330 + i * 132), _rect(1080, 4), FLOOR_LINE)  # planks

	# Door (hunter's entrance, decor only)
	_decor(Vector2(36, 600), _rect(224, 590), DOOR_FRAME)
	_door_slab = _decor(Vector2(52, 616), _rect(192, 566), DOOR)
	_decor(Vector2(206, 910), _circle(9), WARDROBE_DETAIL)  # knob

	# Window + curtain
	_decor(Vector2(600, 210), _rect(340, 440), WALL_TRIM)
	_decor(Vector2(620, 230), _rect(300, 400), SKY)
	_decor(Vector2(700, 300), _circle(26), Color(0.95, 0.94, 0.88, 0.55))  # moon
	_decor(Vector2(766, 230), _rect(8, 400), WALL_TRIM)  # mullion
	_decor(Vector2(620, 424), _rect(300, 8), WALL_TRIM)
	_decor(Vector2(560, 180), _rect(420, 14), DOOR_FRAME)  # rod

	# Rug (under furniture visually, above floor)
	var rug: CamoSurface = _add_surface("rug", Vector2(300, 1580), _ellipse(230, 100), RUG, 0.4, 0.35)
	var rug_inner: Polygon2D = Polygon2D.new()
	rug_inner.polygon = _ellipse(168, 68)
	rug_inner.color = RUG_INNER
	rug.add_child(rug_inner)

	# Bed (right side)
	_decor(Vector2(1030, 1010), _rect(40, 340), BED_WOOD)  # headboard
	_decor(Vector2(610, 1160), _rect(440, 100), MATTRESS)
	_decor(Vector2(620, 1330), _rect(26, 60), BED_WOOD)  # legs
	_decor(Vector2(1000, 1330), _rect(26, 60), BED_WOOD)
	_add_surface("blanket", Vector2(610, 1210), _rect(440, 150), BLANKET, 0.7, 0.6)
	_decor(Vector2(610, 1252), _rect(440, 10), Color(BLANKET.darkened(0.18), 0.8))  # fold
	_decor(Vector2(940, 1096), _rect(116, 66), MATTRESS.lightened(0.05))  # pillow

	# Wardrobe (left of window)
	_decor(Vector2(288, 544), _rect(264, 22), WARDROBE_DETAIL)  # crown
	_add_surface("wardrobe", Vector2(300, 566), _rect(240, 644), WARDROBE, 0.85, 0.85)
	_decor(Vector2(417, 566), _rect(6, 644), WARDROBE_DETAIL)  # door split
	_decor(Vector2(398, 860), _rect(12, 46), WARDROBE_DETAIL)  # handles
	_decor(Vector2(430, 860), _rect(12, 46), WARDROBE_DETAIL)

	# Bedside table + lamp
	_add_surface("table", Vector2(480, 1180), _rect(110, 180), TABLE, 0.5, 0.5)
	_decor(Vector2(474, 1172), _rect(122, 14), BED_WOOD)  # tabletop lip
	_decor(Vector2(528, 1116), _rect(14, 60), WARDROBE_DETAIL)  # lamp stand
	_decor(Vector2(535, 1058), PackedVector2Array([
		Vector2(-40, 58), Vector2(40, 58), Vector2(24, 0), Vector2(-24, 0),
	]), LAMP_SHADE)
	var glow: LampGlow = LampGlow.new()
	glow.position = Vector2(535, 1105)
	add_child(glow)

	# Wall art
	_decor(Vector2(600, 790), _rect(130, 104), DOOR_FRAME)
	_decor(Vector2(610, 800), _rect(110, 84), MATTRESS)
	_decor(Vector2(610, 844), PackedVector2Array([
		Vector2(0, 40), Vector2(36, 0), Vector2(72, 40),
	]), BLANKET.lightened(0.1))
	_decor(Vector2(646, 844), PackedVector2Array([
		Vector2(0, 40), Vector2(44, -14), Vector2(84, 40),
	]), CURTAIN.lightened(0.1))

	# Curtain last so it sits in front of the window and bed edge
	_curtain = _add_surface("curtain", Vector2(730, 194), _rect(230, 926), CURTAIN, 0.9, 0.9)
	for i: int in 3:  # soft pleat lines
		var pleat: Polygon2D = Polygon2D.new()
		pleat.polygon = _rect(6, 926)
		pleat.position = Vector2(50 + i * 60, 0)
		pleat.color = Color(CURTAIN.darkened(0.15), 0.6)
		_curtain.add_child(pleat)

	var dust: DustMotes = DustMotes.new()
	add_child(dust)


func _start_ambient_motion() -> void:
	# Gentle curtain sway, hinged at the rod (node origin is the top-left).
	var sway: Tween = create_tween().set_loops()
	sway.tween_property(_curtain, "skew", 0.018, 2.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sway.tween_property(_curtain, "skew", -0.014, 2.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Rattles the door just before the hunter enters.
func play_door_cue() -> void:
	var tween: Tween = create_tween()
	for i: int in 2:
		tween.tween_property(_door_slab, "rotation", 0.02, 0.09)
		tween.tween_property(_door_slab, "rotation", -0.012, 0.09)
	tween.tween_property(_door_slab, "rotation", 0.0, 0.1)


# --- builders ----------------------------------------------------------------

func _add_surface(surf_name: String, pos: Vector2, points: PackedVector2Array,
		color: Color, hide: float, cover: float) -> CamoSurface:
	var surface: CamoSurface = CamoSurface.new()
	surface.surface_name = surf_name
	surface.position = pos
	surface.polygon = points
	surface.color = color
	surface.game_color = color
	surface.hide_quality = hide
	surface.cover_value = cover
	add_child(surface)
	surfaces.append(surface)
	return surface


func _decor(pos: Vector2, points: PackedVector2Array, color: Color) -> Polygon2D:
	var poly: Polygon2D = Polygon2D.new()
	poly.position = pos
	poly.polygon = points
	poly.color = color
	add_child(poly)
	return poly


func _rect(w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)])


func _ellipse(rx: float, ry: float, segments: int = 28) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in segments:
		var a: float = TAU * i / segments
		points.append(Vector2(cos(a) * rx, sin(a) * ry))
	return points


func _circle(r: float) -> PackedVector2Array:
	return _ellipse(r, r, 20)


## Warm lamp glow with a slow breathing flicker.
class LampGlow extends Node2D:
	var _strength: float = 1.0

	func _ready() -> void:
		var tween: Tween = create_tween().set_loops()
		tween.tween_method(_set_strength, 1.0, 0.78, 1.9) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_method(_set_strength, 0.78, 1.0, 1.7) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	func _set_strength(value: float) -> void:
		_strength = value
		queue_redraw()

	func _draw() -> void:
		draw_circle(Vector2.ZERO, 105.0, Color(0.97, 0.85, 0.55, 0.1 * _strength))
		draw_circle(Vector2.ZERO, 62.0, Color(0.97, 0.85, 0.55, 0.14 * _strength))


## A handful of dust motes drifting through the room. One slow tween, tiny draw.
class DustMotes extends Node2D:
	const COUNT: int = 7
	var _phase: float = 0.0

	func _ready() -> void:
		var tween: Tween = create_tween().set_loops()
		tween.tween_method(_set_phase, 0.0, TAU, 22.0)

	func _set_phase(value: float) -> void:
		_phase = value
		queue_redraw()

	func _draw() -> void:
		for i: int in COUNT:
			var seed_x: float = 140.0 + fmod(i * 173.0, 800.0)
			var seed_y: float = 300.0 + fmod(i * 311.0, 1100.0)
			var pos: Vector2 = Vector2(
				seed_x + sin(_phase + i * 1.3) * 34.0,
				seed_y + cos(_phase * 0.7 + i * 2.1) * 46.0
			)
			var alpha: float = 0.10 + 0.06 * sin(_phase * 1.4 + i)
			draw_circle(pos, 4.0, Color(1.0, 0.97, 0.9, maxf(alpha, 0.03)))
