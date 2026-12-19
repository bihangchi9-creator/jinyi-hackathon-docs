extends "res://player/keeper/locomotion.gd"
## One visible body on the existing valley camera. The main story uses
## the first-person wrists and the separately fitted threshold double.
const Steps = preload("res://player/warden_steps.gd")
var footing: Steps
var contact: ContactPose
var reach := 0.

func _ready() -> void:
	super._ready()
	visibility_changed.connect(_on_visibility)
	_on_visibility()

func _on_visibility() -> void:
	player.active = is_visible_in_tree()

# Preserve Contact's world-space target on the retargeted 37-bone skeleton.
# The first-person player never requests this third-person overlay.
func set_reach(target: Vector3, strength: float) -> void:
	if not contact:
		if strength <= 0.: return
		contact=ContactPose.new()
		skeleton.add_child(contact)
	contact.aim=target
	if reach<=0. and strength>0.:
		contact.right=to_local(target).x>=-.035
	reach=clampf(strength,0.,1.)

func pose(dt: float, speed: float, vertical: float, grounded: bool, phase: float, turn: float) -> void:
	super.pose(dt,speed,vertical,grounded,phase,turn)
	if not is_visible_in_tree(): return
	if not footing:
		footing=Steps.new()
		skeleton.add_child(footing)
	if clip==&"Walk":
		var stride:=lerpf(1.75,3.3,smoothstep(3.1,6.4,speed))
		player.speed_scale=clampf(player.current_animation_length*speed/stride,.52,2.12)
	footing.sample(self,dt,speed,phase,grounded and clip!=&"Jump")
	if not contact: return
	var amount:=reach*(1.-smoothstep(.4,2.6,speed)) if grounded and to_local(contact.aim).z<0. else 0.
	contact.influence=move_toward(contact.influence,amount,dt*5.8)
	contact.active=contact.influence>0.

class ContactPose extends SkeletonModifier3D:
	var right:=true
	var aim:=Vector3.ZERO

	func _init() -> void:
		influence=0.

	func _process_modification_with_delta(_delta:float) -> void:
		var rig:=get_skeleton()
		var goal:=rig.to_local(aim)
		var spine:=rig.find_bone("Spine")
		var yaw:=clampf(atan2(-goal.x,-goal.z),-.74,.74)
		var orient:=Basis(Vector3.UP,yaw*.39)*Basis(Vector3.RIGHT,-.11)
		rig.set_bone_pose_rotation(spine,orient.get_rotation_quaternion()*rig.get_bone_pose_rotation(spine))
		var side:="Right" if right else "Left"
		var arm:=rig.find_bone(side+"UpperArm")
		var fore:=rig.find_bone(side+"LowerArm")
		var hand:=rig.find_bone(side+"Hand")
		var root:=rig.get_bone_global_pose(arm).origin
		var axis:=root.direction_to(goal)
		if axis.is_zero_approx(): return
		var a:=rig.get_bone_rest(fore).origin.length()
		var b:=rig.get_bone_rest(hand).origin.length()+rig.get_bone_rest(rig.find_bone(side+"Fingers")).origin.length()
		var length:=clampf(goal.distance_to(root),.19,a+b-.007)
		var run:=(a*a-b*b+length*length)/(2.*length)
		var pole:=Vector3(.62 if right else -.62,-1.,.3).slide(axis).normalized()
		var elbow:=axis*run+pole*sqrt(maxf(0.,a*a-run*run))
		var upper:=Quaternion(Vector3.DOWN,elbow.normalized())
		var lower:=Quaternion(Vector3.DOWN,(axis*length-elbow).normalized())
		var shoulder:=rig.get_bone_global_pose(rig.get_bone_parent(arm)).basis.orthonormalized().get_rotation_quaternion()
		rig.set_bone_pose_rotation(arm,shoulder.inverse()*upper)
		rig.set_bone_pose_rotation(fore,upper.inverse()*lower)
		rig.set_bone_pose_rotation(hand,Quaternion.IDENTITY)
		rig.set_bone_pose_rotation(rig.find_bone(side+"Pauldron"),Quaternion.IDENTITY.slerp(shoulder.inverse()*upper,.42))

var climber:Grip

func hold_trunk(enable:bool,cycle:float,dt:float) -> void:
	if not climber:
		if not enable: return
		climber=Grip.new()
		skeleton.add_child(climber)
		climber.influence=0.
	if enable:
		play_clip(&"Idle",.17)
		if footing: footing.active=false
		if contact: contact.active=false
		climber.cycle=cycle
	climber.influence=move_toward(climber.influence,1. if enable else 0.,dt*5.25)
	climber.active=climber.influence>.0

