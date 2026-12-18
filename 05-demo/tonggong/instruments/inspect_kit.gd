extends SceneTree
## Standalone geometry checks and angled material proof. No gameplay dependency.

const Kit: GDScript = preload("res://instruments/kit.gd")

func _init() -> void:
	create_timer(40.).timeout.connect(func() -> void: quit(2))
	call_deferred("_test")

func _test() -> void:
	var positions: Dictionary[String, Vector3] = {
		"book": Vector3(.714,.0325,.02), "tray": Vector3(-.834,.055,-.31),
		"brush": Vector3(-.392,.052,.366), "seal": Vector3(-.865,.16,.341),
		"lamp": Vector3(-1.366,.33,.461)}
	var group: Node3D = Node3D.new()
	root.add_child(group)
	for id: String in positions:
		var start: int = Time.get_ticks_usec()
		var prop: Node3D = Kit.make(id)
		group.add_child(prop)
		var anchor: Node3D = prop.get_node("ModelAnchor") as Node3D
		assert(anchor.transform == Transform3D.IDENTITY)
		var bounds: AABB
		for node: Node in anchor.get_children():
			assert(not node is Light3D)
			if node is MeshInstance3D:
				var part: MeshInstance3D = node as MeshInstance3D
				bounds = bounds.merge(part.get_aabb())
				assert(id != "lamp" or part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		print(id," extent ",bounds.size," center ",bounds.get_center()," build ms ",(Time.get_ticks_usec()-start)*.001)
		assert(bounds.get_center().length() < .0001)
		match id:
			"lamp": assert(absf(bounds.size.x-.38)<.001 and absf(bounds.size.y-.66)<.001)
			"book": assert((bounds.size-Vector3(1.48,.065,.96)).length()<.002)
			"tray": assert((bounds.size-Vector3(1.38,.11,.74)).length()<.002)
			"seal": assert((bounds.size-Vector3(.21,.32,.21)).length()<.0001)
			"brush": assert(absf(bounds.size.x-.59)<.001)
		prop.position = positions[id]
		if id == "book": prop.rotation.y = -.086
		if id == "tray": prop.rotation.y = .053
		if id == "brush": prop.rotation.y = .25
		if id == "seal": prop.rotation.y = .37
	if DisplayServer.get_name() != "headless":
		_room(group)
		for i: int in 10:
			await process_frame
		await RenderingServer.frame_post_draw
		var image: Image = root.get_texture().get_image()
		var code: Error = image.save_png("res://dev/kit.png")
		assert(code == OK)
	group.queue_free()
	await process_frame
	print("PASS | instruments")
	quit()

func _room(group: Node3D) -> void:
	var table: MeshInstance3D = MeshInstance3D.new()
	var slab: BoxMesh = BoxMesh.new()
	slab.size = Vector3(6,.04,6)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = preload("res://instruments/surface.gdshader")
	mat.set_shader_parameter(&"hue",Color("172529"))
	mat.set_shader_parameter(&"kind",4)
	table.mesh = slab
	table.material_override = mat
	table.position.y = -.02
	group.add_child(table)
	var camera: Camera3D = Camera3D.new()
	group.add_child(camera)
	camera.fov = 31.7
	camera.position = Vector3(-.145, 2.70, 2.64)
	camera.look_at(Vector3(-.145,.048,.067))
	var world: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(.59,.69,.79,1)
	env.ambient_light_energy = .26
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 5.2
	env.ssao_enabled = true
	env.ssao_radius = .28
	env.ssao_intensity = 3.3
	env.ssao_power = 1.65
	env.glow_enabled = true
	env.glow_normalized = true
	world.environment = env
	group.add_child(world)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.light_color = Color("ffe7c4")
	light.light_energy = 1.32
	light.rotation_degrees = Vector3(-40, -58, 0)
	light.directional_shadow_max_distance = 7
	light.shadow_enabled = true
	light.shadow_blur = 2.5
	group.add_child(light)
	var rim: DirectionalLight3D = DirectionalLight3D.new()
	rim.light_color = Color(.72,.87,1)
	rim.light_energy = .77
	rim.rotation_degrees = Vector3(-31, -138, 0)
	group.add_child(rim)
	var warm: OmniLight3D = OmniLight3D.new()
	warm.position = Vector3(-1.366,.264,.461)
	warm.light_color = Color("ff9443")
	warm.light_energy = .18
	warm.omni_range = 1.25
	group.add_child(warm)
