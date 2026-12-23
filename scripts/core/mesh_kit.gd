class_name MeshKit
## Membuat bentuk sederhana lewat kode, dipakai selama model asli belum ada.

const TEX: String = "res://assets/textures/"


## Bentuk bubut. Tiap ring: x = tinggi, y = jari-jari kiri-kanan, z = jari-jari depan-belakang, w = geser depan-belakang.
## Ring pertama adalah ujung bebas kain (COLOR.r = 1), ring terakhir yang terpasang.
static func lathe(rings: Array[Vector4], segments: int = 20, jag: float = 0.0, from: float = 0.0, to: float = TAU) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rings.size() * 31 + segments
	var drops: PackedFloat32Array = []
	for j: int in segments + 1:
		drops.append(rng.randf_range(-jag, jag))
	drops[segments] = drops[0]
	for i: int in rings.size():
		var v: float = float(i) / (rings.size() - 1)
		for j: int in segments + 1:
			var u: float = float(j) / segments
			var a: float = lerpf(from, to, u)
			var r: Vector4 = rings[i]
			var slope: float = _slope(rings, i)
			st.set_color(Color(1.0 - v, 0, 0))
			st.set_uv(Vector2(u, 1.0 - v))
			st.set_normal(Vector3(sin(a) / maxf(r.y, 0.01), -slope / maxf((r.y + r.z) * 0.5, 0.01), cos(a) / maxf(r.z, 0.01)).normalized())
			st.add_vertex(Vector3(sin(a) * r.y, r.x + drops[j] * maxf(0.0, 1.0 - v * 2.5), cos(a) * r.z + r.w))
	_grid(st, rings.size(), segments)
	st.generate_tangents()
	return st.commit()


static func _slope(rings: Array[Vector4], i: int) -> float:
	var a: Vector4 = rings[maxi(i - 1, 0)]
	var b: Vector4 = rings[mini(i + 1, rings.size() - 1)]
	var dy: float = b.x - a.x
	return ((b.y + b.z) - (a.y + a.z)) * 0.5 / (dy if absf(dy) > 0.001 else 0.001)


static func _grid(st: SurfaceTool, rows: int, segments: int) -> void:
	for i: int in rows - 1:
		for j: int in segments:
			var k: int = i * (segments + 1) + j
			for index: int in [k, k + segments + 1, k + segments + 2, k, k + segments + 2, k + 1]:
				st.add_index(index)


## Tabung mengikuti titik-titik (jari, dahan).
static func tube(points: PackedVector3Array, r0: float, r1: float, segments: int = 7) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side: Vector3 = Vector3.ZERO
	# Ujung membulat: satu titik tambahan di tiap sisi dengan jari-jari hampir nol.
	points = points.duplicate()
	points.insert(0, points[0] + (points[0] - points[1]).normalized() * r0 * 0.7)
	points.append(points[-1] + (points[-1] - points[-2]).normalized() * r1 * 0.7)
	for i: int in points.size():
		var dir: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		if i == 0:
			side = dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT)
		side = (side - dir * side.dot(dir)).normalized()
		var up: Vector3 = dir.cross(side)
		var t: float = float(i) / (points.size() - 1)
		var r: float = lerpf(r0, r1, t) * (0.05 if i == 0 or i == points.size() - 1 else 1.0)
		for j: int in segments + 1:
			var a: float = TAU * j / segments
			var n: Vector3 = side * cos(a) + up * sin(a)
			st.set_color(Color.BLACK)
			st.set_uv(Vector2(float(j) / segments, t))
			st.set_normal(n)
			st.add_vertex(points[i] + n * r)
	_grid(st, points.size(), segments)
	return st.commit()


## Bilah melengkung sepanjang +Y, mata pedang ke +X.
static func blade(length: float, width: float, curve: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: int = 15
	for side: float in [1.0, -1.0]:
		for i: int in rows:
			var t: float = float(i) / (rows - 1)
			var w: float = width * lerpf(1.0, 0.78, t) * sqrt(clampf((1.0 - t) * 7.0, 0.0, 1.0))
			var x: float = -curve * 4.0 * (t - 0.5) * (t - 0.5)
			var y: float = t * length
			var thick: float = 0.0034 * lerpf(1.0, 0.6, t)
			var spine: float = x - width * 0.5 + (width - w) * 0.75
			for part: Vector3 in [Vector3(spine, thick, 0.0), Vector3(spine + w * 0.35, thick * 1.35, 0.35), Vector3(spine + w, 0.0, 1.0)]:
				st.set_uv(Vector2(part.z, t))
				st.set_color(Color.BLACK)
				st.set_normal(Vector3(0.25 if part.z > 0.3 else -0.25, 0.0, side).normalized())
				st.add_vertex(Vector3(part.x, y, part.y * side))
	for s: int in 2:
		for i: int in rows - 1:
			for j: int in 2:
				var k: int = s * rows * 3 + i * 3 + j
				var tri: Array[int] = [k, k + 3, k + 4, k, k + 4, k + 1]
				if s == 1:
					tri.reverse()
				for index: int in tri:
					st.add_index(index)
	return st.commit()


## Gabungkan banyak bentuk menjadi satu supaya draw call sedikit.
static func merge(parts: Array) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in parts:
		st.append_from(part[0], 0, part[1])
	return st.commit()


static func box(size: Vector3) -> BoxMesh:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return mesh


static func cylinder(r_top: float, r_bottom: float, height: float, sides: int = 10) -> CylinderMesh:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = r_top
	mesh.bottom_radius = r_bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return mesh


static func ball(radius: Vector3) -> ArrayMesh:
	var rings: Array[Vector4] = []
	for i: int in 13:
		var a: float = lerpf(-PI / 2, PI / 2, i / 12.0)
		rings.append(Vector4(sin(a) * radius.y, cos(a) * radius.x, cos(a) * radius.z, 0))
	return lathe(rings, 20)


static func node(parent: Node3D, mesh: Mesh, material: Material, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


static func shader(shader_name: String, params: Dictionary = {}) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load("res://shaders/%s.gdshader" % shader_name)
	material.set_shader_parameter("noise", load(TEX + "derau.png"))
	for key: String in params:
		material.set_shader_parameter(key, params[key])
	return material


static func plain(color: Color, rough: float = 0.85, metal: float = 0.0) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rough
	material.metallic = metal
	return material


static func surface(prefix: String, tint: Color = Color.WHITE, triplanar: float = 0.0) -> StandardMaterial3D:
	var material: StandardMaterial3D = plain(tint, 1.0)
	material.albedo_texture = load(TEX + prefix + "_albedo.png")
	material.normal_enabled = true
	material.normal_texture = load(TEX + prefix + "_normal.png")
	material.roughness_texture = load(TEX + prefix + "_rough.png")
	if triplanar > 0.0:
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE * triplanar
	return material


## Letakkan bentuk (sepanjang +Y) dari titik a menuju b.
static func aim(target: Node3D, a: Vector3, b: Vector3, hint: Vector3 = Vector3.BACK) -> void:
	target.transform = Transform3D(basis_along(b - a, hint), a)


## Basis dengan +Y searah dir dan +X sedekat mungkin ke hint.
static func basis_along(dir: Vector3, hint: Vector3) -> Basis:
	var y: Vector3 = dir.normalized()
	var x: Vector3 = hint - y * hint.dot(y)
	if x.length_squared() < 0.0001:
		x = Vector3.RIGHT - y * y.x if absf(y.x) < 0.9 else Vector3.UP - y * y.y
	x = x.normalized()
	return Basis(x, y, x.cross(y))
