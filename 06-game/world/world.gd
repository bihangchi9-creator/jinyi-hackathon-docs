extends Node3D
const Land = preload("res://world/terrain/land.gd")

func ground_material(at: Vector3) -> StringName:
	if at.y < Land.WATER-.01 and Land.basin(at.x,at.z)<1.02:
		return &"water"
	if at.y >= Land.BLUFF+.10 and Vector2(at.x-49.,at.z+43.).length()<10.5:
		return &"stone" if at.distance_to($Pavilion/Lookout.global_position)<2.78 else &"wood"
	if absf(at.z-30.)<1.41 and absf(at.x-30.)<=16.05 and at.y>1.84:
		return &"wood"
	if at.z < -46. and at.x > 39. and $Valley.steps.contains(at):
		return &"stone"
	if Land.in_court(at.x,at.z) or Land.is_road(at.x,at.z) or (absf(at.x)<1.3 and absf(at.z+63.2)<1.2):
		return &"stone"
	return &"soil" if Land.trail_distance(at.x,at.z) <1.25 else &"grass"

func _ready() -> void:
	$Outcrops.populate($Grove.tree_positions())
	var hall: Node3D = $Court/Hall
	hall.reparent($LandmarkSlot,false)
	hall.position = Vector3.ZERO

func replace_landmark(scene: PackedScene) -> void:
	var hall := scene.instantiate() as Node3D
	var old := $LandmarkSlot/Hall
	$LandmarkSlot.remove_child(old)
	old.queue_free()
	hall.name = "Hall"
	hall.rotation.y = PI
	$LandmarkSlot.add_child(hall)
