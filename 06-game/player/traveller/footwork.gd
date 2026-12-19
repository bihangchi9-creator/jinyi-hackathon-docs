extends RefCounted
## Footprint sampler for the visual skeleton. Reads the world and individual stair treads.
## Probes are short to avoid grabbing a distant surface behind an edge.
const R = preload("res://player/traveller/rig.gd")
const REACH := R.UPPER + R.LOWER - 0.0001
var query := PhysicsRayQueryParameters3D.new()
var normal := Vector3.UP
var level := 0.0
var pitch := 0.0
var ankle := Vector3.ZERO
var side: int
var thigh: int

func _init(sign_x: int) -> void:
	side = sign_x
	thigh = R.THIGH_L if side<0 else R.THIGH_R
	query.collision_mask = 1 | 16

func stride_cycle(t: float, run: float, gait: float, air: float, leading: bool, vertical: float) -> void:
	var lead := lerpf(0.344,0.260,run)
	var stride := lerpf(1.75,3.30,run)
	# Advance at the controller's speed during support. Recover in one arc.
	var contact := lerpf(0.7875,0.7425,run)/stride
	var rear := stride*contact-lead
	var z := -lead + t*stride
	var lift := 0.0
	if t < contact:
		var stance := t/contact
		pitch = 0.25*(1.0-smoothstep(0.0,0.20,stance))-(0.66+0.19*run)*smoothstep(0.63,1.0,stance)
	else:
		var u := (t-contact)/(1.0-contact)
		var carry := lerpf(0.11,0.23,run)
		z = cubic_interpolate(rear,-lead,rear-(lead+rear)-carry,-lead+(lead+rear)+carry,u)
		z += (0.069+0.09*run)*sin(u*TAU)
		lift = sin(PI*u)*(0.058+run*(0.208+0.144*cos(PI*u)))
		pitch = -(0.66+0.19*run)*(1.0-smoothstep(0.28,0.90,u))+0.25*smoothstep(0.77,1.0,u)
	ankle = Vector3(side*0.110,0.08,lerpf(0.037*side,z,gait))
	pitch *= gait
	ankle.y = 0.080*cos(pitch)+maxf(0.077*sin(pitch),-0.182*sin(pitch))+lift*gait
	if air > 0.0:
		var tuck := smoothstep(-4.0,2.0,vertical)
		var target := Vector3(0.15*side,0.16+0.20*tuck,-0.34 if leading else 0.40)
		ankle = ankle.lerp(target,air)
		pitch = lerpf(pitch,-0.16 if leading else -0.84,air)

func settle(node: Node3D, enabled: bool, dt: float) -> void:
	var target_normal := Vector3.UP
	var height := 0.0
	if enabled:
		ankle.z *= sqrt(maxf(0.5,1.0-normal.z*normal.z))
		var sample := node.to_global(Vector3(ankle.x,0.0,ankle.z))
		query.from = sample + Vector3.UP*0.45
		query.to = sample - Vector3.UP*0.38
		var hit := node.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty() and hit.normal.y >= 0.65:
			height = clampf(hit.position.y-sample.y,-0.32,0.39)
			target_normal = node.global_basis.transposed()*hit.normal
	var adjust := 1.0-exp(-dt*40)
	normal = normal.lerp(target_normal,adjust).normalized()
	level = move_toward(level,height,dt*7.5)
	ankle.y = ankle.y/normal.y+level

func dip(origin: Vector3, pelvis: Basis) -> float:
	var offset: Vector3 = origin + pelvis*(R.REST[thigh]-R.REST[R.HIPS])-ankle
	var reach := sqrt(maxf(0.01,REACH*REACH-offset.x*offset.x-offset.z*offset.z))
	return clampf(offset.y-reach,0.0,0.17)

func place(rig: Skeleton3D, origin: Vector3, pelvis: Basis) -> void:
	var hip: Vector3 = origin + pelvis*(R.REST[thigh]-R.REST[R.HIPS])
	var direct := (ankle-hip).normalized()
	var length := clampf(hip.distance_to(ankle),0.06,REACH)
	var along := (R.UPPER*R.UPPER-R.LOWER*R.LOWER+length*length)/(2*length)
	var pole := Vector3(side*0.14,0,-1).slide(direct).normalized()
	var knee := hip+direct*along+pole*sqrt(maxf(0.0,R.UPPER*R.UPPER-along*along))
	var first := Basis(Quaternion(Vector3.DOWN,(knee-hip).normalized()))
	var second := Basis(Quaternion(Vector3.DOWN,(hip+direct*length-knee).normalized()))
	var shoe := Basis(Quaternion(Vector3.UP,normal))*Basis.from_euler(Vector3(pitch,-0.10*side,0.0))
	rig.set_bone_pose_rotation(thigh,(pelvis.transposed()*first).get_rotation_quaternion())
	rig.set_bone_pose_rotation(thigh+1,(first.transposed()*second).get_rotation_quaternion())
	rig.set_bone_pose_rotation(thigh+2,(second.transposed()*shoe).get_rotation_quaternion())
