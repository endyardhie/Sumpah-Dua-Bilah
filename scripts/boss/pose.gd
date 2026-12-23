class_name Pose
extends RefCounted
## Satu sikap tubuh. Ruang tubuh: -Z depan, +X kanan, kaki di y = 0.

var hand_r: Vector3
var dir_r: Vector3
var hand_l: Vector3
var dir_l: Vector3
var lean: float ## membungkuk ke depan (radian)
var twist: float ## putaran bahu; positif = bahu kanan ke belakang
var crouch: float ## pinggul turun (meter)
var stance: float ## kaki kanan maju (+) atau kiri maju (-)
var nod: float ## kepala menunduk


static func make(hr: Vector3, dr: Vector3, hl: Vector3, dl: Vector3, p_lean: float = 0.08, p_twist: float = 0.0,
		p_crouch: float = 0.06, p_stance: float = -0.2, p_nod: float = 0.0) -> Pose:
	var p: Pose = Pose.new()
	p.hand_r = hr
	p.dir_r = dr.normalized()
	p.hand_l = hl
	p.dir_l = dl.normalized()
	p.lean = p_lean
	p.twist = p_twist
	p.crouch = p_crouch
	p.stance = p_stance
	p.nod = p_nod
	return p


static func mix(a: Pose, b: Pose, t: float) -> Pose:
	var p: Pose = Pose.new()
	p.hand_r = a.hand_r.lerp(b.hand_r, t)
	p.hand_l = a.hand_l.lerp(b.hand_l, t)
	p.dir_r = _turn(a.dir_r, b.dir_r, t)
	p.dir_l = _turn(a.dir_l, b.dir_l, t)
	p.lean = lerpf(a.lean, b.lean, t)
	p.twist = lerpf(a.twist, b.twist, t)
	p.crouch = lerpf(a.crouch, b.crouch, t)
	p.stance = lerpf(a.stance, b.stance, t)
	p.nod = lerpf(a.nod, b.nod, t)
	return p


static func _turn(a: Vector3, b: Vector3, t: float) -> Vector3:
	return a.lerp(b, t).normalized() if a.dot(b) > 0.999 or a.dot(b) < -0.999 else a.slerp(b, t)
