extends SceneTree
## Build a local editor reference. Never place a second copy of runtime physics
## or a camera in the scene used for drafting.
const WORLD = preload("res://world/World.tscn")
const PLAYER = preload("res://player/Player.tscn")
const Surfaces = preload("res://integration/layout/surfaces.gd")
const DIRECTORY := "res://integration/layout/private/"
const OUTPUT := DIRECTORY+"ValleyPlan.scn"
const HASH := DIRECTORY+"ValleyPlan.sha256"
const SLOTS := ["Spawn","PlayArea","LandmarkSlot","Pavilion/Lookout","Pavilion/Ledge/Vista"]

func _initialize() -> void:
	create_timer(45.).timeout.connect(func(): quit(2))
	_build.call_deferred()

func _build() -> void:
	if FileAccess.file_exists(OUTPUT) and (not FileAccess.file_exists(HASH) or
			FileAccess.get_sha256(OUTPUT) != FileAccess.get_file_as_string(HASH).strip_edges()):
		push_error("ValleyPlan.scn has local edits. Move that copy before rebuilding.")
		quit(1)
		return
	var world := WORLD.instantiate() as Node3D
	root.add_child(world)
	await physics_frame
	var actor := PLAYER.instantiate() as CharacterBody3D
	var plan := Node3D.new()
	plan.name = "ValleyPlan"
	var layers := Surfaces.new()
	layers.terrain(plan,world.get_node("Valley/Earth"),actor.floor_max_angle)
	for lake in ["Shallows/Pool","Shallows/Spring"]:
		layers.water(plan,world.get_node(lake))
	for shape in world.find_children("*","CollisionShape3D",true,false):
		layers.obstacle(shape)
	layers.flush(plan)
	_mark(plan,world,actor.get_node("Body"))
	print("ValleyPlan / layers ",plan.get_child_count()," / shapes ",layers.shape_count,
		" + terrain / steep ",layers.steep_count," / angle ",snappedf(rad_to_deg(actor.floor_max_angle),.1))
	var success := layers.errors.is_empty() and _write(plan)
	for message in layers.errors:
		push_error(message)
	actor.free()
	plan.free()
	world.queue_free()
	await process_frame
	quit(0 if success else 1)

func _mark(plan: Node3D, world: Node3D, capsule: CollisionShape3D) -> void:
	var scale := CapsuleMesh.new()
	scale.radius = capsule.shape.radius
	scale.height = capsule.shape.height
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("ffc346")
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	scale.material = paint
	for path in SLOTS:
		var source := world.get_node(path) as Marker3D
		var mark := Marker3D.new()
		mark.name = source.name
		mark.transform = source.global_transform
		plan.add_child(mark)
		mark.owner = plan
		var human := MeshInstance3D.new()
		human.name = "Scale"
		human.transform = capsule.transform
		human.mesh = scale
		mark.add_child(human)
		human.owner = plan
		var tag := Label3D.new()
		tag.name = "Caption"
		tag.text = "%s   %+.2f m" % [source.name,source.global_position.y]
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.position = Vector3.UP*2.45
		tag.pixel_size = .001
		tag.fixed_size = true
		tag.font_size = 22
		tag.outline_size = 7
		tag.no_depth_test = true
		tag.outline_modulate = Color("273430")
		mark.add_child(tag)
		tag.owner = plan

func _write(plan: Node3D) -> bool:
	var scene := PackedScene.new()
	if scene.pack(plan) != OK or DirAccess.make_dir_recursive_absolute(DIRECTORY) != OK:
		push_error("Could not prepare layout scene")
		return false
	var temp := DIRECTORY+"Draft-%s.scn" % OS.get_process_id()
	if ResourceSaver.save(scene,temp,ResourceSaver.FLAG_COMPRESS) != OK:
		return false
	var saved := ResourceLoader.load(temp,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if not saved:
		return false
	var check := saved.instantiate()
	var valid := check.get_child_count() == plan.get_child_count()
	for cls in ["CollisionObject3D","CollisionShape3D","Camera3D","Light3D"]:
		valid = valid and check.find_children("*",cls,true,false).is_empty()
	for slot in SLOTS:
		var key: String = slot.get_file()
		valid = valid and check.get_node(key).transform.is_equal_approx(plan.get_node(key).transform)
	for key in ["Terrain","Hall","Grove","Gate","Crossing","Causeway","Spring","Pool","Treads"]:
		var layer := check.get_node_or_null(key) as MeshInstance3D
		valid = valid and layer != null and layer.mesh.get_surface_count() > 0
	check.free()
	if not valid:
		push_error("Missing drafting layers or runtime nodes leaked into the guide.")
		return false
	if DirAccess.rename_absolute(temp,OUTPUT) != OK:
		push_error("Could not write "+OUTPUT)
		return false
	var digest := FileAccess.open(HASH,FileAccess.WRITE)
	if not digest:
		return false
	digest.store_line(FileAccess.get_sha256(OUTPUT))
	digest.close()
	print("Open ",OUTPUT," in the 3D editor. Only a local placement reference.")
	return true
