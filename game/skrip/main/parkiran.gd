extends RefCounted
## Motor parkir: satu jala bersama dan satu penghalang per motor.

const Motor := preload("res://skrip/main/motor.gd")

static func buat(letak: Vector3, arah: float) -> StaticBody3D:
	var badan := StaticBody3D.new()
	badan.collision_layer = 4
	badan.collision_mask = 0
	badan.position = letak
	badan.rotation.y = arah
	var model: Node3D = (load("res://model/motor_jauh.glb") as PackedScene).instantiate()
	model.rotation.x = Motor.MIRING_PARKIR
	for jala: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		jala.visibility_range_end = 70.0
	badan.add_child(model)
	var kotak := BoxShape3D.new()
	kotak.size = Vector3(1.86, 1.0, 0.5)
	var bentuk := CollisionShape3D.new()
	bentuk.shape = kotak
	bentuk.position = Vector3(0.36, 0.5, 0)
	badan.add_child(bentuk)
	return badan
