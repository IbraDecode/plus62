extends Node3D
## Dunia tiruan yang mengikuti kontrak Dunia, supaya permainan bisa diuji tanpa blok jadi.

var data := {
	"benda": [
		{"jenis": "mulai", "x": 0.0, "y": 0.0, "z": 0.0, "h": 180.0},
		{"jenis": "motor_pemain", "x": 6.0, "y": 0.0, "z": 0.0, "h": 90.0},
		{"jenis": "motor", "x": 9.0, "y": -2.0, "z": 0.0, "h": 80.0, "warna": 1},
		{"jenis": "motor", "x": 10.2, "y": -2.0, "z": 0.0, "h": 100.0, "warna": 3},
		{"jenis": "orang", "x": -5.0, "y": 0.8, "z": 0.32, "h": 0.0, "siapa": "rahmat"},
		{"jenis": "orang", "x": 12.0, "y": 0.0, "z": 0.0, "h": 0.0, "siapa": "kadek"},
		{"jenis": "kursi", "x": -7.0, "y": 0.0, "z": 0.0, "h": 0.0},
	],
	"jalur": [
		{"siapa": "warga1", "titik": [[-12, -10], [-4, -10], [-4, -14]]},
		{"siapa": "warga2", "titik": [[20, -10], [40, -10]]},
		{"siapa": "warga3", "titik": [[60, 60], [70, 60]]},
	],
}
var bahan := 0
var bayangan := 0
var berwarna := false

func _init() -> void:
	kotak(Vector3(0, -0.5, 0), Vector3(400, 1, 400), 2, Color("6b6660"))
	kotak(Vector3(-5, 0.16, -1.5), Vector3(6, 0.32, 3), 2, Color("9a948a"))     # teras
	kotak(Vector3(-5, 1.5, -3.1), Vector3(6, 3, 0.2), 1, Color("b98d6e"))        # dinding warung
	kotak(Vector3(0, 1, 8), Vector3(10, 2, 0.18), 1, Color("8f9a80"))            # tembok selatan
	kotak(Vector3(6, 1, -60), Vector3(30, 2, 0.2), 1, Color("8f9a80"))           # ujung jalan motor
	kotak(Vector3(30, 1.5, 10), Vector3(0.3, 3, 0.3), 1, Color("77736c"))        # tiang di jalur warga2
	kotak(Vector3(3, 0.25, 4), Vector3(1, 0.5, 1), 1, Color("5a7a8a"))           # benda setinggi lutut

static func ke3(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3(x, z, -y)

func kotak(p: Vector3, ukuran: Vector3, lapis: int, warna: Color) -> void:
	var badan := StaticBody3D.new()
	badan.collision_layer = lapis
	badan.position = p
	var bentuk := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = ukuran
	bentuk.shape = b
	badan.add_child(bentuk)
	var tampak := MeshInstance3D.new()
	var jala := BoxMesh.new()
	jala.size = ukuran
	var kulit := StandardMaterial3D.new()
	kulit.albedo_color = warna
	jala.material = kulit
	tampak.mesh = jala
	badan.add_child(tampak)
	add_child(badan)

func pasang_bahan(akar: Node3D, jenis: String, kunci := "") -> void:
	bahan += 1
	if not berwarna:
		return
	var kulit: Material
	if jenis == "orang":
		var s := StandardMaterial3D.new()
		s.albedo_texture = load("res://tekstur/orang_%s.png" % kunci)
		kulit = s
	else:
		var s := ShaderMaterial.new()
		s.shader = load("res://bahan/motor.gdshader")
		kulit = s
	for jala: MeshInstance3D in akar.find_children("*", "MeshInstance3D", true, false):
		jala.material_override = kulit

func daftarkan_bayangan(_akar: Node3D, _jenis: String) -> void:
	bayangan += 1
