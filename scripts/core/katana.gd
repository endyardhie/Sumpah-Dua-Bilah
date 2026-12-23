class_name Katana
extends Node3D
## Pedang: pangkal bilah di titik nol, bilah ke +Y, gagang ke -Y, mata pedang ke +X.

var length: float
var material: ShaderMaterial


func _init(blade_length: float, wrap_color: Color) -> void:
	length = blade_length
	material = MeshKit.shader("blade")
	MeshKit.node(self, MeshKit.blade(length, 0.031, 0.018), material)
	var steel: StandardMaterial3D = MeshKit.plain(Color(0.10, 0.105, 0.11), 0.45, 0.7)
	MeshKit.node(self, MeshKit.merge([
		[MeshKit.cylinder(0.038, 0.038, 0.006, 20), Transform3D.IDENTITY],
		[MeshKit.box(Vector3(0.034, 0.026, 0.010)), Transform3D(Basis(), Vector3(0, 0.014, 0))],
		[MeshKit.cylinder(0.015, 0.016, 0.016, 10), Transform3D(Basis(), Vector3(0, -0.272, 0))]]), steel)
	var wraps: Array = [[MeshKit.cylinder(0.0135, 0.0145, 0.26, 10), Transform3D(Basis(), Vector3(0, -0.135, 0))]]
	for i: int in 9:
		for tilt: float in [0.5, -0.5]:
			wraps.append([MeshKit.cylinder(0.0168, 0.0168, 0.007, 10), Transform3D(Basis(Vector3.BACK, tilt), Vector3(0, -0.022 - i * 0.028, 0))])
	MeshKit.node(self, MeshKit.merge(wraps), MeshKit.plain(wrap_color, 0.95))


func base_point() -> Vector3:
	return global_position


func tip_point(reach: float = 0.0) -> Vector3:
	return global_transform * Vector3(0, reach if reach > 0.0 else length, 0)


func set_glint(color: Color, amount: float) -> void:
	material.set_shader_parameter("glint_color", color)
	material.set_shader_parameter("glint", amount)
