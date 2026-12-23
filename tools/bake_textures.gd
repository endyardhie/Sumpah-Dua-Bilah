extends SceneTree
## Membuat tekstur sementara dari derau (tanpa foto, tanpa unduhan).
## Jalankan: godot --headless --path . -s tools/bake_textures.gd

const OUT: String = "res://assets/textures/"


func _init() -> void:
	seed(11)
	_stone()
	_rock()
	_noise()
	_leaves("maple", 14, Color(0.50, 0.09, 0.045))
	_leaves("bambu", 13, Color(0.17, 0.23, 0.13))
	_splat()
	_puff()
	quit()


func _field(size: int, freq: float, octaves: int, offset: int) -> Image:
	var n: FastNoiseLite = FastNoiseLite.new()
	n.seed = 100 + offset
	n.frequency = freq
	n.fractal_octaves = octaves
	return n.get_seamless_image(size, size)


func _write_surface(prefix: String, size: int, height: PackedFloat32Array, albedo: Image, rough: Image, depth: float) -> void:
	var normal: Image = Image.create(size, size, false, Image.FORMAT_RGB8)
	for y: int in size:
		for x: int in size:
			var dx: float = height[y * size + (x + 1) % size] - height[y * size + (x + size - 1) % size]
			var dy: float = height[((y + 1) % size) * size + x] - height[((y + size - 1) % size) * size + x]
			var v: Vector3 = Vector3(-dx * depth, dy * depth, 1.0).normalized()
			normal.set_pixel(x, y, Color(v.x * 0.5 + 0.5, v.y * 0.5 + 0.5, v.z * 0.5 + 0.5))
	albedo.save_png(OUT + prefix + "_albedo.png")
	normal.save_png(OUT + prefix + "_normal.png")
	rough.save_png(OUT + prefix + "_rough.png")


func _stone() -> void:
	var size: int = 1024
	var warp: Image = _field(size, 0.012, 3, 1)
	var fine: Image = _field(size, 0.06, 4, 2)
	var broad: Image = _field(size, 0.006, 3, 3)
	var rows: int = 5
	var cuts: Array[PackedFloat32Array] = []
	for r: int in rows:
		var row: PackedFloat32Array = []
		var x0: float = randf() * 0.1
		for k: int in 4:
			row.append(x0 + (k + randf_range(-0.14, 0.14)) * 0.25)
		cuts.append(row)
	var height: PackedFloat32Array = []
	height.resize(size * size)
	var albedo: Image = Image.create(size, size, false, Image.FORMAT_RGB8)
	var rough: Image = Image.create(size, size, false, Image.FORMAT_L8)
	for y: int in size:
		for x: int in size:
			var w: float = warp.get_pixel(x, y).r - 0.5
			var f: float = fine.get_pixel(x, y).r
			var b: float = broad.get_pixel(x, y).r
			var u: float = float(x) / size + w * 0.035
			var v: float = fposmod(float(y) / size + w * 0.028, 1.0) * rows
			var row: int = mini(int(v), rows - 1)
			var edge_y: float = minf(v - row, 1.0 - (v - row)) / rows
			var edge_x: float = 1.0
			var slab: int = 0
			for k: int in 4:
				var d: float = fposmod(u - cuts[row][k], 1.0)
				edge_x = minf(edge_x, minf(d, 1.0 - d))
				var span: float = fposmod(cuts[row][(k + 1) % 4] - cuts[row][k], 1.0)
				if d < span:
					slab = k
			var edge: float = minf(edge_x, edge_y)
			var solid: float = smoothstep(0.003, 0.016, edge + (f - 0.5) * 0.010)
			var tone: float = fposmod(sin(float(row * 7 + slab * 13) * 12.9898) * 43758.5453, 1.0)
			height[y * size + x] = solid * (0.8 + tone * 0.15) + (f - 0.5) * 0.15 + (b - 0.5) * 0.30
			var stone: Color = Color(0.25, 0.265, 0.28).lerp(Color(0.36, 0.365, 0.36), tone)
			stone = stone * (0.62 + 0.55 * f + 0.25 * (b - 0.5))
			var moss: Color = Color(0.10, 0.125, 0.075) * (0.6 + f)
			var c: Color = moss.lerp(stone, solid).lerp(moss, smoothstep(0.60, 0.78, b) * 0.55)
			albedo.set_pixel(x, y, c)
			var r: float = lerpf(0.95, 0.44 + 0.34 * f, solid)
			rough.set_pixel(x, y, Color(r, r, r))
	_write_surface("batu", size, height, albedo, rough, 5.0)


