extends SkeletonModifier3D
## Valley locomotion. Sample the same contact phases as the controller,
## then fit the two boots of Warden 2.1 to the actual treads underfoot.
## The character's root, collision and airborne clip stay with their owners.
const REACH:=.405556+.427778-.0002
var thighs:=PackedInt32Array()
var shins:=PackedInt32Array()
var boots:=PackedInt32Array()
var hips:int
var levels:=[0.,0.]
var normals:=[Vector3.UP,Vector3.UP]
var goals:=[Vector3.ZERO,Vector3.ZERO]
var pitches:=[0.,0.]
var run:=.0
var settle:=.0
var ray:=PhysicsRayQueryParameters3D.new()

func _ready() -> void:
	var rig:=get_skeleton()
	hips=rig.find_bone("Hips")
	for side in ["Left","Right"]:
		thighs.append(rig.find_bone(side+"UpperLeg"))
		shins.append(rig.find_bone(side+"LowerLeg"))
		boots.append(rig.find_bone(side+"Foot"))
	ray.collision_mask=1|16
	influence=0.

func sample(actor:Node3D,dt:float,speed:float,phase:float,grounded:bool) -> void:
	if not grounded:
		influence=0.
		active=false
		settle=0.
		return
	run=smoothstep(3.10,6.40,speed)
	var moving:=smoothstep(.26,1.64,speed)
	var length:=lerpf(1.75,3.30,run)
	var contact:=lerpf(.762,.731,run)/length
	for i in 2:
		var side:=2.*i-1.
		var f:=fposmod(phase/TAU+.5*i,1.)
		var lead:=lerpf(.335,.285,run)
		var z:=f*length-lead
		var lift:=.0
		var tip:=.19
		if f<contact:
			var press:=f/contact
			tip*=1.-smoothstep(.0,.21,press)
			tip-=(.62+.22*run)*smoothstep(.63,1.,press)
		else:
			var u:=(f-contact)/(1.-contact)
			var rear:=length*contact-lead
			var carry:=lerpf(.107,.223,run)
			z=cubic_interpolate(rear,-lead,rear-(lead+rear)-carry,-lead+(lead+rear)+carry,u)
			lift=sin(PI*u)*(.076+run*(.198+.119*cos(PI*u)))
			tip=-(.62+.22*run)*(1.-smoothstep(.30,.89,u))+.19*smoothstep(.79,1.,u)
		pitches[i]=tip*moving
		var boot:=Vector3(.102*side,.0,lerpf(0.,z,moving))
		var point:=actor.to_global(boot)
		ray.from=point+Vector3.UP*.45
		ray.to=point-Vector3.UP*.4
		var hit:=actor.get_world_3d().direct_space_state.intersect_ray(ray)
		var normal:=Vector3.UP
		var step:=.0
		if not hit.is_empty() and hit.normal.y>.66:
			step=clampf(hit.position.y-point.y,-.29,.32)
			normal=actor.global_basis.transposed()*hit.normal
		normals[i]=normals[i].lerp(normal,1.-exp(-dt*38.)).normalized()
		levels[i]=move_toward(levels[i],step,dt*6.6)
		var angle:float=pitches[i]
		var heel:=.1056*cos(angle)+maxf(.079*sin(angle),-.185*sin(angle))
		boot.y=levels[i]+(heel+lift*moving)/maxf(.75,normals[i].y)
		goals[i]=boot
	var slope:=smoothstep(.009,.073,maxf(absf(levels[0]),absf(levels[1])))
	influence=move_toward(influence,maxf(moving,slope),dt*9.)
	active=influence>0.

func _process_modification_with_delta(dt:float) -> void:
	var rig:=get_skeleton()
	var dip:=.0
	for i in 2:
		var diff:Vector3=rig.get_bone_global_pose(thighs[i]).origin-goals[i]
		dip=maxf(dip,diff.y-sqrt(maxf(.01,REACH*REACH-diff.x*diff.x-diff.z*diff.z)))
	settle=clampf(maxf(settle-.98*dt,dip),0.,.173)
	rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips)-Vector3.UP*settle)
	var pelvis:=rig.get_bone_global_pose(hips).basis.orthonormalized().get_rotation_quaternion()
	for i in 2:
		var hip:=rig.get_bone_global_pose(thighs[i]).origin
		var side:=2.*i-1.
		var dir:=hip.direction_to(goals[i])
		var depth:=clampf(hip.distance_to(goals[i]),.121,REACH)
		var pole:=Vector3(.13*side,0,-1).slide(dir).normalized()
		var along:=(.405556*.405556-.427778*.427778+depth*depth)/(2.*depth)
		var knee:=dir*along+pole*sqrt(maxf(.0,.405556*.405556-along*along))
		var thigh:=Quaternion(Vector3.DOWN,knee.normalized())
		var shin:=Quaternion(Vector3.DOWN,(dir*depth-knee).normalized())
		var shoe:=Quaternion(Vector3.UP,normals[i])*Quaternion.from_euler(Vector3(pitches[i],-.054*side,.0))
		rig.set_bone_pose_rotation(thighs[i],pelvis.inverse()*thigh)
		rig.set_bone_pose_rotation(shins[i],thigh.inverse()*shin)
		rig.set_bone_pose_rotation(boots[i],shin.inverse()*shoe)
