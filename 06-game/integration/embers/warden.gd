extends Node3D
## Retarget the approved NPC on the far side of the threshold. Kept separate
## from player motion and the band-centred first-person hand. No input here.
const SOURCE := "res://integration/embers/cast/Threshold.scn"
const EDITION := "tianyi-keeper/32bind-37motion-v1"
const Figure = preload("res://integration/doorway/figure.gd")
const Tailor = preload("res://player/tailor.gd")
var owner_figure: Figure
var rig: Skeleton3D
var timeline: AnimationPlayer
var bone := {}
var upper_length := .2833
var lower_length := .2574
const REFERENCE := 2.5
const ANCHOR := Vector3(.0,.0,.064)
const MARGIN := .005
var frozen := false
var reference_rot: Array[Quaternion] = []
var reference_pos := PackedVector3Array()
var reference_scale := PackedVector3Array()
var in_figure := Transform3D.IDENTITY
var in_skeleton := Transform3D.IDENTITY
var clearance := INF
var miss := .0
var solved_axis := Vector3.ZERO

func fit(figure: Figure) -> bool:
	if not ResourceLoader.exists(SOURCE):
		return false
	var src := ResourceLoader.load(SOURCE) as PackedScene
	if not src:
		return false
	var model := src.instantiate() as Node3D
	if not model:
		return false
	add_child(model)
	if model.get_meta(&"edition","")!=EDITION:
		return false
	rig = model.find_child("Skeleton3D",true,false) as Skeleton3D
	timeline = model.find_child("AnimationPlayer",true,false) as AnimationPlayer
	if not rig or not timeline or not timeline.has_animation("Idle"):
		return false
	for k in ["Spine","Chest","RightShoulder","Head","RightUpperArm","RightLowerArm","RightHand","RightThumb","RightFingers","RightPauldron","LeftPauldron","Hips","LeftCloth","RightCloth","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot","LeftUpperArm"]:
		bone[k]=rig.find_bone(k)
		if bone[k]==-1: return false
	var arm := rig.get_bone_global_rest(bone.RightUpperArm).origin
	var elbow := rig.get_bone_global_rest(bone.RightLowerArm).origin
	upper_length = arm.distance_to(elbow)
	lower_length = elbow.distance_to(rig.get_bone_global_rest(bone.RightHand).origin)
	# Only the stand-in parent faces +Z. The source and skeleton face -Z.
	rotation.y=PI
	scale=Vector3.ONE*.972
	timeline.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	timeline.play(&"Idle")
	timeline.advance(0.)
	timeline.seek(REFERENCE,true,true)
	for i in rig.get_bone_count():
		reference_rot.append(rig.get_bone_pose_rotation(i))
		reference_pos.append(rig.get_bone_pose_position(i))
		reference_scale.append(rig.get_bone_pose_scale(i))
	# Keep the 64 mm target in actor space. Do not round-trip through
	# world space when he pivots at the threshold.
	var part_node: Node3D = rig
	while part_node!=figure:
		if not part_node:
			return false
		in_figure = part_node.transform*in_figure
		part_node = part_node.get_parent() as Node3D
	in_skeleton = in_figure.affine_inverse()
	# The native scene is fitted offline. The keeper never owns a second
	# right hand and no surface is rebuilt on the way into this chapter.
	owner_figure=figure
	_facing(figure.right)
	figure.body.hide()
	figure.upper.hide()
	for leg in figure.legs:leg.hide()
	return true

func _align(idx: int, start: Vector3, end: Vector3) -> Basis:
	var y:=end.direction_to(start)
	var z:=Vector3.RIGHT.cross(y).normalized()
	var basis_=Basis(y.cross(z),y,z)
	rig.set_bone_global_pose(idx,Transform3D(basis_,start))
	return basis_

func _pose(lift: float, s: String, t: float, release_weight: float) -> void:
	var inspect := s=="truth"
	if inspect!=frozen:
		# Reset all animated translations and rotations on entry and exit.
		for i in reference_rot.size():
			rig.set_bone_pose_position(i,reference_pos[i])
			rig.set_bone_pose_rotation(i,reference_rot[i])
			rig.set_bone_pose_scale(i,reference_scale[i])
		frozen = inspect
	if not inspect:
		timeline.seek(fposmod(t,timeline.current_animation_length),true,true)
		if release_weight<=0.: return
	var f := 1.-smoothstep(.0,.48,lift)
	var clavicle := Quaternion(Vector3.BACK,deg_to_rad(-15.)*f)*Quaternion(Vector3.UP,deg_to_rad(4.)*f)
	# The shoulder must release with the wrist. Snapping straight into
	# idle makes the hand unreachable for the first frames after Esc.
	var weight:=1. if inspect else release_weight
	_bend(bone.Spine,Quaternion(Vector3.RIGHT,deg_to_rad(-7.)*f),weight)
	_bend(bone.Chest,Quaternion(Vector3.RIGHT,deg_to_rad(-5.)*f),weight)
	_bend(bone.RightShoulder,clavicle,weight)
	if not inspect: return
	for i in [bone.Head,bone.RightUpperArm,bone.RightLowerArm,bone.RightPauldron]:
		# Restore scale too. A decomposed global transform otherwise carries
		# a few parts per million from the previous look direction.
		rig.set_bone_pose_scale(i,reference_scale[i])
		rig.set_bone_pose_position(i,reference_pos[i])
		rig.set_bone_pose_rotation(i,reference_rot[i])