class Grip extends SkeletonModifier3D:
	var cycle:=0.
	func _process_modification_with_delta(_dt:float) -> void:
		var rig:=get_skeleton()
		for j in 2:
			var side:="Left" if j==0 else "Right"
			var sign_:=2.*j-1.
			var stride:=sin(cycle+PI*j)
			var swing:=cos(cycle+PI*j)
			var target:=Vector3(sign_*.204,1.48+.193*stride,-.459+.121*maxf(.0,swing))
			bend(rig,side,"UpperArm","LowerArm","Hand",target,Vector3(sign_*.7,-1.,.42))
			var boot:=Vector3(sign_*.18,.314-.154*stride,-.286+.093*maxf(.0,-swing))
			bend(rig,side,"UpperLeg","LowerLeg","Foot",boot,Vector3(sign_*.62,.11,-1.))

	func bend(rig:Skeleton3D,side:String,u:String,v:String,w:String,target:Vector3,pole:Vector3) -> void:
		var arm:=rig.find_bone(side+u)
		var fore:=rig.find_bone(side+v)
		var end:=rig.find_bone(side+w)
		var root:=rig.get_bone_global_pose(arm).origin
		var parent_pose:=rig.get_bone_global_pose(rig.get_bone_parent(arm)).basis.orthonormalized().get_rotation_quaternion()
		var dir:=root.direction_to(target)
		var a:=rig.get_bone_rest(fore).origin.length()
		var b:=rig.get_bone_rest(end).origin.length()
		var dist:=clampf(root.distance_to(target),.16,a+b-.008)
		var k:=(a*a-b*b+dist*dist)/(2.*dist)
		var middle:=dir*k+pole.slide(dir).normalized()*sqrt(maxf(.0,a*a-k*k))
		var thigh:=Quaternion(Vector3.DOWN,middle.normalized())
		var shin:=Quaternion(Vector3.DOWN,(dir*dist-middle).normalized())
		rig.set_bone_pose_rotation(arm,parent_pose.inverse()*thigh)
		rig.set_bone_pose_rotation(fore,thigh.inverse()*shin)
		if w=="Foot":
			rig.set_bone_pose_rotation(end,shin.inverse()*Quaternion(Vector3.RIGHT,.49))
		else:
			rig.set_bone_pose_rotation(end,Quaternion.IDENTITY)
			rig.set_bone_pose_rotation(rig.find_bone(side+"Pauldron"),Quaternion.IDENTITY.slerp(parent_pose.inverse()*thigh,.47))


# The tour keeps the fitted hands, sleeves and 37 joints on the same rig.
# The clip has water at y=1.555. Our collision capsule floats at y=1.16.
var boxer:Practice
var water_offset:=0.

func outdoors(dt:float,wet:bool,speed:float,jab:float) -> void:
	if wet:
		if footing: footing.active=false
		if contact: contact.active=false
		play_clip(&"Swim",.26)
		player.speed_scale=clampf(.55+.38*speed,.55,1.7)
	elif clip==&"Swim":
		play_clip(&"Idle",.24)
		player.speed_scale=1.
	if wet or water_offset<0.:
		water_offset=move_toward(water_offset,-.394 if wet else .0,dt*1.94)
		$Rig.position.y=water_offset
	if not boxer and jab>=0.:
		boxer=Practice.new()
		skeleton.add_child(boxer)
	if boxer:
		boxer.active=jab>=0.
		if boxer.active:
			boxer.beat=jab
			boxer.influence=smoothstep(.0,.125,jab)*(1.-smoothstep(.392,.64,jab))

class Practice extends Grip:
	var beat:=.0
	func _process_modification_with_delta(_dt:float) -> void:
		var rig:=get_skeleton()
		var drive:=smoothstep(.145,.237,beat)*(1.-smoothstep(.26,.465,beat))
		var hip:=rig.find_bone("Spine")
		var head:=rig.find_bone("Neck")
		var twist:=lerpf(-.26,.47,drive)
		rig.set_bone_pose_rotation(hip,Quaternion(Vector3.UP,twist)*Quaternion(Vector3.RIGHT,-.097-.089*drive))
		rig.set_bone_pose_rotation(head,Quaternion(Vector3.UP,-twist*.75)*Quaternion(Vector3.RIGHT,.12))
		var fist:=Vector3(.27,1.34,-.31).lerp(Vector3(.067,1.425,-.831),drive)
		bend(rig,"Right","UpperArm","LowerArm","Hand",fist,Vector3(.55,-1.,.61))
		bend(rig,"Left","UpperArm","LowerArm","Hand",Vector3(-.225,1.402,-.325+.088*drive),Vector3(-.341,-1.,.45))
		for side in ["Left","Right"]:
			var palm:=rig.find_bone(side+"Hand")
			var curl:=1. if side=="Right" else -1.
			rig.set_bone_pose_rotation(palm,Quaternion(Vector3.UP,-curl*.78))
			rig.set_bone_pose_rotation(rig.find_bone(side+"Fingers"),Quaternion(Vector3.BACK,-1.4*curl))
			rig.set_bone_pose_rotation(rig.find_bone(side+"Thumb"),Quaternion(Vector3.DOWN,.6*curl))
