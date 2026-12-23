class_name Blade
## Uji kena dari jalur bilah antar frame, supaya tebasan cepat tidak tembus.

const STEPS: int = 6


## Mengembalikan titik kena (Vector3), atau null kalau bilah tidak menyentuh kapsul sasaran.
static func sweep(from_a: Vector3, from_b: Vector3, to_a: Vector3, to_b: Vector3,
		body_low: Vector3, body_high: Vector3, radius: float) -> Variant:
	for i: int in range(1, STEPS + 1):
		var t: float = float(i) / STEPS
		var near: PackedVector3Array = Geometry3D.get_closest_points_between_segments(
			from_a.lerp(to_a, t), from_b.lerp(to_b, t), body_low, body_high)
		if near[0].distance_to(near[1]) <= radius:
			return near[0]
	return null
