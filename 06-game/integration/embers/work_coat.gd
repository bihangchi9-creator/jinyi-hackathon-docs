extends RefCounted
## The carpenter's sleeves share the existing uncoloured cut. His left
## wrist inherits the former arm pivot and terminates at the old sleeve end.
const Figure = preload("res://integration/doorway/figure.gd")
const Sleeves = preload("res://integration/embers/sleeves.gd")
const Wrist = preload("res://player/wrist.gd")
const WORK = preload("res://integration/embers/work_coat.gdshader")
const ELBOW := Vector3(.068,-.262,0.)
const CUFF := Vector3(.039,-.496,.119)
var actor: Figure
var left: Wrist
var arms: Array[ShaderMaterial] = []

func bind_worker(worker: Figure,cut: Mesh) -> void:
	actor = worker
	actor.left.get_node("SleeveL").hide()
	left = Wrist.new()
	left.name = "WorkWristL"
	actor.left.add_child(left)
	left.build(false,true)
	left.position = CUFF
	var z := (ELBOW-CUFF).normalized().slerp(Vector3.UP,.36)
	var y := Vector3(.72,0.,.94).slide(z).normalized()
	left.basis = Basis(-y.cross(z),y,z)
	# Resting fingers close from the little finger inwards.
	left.pose(0.,.208,5.)
	left.form.bend(0,.147,-.053,.911,1.163,.661)
	left.form.bend(1,.212,-.014,.995,1.22,.728)
	left.form.bend(2,.26,.023,1.074,1.275,.818)
	left.form.bend(3,.314,.069,1.127,1.292,.873)
	left.form.oppose(.109)
	for side in [-1.,1.]:
		var cloth := ShaderMaterial.new()
		cloth.shader = WORK
		cloth.set_shader_parameter("side",side)
		var sleeve := MeshInstance3D.new()
		sleeve.name = "WorkSleeveR" if side<0. else "WorkSleeveL"
		sleeve.mesh = cut
		sleeve.extra_cull_margin = 1.28
		sleeve.material_override = cloth
		worker.add_child(sleeve)
		arms.append(cloth)
	pose()

func pose() -> void:
	# Figure still solves the right arm. Read it after animate(), including
	# the breathing offset, and replace just the render surfaces.
	actor.upper.hide()
	actor.lower.hide()
	var joint := actor.body.transform*Vector3(-.187,.42,0.)
	Sleeves.fit_arm(arms[0],-1.,joint,actor.lower.position,actor.right.position,0.,0.)
	var arm := actor.body.transform*actor.left.transform
	Sleeves.fit_arm(arms[1],1.,arm.origin,arm*ELBOW,arm*CUFF,0.,0.)