func _rock() -> void:
	var size: int = 512
	var a: Image = _field(size, 0.014, 5, 5)
	var f: Image = _field(size, 0.07, 3, 6)
	var height: PackedFloat32Array = []
	height.resize(size * size)
	var albedo: Image = Image.create(size, size, false, Image.FORMAT_RGB8)
	var rough: Image = Image.create(size, size, false, Image.FORMAT_L8)
	for y: int in size:
		for x: int in size:
			var h: float = a.get_pixel(x, y).r
			var g: float = f.get_pixel(x, y).r
			height[y * size + x] = h * 1.3 + g * 0.3
			var c: Color = Color(0.17, 0.18, 0.185).lerp(Color(0.36, 0.36, 0.35), h) * (0.7 + g * 0.5)
			albedo.set_pixel(x, y, c.lerp(Color(0.11, 0.135, 0.08), smoothstep(0.55, 0.75, h) * 0.5))
			rough.set_pixel(x, y, Color(0.75 + g * 0.2, 0, 0))
	_write_surface("karang", size, height, albedo, rough, 5.0)


func _noise() -> void:
	_field(256, 0.018, 4, 9).save_png(OUT + "derau.png")


func _maple(p: Vector2) -> bool:
	var a: float = atan2(p.x, p.y)
	var r: float = 0.20
	for lobe: Vector3 in [Vector3(0, 1.0, 0.36), Vector3(0.85, 0.92, 0.33), Vector3(-0.85, 0.92, 0.33), Vector3(1.75, 0.66, 0.30), Vector3(-1.75, 0.66, 0.30)]:
		r = maxf(r, lobe.y * pow(maxf(0.0, 1.0 - absf(angle_difference(a, lobe.x)) / (lobe.z * 1.25)), 0.6))
	return p.length() < r or (absf(p.x) < 0.025 and p.y < 0.0 and p.y > -0.75)


func _bamboo_leaf(p: Vector2) -> bool:
	return absf(p.x) < 0.17 * sin(clampf((p.y + 1.0) * 0.5, 0.0, 1.0) * PI) * (1.0 - p.y * 0.35)


func _leaves(kind: String, count: int, base: Color) -> void:
	var size: int = 256
	var img: Image = Image.create(size, size, true, Image.FORMAT_RGBA8)
	img.fill(Color(base.r, base.g, base.b, 0.0))
	for i: int in count:
		var s: float = randf_range(34, 50) if kind == "maple" else randf_range(44, 62)
		var c: Vector2 = Vector2(randf_range(s, size - s), randf_range(s, size - s))
		var rot: float = randf() * TAU if kind == "maple" else PI + randf_range(-0.9, 0.9)
		var tone: Color = base * randf_range(0.55, 1.35)
		for y: int in range(int(c.y - s), int(c.y + s)):
			for x: int in range(int(c.x - s), int(c.x + s)):
				var p: Vector2 = (Vector2(x, y) - c).rotated(rot) / s
				if (_maple(p) if kind == "maple" else _bamboo_leaf(p)):
					var shade: float = 0.85 + 0.3 * absf(p.x)
					img.set_pixel(x, y, Color(tone.r * shade, tone.g * shade, tone.b * shade, 1.0))
	img.save_png(OUT + "daun_" + kind + ".png")


func _splat() -> void:
	var size: int = 128
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var blobs: Array[Vector3] = [Vector3(64, 64, 22)]
	for i: int in 26:
		var a: float = randf() * TAU
		var d: float = randf_range(16, 54)
		blobs.append(Vector3(64 + cos(a) * d, 64 + sin(a) * d, randf_range(1.5, 9.0) * (1.0 - d / 80.0)))
	for y: int in size:
		for x: int in size:
			var sum: float = 0.0
			for b: Vector3 in blobs:
				sum += b.z * b.z / maxf(1.0, Vector2(x - b.x, y - b.y).length_squared())
			img.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.85, 1.25, sum)))
	img.save_png(OUT + "noda.png")


func _puff() -> void:
	var size: int = 64
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y: int in size:
		for x: int in size:
			var d: float = Vector2(x - 31.5, y - 31.5).length() / 32.0
			img.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1.0 - d, 0.0, 1.0), 2.0)))
	img.save_png(OUT + "lembut.png")
