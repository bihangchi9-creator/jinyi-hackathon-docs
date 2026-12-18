extends SceneTree
## Offline conversion only. Run after python3 -B atelier/authoring/hands_sculpt.py.

func _initialize() -> void:
	for id: String in ["artisan", "cotton"]:
		var data: FileAccess = FileAccess.open("res://atelier/authoring/hands_" + id + ".bin", FileAccess.READ)
		var n: int = data.get_32()
		var indices: int = data.get_32()
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = bytes_to_var(_wrap(data.get_buffer(n*12),TYPE_PACKED_VECTOR3_ARRAY,n))
		arrays[Mesh.ARRAY_NORMAL] = bytes_to_var(_wrap(data.get_buffer(n*12),TYPE_PACKED_VECTOR3_ARRAY,n))
		arrays[Mesh.ARRAY_TEX_UV] = bytes_to_var(_wrap(data.get_buffer(n*8),TYPE_PACKED_VECTOR2_ARRAY,n))
		arrays[Mesh.ARRAY_COLOR] = bytes_to_var(_wrap(data.get_buffer(n*16),TYPE_PACKED_COLOR_ARRAY,n))
		arrays[Mesh.ARRAY_INDEX] = data.get_buffer(indices*4).to_int32_array()
		data.close()
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var path: String = "res://atelier/" + id + ".res"
		var err: Error = ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)
		print(path, " ", mesh.get_aabb(), " ", error_string(err))
		if err == OK:
			DirAccess.remove_absolute("res://atelier/authoring/hands_" + id + ".bin")
		if err != OK:
			quit(1)
			return
	quit()


func _wrap(content: PackedByteArray, kind: int, n: int) -> PackedByteArray:
	var header: PackedByteArray = PackedInt32Array([kind,n]).to_byte_array()
	header.append_array(content)
	return header
