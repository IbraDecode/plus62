extends SceneTree
## Foto dunia tanpa permainan: -- kam=kos,jalan keluar=/folder mutu=sedang
const KAM := {
	"kos": [58, 7.4, 1.7, 52, 16, 1.5], "jalan": [30, 75.6, 1.7, 60, 74.5, 1.6], "gang": [101, 66, 1.7, 101, 40, 1.4], "tengah": [18, 39, 1.7, 48, 40, 1.6],
	"warung": [94, 78.2, 1.7, 93.6, 70, 1.6], "bengkel": [22, 78.4, 1.8, 22, 68, 1.7], "kebun": [38, 5, 1.7, 35, 14, 1.8], "musala": [52, 39.2, 1.7, 40, 43, 2],
	"simpang": [9, 78.5, 1.8, 30, 70, 2], "atas": [60, -45, 75, 60, 38, 0], "kursi": [92.6, 73.8, 1.3, 91.7, 71.9, 0.4], "orang": [52.8, 7.6, 1.45, 53.6, 11.0, 0.8]}

func _initialize() -> void:
	_jalan.call_deferred()

func _jalan() -> void:
	var arg := {}
	for a in OS.get_cmdline_user_args():
		var p := a.split("=")
		arg[p[0]] = p[1]
	var dunia := Dunia.new()
	root.add_child(dunia)
	dunia.muat()
	dunia.atur_waktu(arg.get("waktu", "sore"))
	dunia.atur_mutu(arg.get("mutu", "sedang"))
	var letak := [["pemain", 52.8, 11.0, 180.0, "diam"], ["kadek", 53.8, 11.0, 170.0, "diam"], ["rahmat", 95.2, 69.0, 180.0, "diam"], ["warga1", 101.2, 58.0, 170.0, "jalan"]]
	for l: Array in letak:
		var o := (load("res://model/orang_%s.glb" % l[0]) as PackedScene).instantiate() as Node3D
		dunia.add_child(o)
		o.position = Dunia.ke3(l[1], l[2], 0.15 if l[0] == "rahmat" else 0.0)
		o.rotation.y = deg_to_rad(float(l[3]) + 180.0 - 180.0)
		dunia.pasang_bahan(o, "orang", l[0])
		dunia.daftarkan_bayangan(o, "orang")
		var main_ := o.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		main_.play(l[4])
	for b: Dictionary in dunia.data.benda:
		if str(b.jenis).begins_with("motor"):
			var m := (load("res://model/%s.glb" % ("motor" if b.jenis == "motor_pemain" else "motor_jauh")) as PackedScene).instantiate() as Node3D
			dunia.add_child(m)
			m.position = Dunia.ke3(b.x, b.y, b.z)
			m.rotation.y = deg_to_rad(b.h)
			dunia.pasang_bahan(m, "motor", str(int(b.get("warna", 0))))
			dunia.daftarkan_bayangan(m, "motor")
			if b.jenis == "motor_pemain":
				dunia.pasang_lampu(m)
	var kamera := Camera3D.new()
	kamera.near = 0.08
	kamera.far = 420.0
	root.mesh_lod_threshold = float(arg.get("lod", 2))
	root.add_child(kamera)
	for nama: String in str(arg.get("kam", "kos")).split(","):
		var k: Array = KAM[nama]
		kamera.fov = float(arg.get("fov", 55))
		kamera.look_at_from_position(Dunia.ke3(k[0], k[1], k[2]), Dunia.ke3(k[3], k[4], k[5]))
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		print(nama, " gambar=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " segitiga=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " tekstur_MB=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576)
		root.get_texture().get_image().save_png("%s/g_%s.png" % [arg.get("keluar", "/tmp"), nama])
	quit()
