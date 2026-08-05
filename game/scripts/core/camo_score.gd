class_name CamoScore
extends RefCounted
## Deterministic camouflage scoring. Same game state always yields the same
## score — no randomness anywhere in here.
##
## FORMULA (0–100):
##   score = 100 * (0.5 * COLOR + 0.3 * POSITION + 0.2 * EXPOSURE)
##
##   COLOR    — per body region, RGB distance between the region's color and
##              the gameplay color of the surface directly behind its sample
##              points. match = 1 - dist / COLOR_FORGIVENESS (clamped).
##   POSITION — hide_quality of the best hiding surface containing the
##              character's center (60% credit if merely nearby), else a
##              small floor value for standing in the open.
##   EXPOSURE — average cover_value of the surfaces behind ~10 silhouette
##              sample points (how much of the body overlaps real cover).
##
## Balance intent: 80+ usually survives, 65–79 is a tense scan, <65 is caught.
## The survive cutoff is deterministic; the hunter only varies presentation.

const WEIGHT_COLOR: float = 0.5
const WEIGHT_POSITION: float = 0.3
const WEIGHT_EXPOSURE: float = 0.2

## RGB euclidean distance at which a color counts as a total mismatch.
const COLOR_FORGIVENESS: float = 0.75
## Position credit multiplier when near (not over) a hiding surface.
const NEARBY_CREDIT: float = 0.6
const NEARBY_MARGIN: float = 90.0
## Baseline position score for standing in the open.
const OPEN_FLOOR_QUALITY: float = 0.1

## Deterministic survive cutoff (inside the 65–79 suspense band).
const SURVIVE_THRESHOLD: int = 72


## Returns {"score": int, "color": int, "position": int, "exposure": int,
##          "survived": bool} — subscores are 0–100 for display.
static func evaluate(player: PlayerCharacter, surfaces: Array[CamoSurface]) -> Dictionary:
	var color_score: float = _color_component(player, surfaces)
	var position_score: float = _position_component(player.global_position, surfaces)
	var exposure_score: float = _exposure_component(player, surfaces)
	var total: int = roundi(100.0 * (
		WEIGHT_COLOR * color_score
		+ WEIGHT_POSITION * position_score
		+ WEIGHT_EXPOSURE * exposure_score
	))
	total = clampi(total, 0, 100)
	return {
		"score": total,
		"color": roundi(color_score * 100.0),
		"position": roundi(position_score * 100.0),
		"exposure": roundi(exposure_score * 100.0),
		"survived": total >= SURVIVE_THRESHOLD,
	}


## Topmost surface under a world point (surfaces are ordered back-to-front).
static func surface_at(point: Vector2, surfaces: Array[CamoSurface]) -> CamoSurface:
	for i: int in range(surfaces.size() - 1, -1, -1):
		if surfaces[i].has_world_point(point):
			return surfaces[i]
	return null


static func _color_component(player: PlayerCharacter, surfaces: Array[CamoSurface]) -> float:
	var samples: Dictionary = player.get_region_sample_points()
	var total: float = 0.0
	var region_count: int = 0
	for region: String in samples:
		var region_color: Color = player.region_colors[region]
		var match_sum: float = 0.0
		var points: Array = samples[region]
		for point: Vector2 in points:
			var surface: CamoSurface = surface_at(point, surfaces)
			if surface == null:
				continue  # off-room sample: neither reward nor punish
			var target: Color = surface.game_color
			var dist: float = Vector3(
				region_color.r - target.r,
				region_color.g - target.g,
				region_color.b - target.b
			).length()
			match_sum += clampf(1.0 - dist / COLOR_FORGIVENESS, 0.0, 1.0)
		total += match_sum / points.size()
		region_count += 1
	return total / maxi(region_count, 1)


static func _position_component(center: Vector2, surfaces: Array[CamoSurface]) -> float:
	var best: float = OPEN_FLOOR_QUALITY
	for surface: CamoSurface in surfaces:
		if surface.hide_quality <= 0.0:
			continue
		if surface.has_world_point(center):
			best = maxf(best, surface.hide_quality)
		elif surface.is_near_world_point(center, NEARBY_MARGIN):
			best = maxf(best, surface.hide_quality * NEARBY_CREDIT)
	return best


static func _exposure_component(player: PlayerCharacter, surfaces: Array[CamoSurface]) -> float:
	var points: Array = player.get_silhouette_points()
	var cover: float = 0.0
	for point: Vector2 in points:
		var surface: CamoSurface = surface_at(point, surfaces)
		if surface != null:
			cover += surface.cover_value
	return cover / maxi(points.size(), 1)