func _bend(index:int,bend:Quaternion,weight:float) -> void:
	var target:Quaternion=reference_rot[index]*bend
	if weight<1.: target=rig.get_bone_pose_rotation(index).slerp(target,weight)
	rig.set_bone_pose_rotation(index,target)

func serve(t:float,lift:float,s:String,age:float,release_weight:=.0) -> void:
	# Figure.reach repositions its fallback every tick and makes it visible.
	owner_figure.upper.hide()
	var w:=owner_figure.right
	_pose(lift,s,t,release_weight)
	var head:=rig.get_bone_global_pose(bone.Head)
	head.basis=head.basis * Basis.from_euler(Vector3(-.217+.13*lift,-.261*lift,.065*lift))
	if s=="truth":
		head.basis*=Basis(Vector3.RIGHT,.34*smoothstep(3.32,4.31,age))
	rig.set_bone_global_pose(bone.Head,head)
	var shoulder:=rig.get_bone_global_pose(bone.RightUpperArm).origin
	var start:=in_skeleton*(w.transform*ANCHOR)
	var axis:=shoulder.direction_to(start)
	var reach:=upper_length+lower_length-MARGIN
	clearance = (reach-shoulder.distance_to(start))*scale.x
	var d:=clampf(shoulder.distance_to(start),absf(upper_length-lower_length)+.002,reach)
	var bend:=Vector3(.83,-1.,.61).slide(axis).normalized()
	var first:=(upper_length*upper_length-lower_length*lower_length+d*d)/(2.*d)
	var elbow:=shoulder+axis*first+bend*sqrt(maxf(.0,upper_length*upper_length-first*first))
	var upper:=_align(bone.RightUpperArm,shoulder,elbow)
	var joint:=shoulder+axis*d
	_align(bone.RightLowerArm,elbow,joint)
	solved_axis = in_figure*rig.get_bone_global_pose(bone.RightHand).origin
	miss = solved_axis.distance_to(w.transform*ANCHOR)
	rig.set_bone_global_pose(bone.RightPauldron,Transform3D(Basis.IDENTITY.slerp(upper,.36),shoulder))
	var inside:=joint.lerp(elbow,.20)
	Tailor.fasten(owner_figure.lower,in_figure*inside,w)
	owner_figure.lower.basis=owner_figure.lower.basis*Basis.from_scale(Vector3(.63,1.,.63))

# Only the exposed dark facing inside the keeper's cuff, never the
# player's bands, stitches, eyelets, hand or bell. Keep the original UV.
func _facing(wrist: Node3D) -> void:
	var wrap := wrist.get_node("WristWrap") as MeshInstance3D
	var geometry:=wrap.mesh.surface_get_arrays(0)
	var colors:PackedColorArray=geometry[Mesh.ARRAY_COLOR]
	var points:PackedVector3Array=geometry[Mesh.ARRAY_VERTEX]
	for i in colors.size():
		var c:=colors[i]
		var p:=points[i]
		if p.z<.04 or c.g<c.r*1.18 or c.g<.085:
			continue
		var cloth:=Color("172326").lerp(Color("281e1a"),smoothstep(.045,.072,p.z))
		colors[i]=cloth.lightened(maxf(.0,.018*sin(atan2(p.y,p.x)*7.+p.z*101.)))
	var result:=ArrayMesh.new()
	geometry[Mesh.ARRAY_COLOR]=colors
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,geometry)
	result.surface_set_material(0,wrap.mesh.surface_get_material(0))
	wrap.mesh=result

# The source provides an idle clip. Drive the two new steps from distance
# along the heel prints, including the shorter pitch on the sixteen treads.
func walk(phase:float,weight:float,stairs:bool) -> void:
	var stride:=.402 if stairs else .544
	for i in 2:
		var side:="Left" if i==0 else "Right"
		var f:=fposmod(phase/TAU+.5*i,1.)
		var flight:=clampf(2.*f-1.,.0,1.)
		var height:=sin(PI*flight)
		var push:=.5-2.*f if f<.5 else smoothstep(.0,1.,flight)-.5
		var reach:=stride*push
		var rise:=height*(.183 if stairs else .124)+(.5*reach if stairs else .0)
		var depth:=clampf(.791-rise,.535,.831)
		var reach_l:=clampf(Vector2(depth,reach).length(),.49,.8328)
		var thigh:=atan2(reach,depth)+acos(clampf((.40556*.40556+reach_l*reach_l-.42777*.42777)/(.81112*reach_l),-1.,1.))
		var knee:=acos(clampf((.40556*.40556+.42777*.42777-reach_l*reach_l)/(.81112*.42777),-1.,1.))-PI
		var boot:float=.218*height-thigh-knee
		for joint in ["UpperLeg","LowerLeg","Foot","Cloth"]:
			var b:int=bone[side+joint]
			var turn:float={"UpperLeg":thigh,"LowerLeg":knee,"Foot":boot,"Cloth":.626*thigh+.083*height}[joint]
			var q:Quaternion=reference_rot[b]
			rig.set_bone_pose_rotation(b,q.slerp(Quaternion(Vector3.RIGHT,turn),weight))
	var b:int=bone.LeftUpperArm
	rig.set_bone_pose_rotation(b,reference_rot[b]*Quaternion(Vector3.RIGHT,-.29*cos(phase)*weight))
