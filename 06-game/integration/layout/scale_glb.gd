extends SceneTree
## Optional modelling handoff. Run after build.gd with -- --out=.../ValleyPlan.glb
## Exports only collision references, elevations, water and scale markers.
const Guide = preload("res://integration/layout/build.gd")

func _initialize() -> void:
	var dest := ""
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--out="):
			dest = option.trim_prefix("--out=")
	if not dest.is_absolute_path() or dest.get_extension().to_lower() != "glb":
		printerr("Specify a new absolute output path with -- --out=.../ValleyPlan.glb")
		quit(2)
		return
	if FileAccess.file_exists(dest):
		printerr("Output already exists. Use a new file name.")
		quit(2)
		return
	if not FileAccess.file_exists(Guide.OUTPUT) or not FileAccess.file_exists(Guide.HASH) or \
			FileAccess.get_sha256(Guide.OUTPUT) != FileAccess.get_file_as_string(Guide.HASH).strip_edges():
		printerr("First run res://integration/layout/build.gd to create the reference scene.")
		quit(2)
		return
	var packed := load(Guide.OUTPUT) as PackedScene
	var model := packed.instantiate() as Node3D
	var valid := _export(model,dest)
	model.free()
	quit(0 if valid else 1)

func _export(model: Node3D, dest: String) -> bool:
	for slot in Guide.SLOTS:
		var name: String = slot.get_file()
		var marker := model.get_node(name)
		marker.get_node("Caption").free()
		marker.get_node("Scale").name = name+"_Scale"
	for layer in model.get_children():
		if not layer.visible:
			layer.free()
	# Shader lines are editor aids. Give the portable mesh simple vertex colours.
	var terrain := model.get_node("Terrain") as MeshInstance3D
	var arrays := terrain.mesh.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in points.size():
		var shade := Color("70947c").lerp(Color("ceb989"),smoothstep(.5,28.,points[i].y))
		colours[i] = shade.lerp(Color("d9bb93"),colours[i].r).srgb_to_linear()
	arrays[Mesh.ARRAY_COLOR] = colours
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mesh.surface_set_material(0,mat)
	terrain.mesh = mesh
	var gltf := GLTFDocument.new()
	var data := GLTFState.new()
	if gltf.append_from_scene(model,data) != OK or gltf.write_to_filesystem(data,dest) != OK:
		push_error("Could not create scale reference.")
		return false
	var check := GLTFState.new()
	if gltf.append_from_file(dest,check) != OK:
		push_error("The exported model cannot be read back.")
		return false
	var readback := gltf.generate_scene(check)
	var valid := true
	for slot in Guide.SLOTS:
		var key: String = slot.get_file()
		var mark := readback.find_child(key,true,false) as Node3D
		valid = valid and mark != null and mark.transform.is_equal_approx(model.get_node(key).transform)
	for key in ["Terrain","Crossing","Gate","Hall","Treads","Gallery","Ledge"]:
		var volume := readback.find_child(key,true,false) as MeshInstance3D
		valid = valid and volume != null and volume.mesh.get_aabb().is_equal_approx(model.get_node(key).mesh.get_aabb())
	readback.free()
	if not valid:
		push_error("Marker or mesh bounds changed during round trip.")
	else:
		print("ValleyPlan / GLB units and extents verified.")
	return valid
