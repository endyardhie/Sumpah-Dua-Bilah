class_name Moves
## Sikap untuk setiap serangan Oboro. Angka waktu dan kerusakan ada di data/combat.json.

static var IDLE: Pose = Pose.make(Vector3(0.36, 1.02, -0.36), Vector3(-0.22, 0.42, -0.88), Vector3(-0.42, 0.90, -0.10), Vector3(-0.25, -0.62, -0.70), 0.10, 0.22, 0.07, -0.24)
static var GUARD: Pose = Pose.make(Vector3(0.24, 1.18, -0.46), Vector3(-0.80, 0.55, -0.10), Vector3(-0.24, 1.10, -0.46), Vector3(0.80, 0.55, -0.12), 0.02, 0.0, 0.10, -0.2)
static var STAGGER: Pose = Pose.make(Vector3(0.48, 0.70, -0.12), Vector3(0.40, -0.75, -0.40), Vector3(-0.46, 0.66, -0.16), Vector3(-0.35, -0.80, -0.40), 0.42, -0.12, 0.20, 0.16, 0.45)
static var KNEEL: Pose = Pose.make(Vector3(0.34, 0.42, -0.36), Vector3(0.55, -0.10, -0.80), Vector3(-0.30, 0.46, -0.30), Vector3(-0.60, -0.12, -0.75), 0.34, 0.0, 0.52, -0.12, 0.6)
static var SHEATHED: Pose = Pose.make(Vector3(0.34, 0.78, -0.14), Vector3(0.10, -0.95, -0.25), Vector3(-0.34, 0.78, -0.14), Vector3(-0.10, -0.95, -0.25), 0.02, 0.0, 0.0, -0.08, 0.18)

const BOTH: int = 3
const RIGHT: int = 1
const LEFT: int = 2

## Tiap pukulan: [siap, tengah, akhir, bilah yang aktif].
static var STRIKES: Dictionary = {
	"tebas_silang": [
		[Pose.make(Vector3(0.40, 1.88, 0.0), Vector3(0.35, 0.80, 0.50), Vector3(-0.40, 1.88, 0.0), Vector3(-0.35, 0.80, 0.50), -0.14, 0.0, 0.02, -0.28),
		 Pose.make(Vector3(0.02, 1.30, -0.62), Vector3(-0.22, 0.05, -0.97), Vector3(-0.02, 1.24, -0.60), Vector3(0.22, 0.05, -0.97), 0.26, 0.0, 0.14, 0.34),
		 Pose.make(Vector3(-0.34, 0.80, -0.42), Vector3(-0.78, -0.52, -0.35), Vector3(0.34, 0.80, -0.42), Vector3(0.78, -0.52, -0.35), 0.36, 0.0, 0.18, 0.34), BOTH]],
	"rangkaian_tiga": [
		[Pose.make(Vector3(0.66, 1.38, 0.16), Vector3(0.70, 0.35, 0.62), Vector3(-0.36, 1.0, -0.30), Vector3(0.2, 0.5, -0.8), 0.04, 0.75, 0.08, -0.26),
		 Pose.make(Vector3(0.16, 1.26, -0.64), Vector3(-0.10, 0.0, -1.0), Vector3(-0.42, 1.0, -0.06), Vector3(-0.4, 0.3, -0.8), 0.18, -0.10, 0.12, 0.30),
		 Pose.make(Vector3(-0.36, 1.12, -0.42), Vector3(-0.97, -0.10, -0.20), Vector3(-0.52, 1.05, 0.10), Vector3(-0.7, 0.3, 0.3), 0.20, -0.60, 0.12, 0.30), RIGHT],
		[Pose.make(Vector3(0.10, 1.02, -0.36), Vector3(-0.6, 0.3, -0.7), Vector3(-0.66, 1.40, 0.16), Vector3(-0.70, 0.35, 0.62), 0.08, -0.80, 0.09, 0.22),
		 Pose.make(Vector3(0.42, 1.0, -0.06), Vector3(0.4, 0.3, -0.8), Vector3(-0.16, 1.26, -0.64), Vector3(0.10, 0.0, -1.0), 0.18, 0.10, 0.12, -0.32),
		 Pose.make(Vector3(0.52, 1.05, 0.08), Vector3(0.7, 0.3, 0.3), Vector3(0.36, 1.12, -0.42), Vector3(0.97, -0.10, -0.20), 0.20, 0.60, 0.12, -0.32), LEFT],
		[Pose.make(Vector3(0.30, 1.95, 0.06), Vector3(0.12, 0.72, 0.70), Vector3(-0.26, 1.92, 0.06), Vector3(-0.12, 0.72, 0.70), -0.18, 0.0, 0.0, -0.24),
		 Pose.make(Vector3(0.14, 1.34, -0.64), Vector3(-0.05, 0.12, -1.0), Vector3(-0.14, 1.32, -0.64), Vector3(0.05, 0.12, -1.0), 0.28, 0.0, 0.16, 0.36),
		 Pose.make(Vector3(0.16, 0.72, -0.50), Vector3(0.05, -0.62, -0.78), Vector3(-0.16, 0.72, -0.50), Vector3(-0.05, -0.62, -0.78), 0.44, 0.0, 0.22, 0.36), BOTH]],
	"tusukan": [
		[Pose.make(Vector3(0.36, 1.06, 0.26), Vector3(-0.05, 0.06, -1.0), Vector3(-0.22, 1.16, -0.52), Vector3(0.75, 0.55, -0.2), 0.06, 0.85, 0.18, -0.36),
		 Pose.make(Vector3(0.12, 1.26, -0.58), Vector3(-0.02, 0.0, -1.0), Vector3(-0.46, 1.0, 0.10), Vector3(-0.6, 0.2, 0.5), 0.26, -0.35, 0.18, 0.44),
		 Pose.make(Vector3(0.04, 1.28, -0.74), Vector3(-0.02, 0.0, -1.0), Vector3(-0.52, 0.95, 0.24), Vector3(-0.6, 0.0, 0.7), 0.34, -0.50, 0.20, 0.48), RIGHT]],
	"serangan_maut": [
		[Pose.make(Vector3(0.44, 1.92, 0.16), Vector3(0.42, 0.42, 0.80), Vector3(0.10, 1.98, 0.06), Vector3(0.52, 0.48, 0.70), -0.22, 0.55, 0.0, -0.34),
		 Pose.make(Vector3(0.12, 1.38, -0.62), Vector3(-0.12, 0.14, -0.98), Vector3(-0.12, 1.26, -0.62), Vector3(-0.02, 0.05, -1.0), 0.32, -0.15, 0.20, 0.46),
		 Pose.make(Vector3(-0.26, 0.60, -0.46), Vector3(-0.62, -0.55, -0.55), Vector3(-0.40, 0.66, -0.36), Vector3(-0.72, -0.45, -0.50), 0.52, -0.55, 0.28, 0.46), BOTH]],
}
