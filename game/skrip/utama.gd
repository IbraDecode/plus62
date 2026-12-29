extends Node3D
## Adegan fondasi: membuktikan mesin, model, dan penyusunan aplikasi berjalan di perangkat.

var _motor: Node3D
var _teks: Label
var _bingkai := PackedFloat32Array()

func _ready() -> void:
	var lingkungan := Environment.new()
	lingkungan.background_mode = Environment.BG_COLOR
	lingkungan.background_color = Color("101116")
	lingkungan.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lingkungan.ambient_light_color = Color("cdd6e4")
	lingkungan.ambient_light_energy = 0.55
	var dunia := WorldEnvironment.new()
	dunia.environment = lingkungan
	add_child(dunia)
	var matahari := DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-38, 40, 0)
	matahari.light_color = Color("ffe0b8")
	matahari.light_energy = 1.6
	add_child(matahari)
	_motor = load("res://model/motor.glb").instantiate()
	_motor.position = Vector3(-0.63, 0, 0)
	var poros := Node3D.new()
	poros.name = "Poros"
	add_child(poros)
	poros.add_child(_motor)
	var bahan := ShaderMaterial.new()
	bahan.shader = load("res://bahan/motor.gdshader")
	for jala: MeshInstance3D in _motor.find_children("*", "MeshInstance3D", true, false):
		jala.material_override = bahan
	var kamera := Camera3D.new()
	add_child(kamera)
	kamera.fov = 40
	kamera.look_at_from_position(Vector3(1.9, 1.35, 2.6), Vector3(0, 0.5, 0))
	kamera.keep_aspect = Camera3D.KEEP_HEIGHT if get_viewport().get_visible_rect().size.aspect() > 1.0 else Camera3D.KEEP_WIDTH
	var lapis := CanvasLayer.new()
	add_child(lapis)
	_teks = Label.new()
	_teks.position = Vector2(24, 48)
	_teks.add_theme_font_size_override("font_size", 28)
	lapis.add_child(_teks)

func _process(delta: float) -> void:
	get_node("Poros").rotate_y(delta * 0.4)
	_bingkai.append(delta)
	if _bingkai.size() >= 30:
		var jumlah := 0.0
		for d in _bingkai:
			jumlah += d
		_teks.text = "+62  v%s\n%d fps\n%s" % [ProjectSettings.get_setting("application/config/version"), roundi(_bingkai.size() / jumlah), RenderingServer.get_video_adapter_name()]
		_bingkai.clear()
