extends SceneTree
## Prepare one door character from the team's unchanged Warden 2.1 scene.
## Run inside an isolated import of shuran/ming-warden/v001. The target is a
## new native PackedScene, outside this project's resource tree.
const INPUT := "res://models/warden/Warden.glb"
const ORIGINAL := "08b9922cc260526980cf76a851f9d2a69de43ec0baf15823df1fb4721409ddda"
const REVISION := "ming-warden/v001-62937c2-iso6"
var instance: Node3D

func _initialize() -> void:
	call_deferred("_bake")

func _bake() -> void:
	var args := OS.get_cmdline_user_args()
	var ok := args.size()==1 and args[0].is_absolute_path() and args[0].ends_with(".scn")
	if ok and not FileAccess.file_exists(args[0]) and FileAccess.get_sha256(INPUT)==ORIGINAL:
		ok = prepare(args[0])
	else:
		ok = false
	if instance:
		instance.free()
	if not ok:
		push_error("Refused missing, mismatched or already exported keeper")
	quit(0 if ok else 1)

func prepare(path: String) -> bool:
	var original := load(INPUT) as PackedScene
	if not original:
		return false
	instance = original.instantiate() as Node3D
	var rig := instance.find_child("Skeleton3D",true,false) as Skeleton3D
	var anim := instance.find_child("AnimationPlayer",true,false) as AnimationPlayer
	if not rig or rig.get_bone_count()!=37 or not anim or not anim.has_animation("Idle"):
		return false
	var used := anim.get_animation("Idle").duplicate(true) as Animation
	var only := AnimationLibrary.new()
	only.add_animation(&"Idle",used)
	for lib in anim.get_animation_library_list():
		anim.remove_animation_library(lib)
	if anim.add_animation_library(&"",only)!=OK:
		return false
	var removed := 0
	var faces := 0
	var parts := 0
	for part in rig.get_children():
		if not part is MeshInstance3D:
			continue
		parts+=1
		part.custom_aabb=AABB(Vector3(-.84,-.11,-1.),Vector3(1.68,2.16,1.94))
		if part.name=="Garment":
			removed = _mitten(part)
		_tone(part)
		var geometry: Mesh = part.mesh
		for s in geometry.get_surface_count():
			faces+=int(geometry.surface_get_array_index_len(s)/3.)
	print("KEEPER layers ",parts," bones ",rig.get_bone_count()," removed ",removed," retained ",faces," clips ",anim.get_animation_list())
	if parts<3 or removed!=1478 or faces!=108020:
		return false
	instance.name="ThresholdKeeper"
	instance.set_meta(&"edition",REVISION)
	var scene := PackedScene.new()
	if scene.pack(instance)!=OK:
		return false
	if ResourceSaver.save(scene,path,ResourceSaver.FLAG_BUNDLE_RESOURCES|ResourceSaver.FLAG_COMPRESS)!=OK:
		return false
	var dependencies:=ResourceLoader.get_dependencies(path)
	print("KEEPER embedded dependencies ",dependencies," SHA ",FileAccess.get_sha256(path))
	return dependencies.is_empty()

# In the submitted GLB the fingers, thumb and bare palm have their own
# dominant influences, but share surfaces with the costume. Only fork
# the index buffers of this instance. Leave both the GLB and rig intact.
func _mitten(part: MeshInstance3D) -> int:
	var src := part.mesh
	var skin := part.skin
	var replace := PackedByteArray()
	replace.resize(skin.get_bind_count())
	for i in replace.size():
		var b:=skin.get_bind_name(i)
		replace[i]=int(b in [&"RightHand",&"RightFingers",&"RightThumb"])
	var coat:=ArrayMesh.new()
	var cut:=0
	for s in src.get_surface_count():
		var data:=src.surface_get_arrays(s)
		var joints:PackedInt32Array=data[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
		var triangles:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		var retained:=PackedInt32Array()
		var skip:=PackedByteArray()
		skip.resize(data[Mesh.ARRAY_VERTEX].size())
		var stride:=int(joints.size()/float(skip.size()))
		for i in skip.size():
			var j:=i*stride
			var win:=j
			for a in range(1,stride):
				if weights[j+a]>weights[win]:
					win=j+a
			skip[i]=replace[joints[win]]
		for j in range(0,triangles.size(),3):
			var a:=triangles[j]
			var b:=triangles[j+1]
			var c:=triangles[j+2]
			if skip[a] or skip[b] or skip[c]:
				cut+=1
				continue
			retained.append(a)
			retained.append(b)
			retained.append(c)
		data[Mesh.ARRAY_INDEX]=retained
		coat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		coat.surface_set_material(s,src.surface_get_material(s))
	part.mesh=coat
	return cut

func _tone(part: MeshInstance3D) -> void:
	for s in part.mesh.get_surface_count():
		var mat:=part.mesh.surface_get_material(s).duplicate() as StandardMaterial3D
		if mat:
			var colour:=Color("65656c")
			if part.name=="Bronze":colour=Color("656168")
			elif part.name=="Visage":colour=Color("464550")
			mat.albedo_color *= colour
			mat.metallic*=.5
			mat.roughness=maxf(mat.roughness,.62)
			mat.rim_enabled=true
			mat.rim=.103
			mat.rim_tint=.87
			part.set_surface_override_material(s,mat)
