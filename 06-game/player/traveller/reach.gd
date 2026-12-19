extends RefCounted
## Cosmetic arm pose only. The caller owns focus, visibility, reach checks
## and object state. An out-of-reach point results in a gesture towards it.
const R = preload("res://player/traveller/rig.gd")
const UPPER := 0.301
const LOWER := 0.249 + 0.077 # Include wrist to palm.
var point := Vector3.ZERO
var strength := 0.0
var weight := 0.0
var side := 1
var timer := 0.0
var aim := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0

func request(visual: Node3D, target: Vector3, amount: float) -> void:
	if amount > 0.0:
		if strength <= 0.0:
			side = -1 if visual.to_local(target).x < -0.035 else 1
			timer = 0.0
		point = target
	strength = clampf(amount,0.0,1.0)

func update(visual: Node3D, dt: float, grounded: bool, speed: float) -> void:
	if weight <= 0.0 and strength <= 0.0:
		return
	timer += dt
	var goal := visual.to_local(point)
	var amount := strength*(1.0-smoothstep(0.4,2.6,speed)) if grounded and goal.z<0 else 0.0
	var before := weight
	weight = move_toward(weight,amount,dt*5.8)
	aim = aim.lerp(goal,1.0-exp(-dt*20.0)) if before>0.0 else goal
	var d := maxf(0.1,Vector2(aim.x,aim.z).length())
	yaw = weight*clampf(atan2(-aim.x,-aim.z),-1.03,1.03)
	pitch = weight*clampf(atan2(aim.y-1.58,d),-0.58,0.43)

func apply(rig: Skeleton3D) -> void:
	if weight <= 0.0:
		return
	var arm := R.ARM_L if side<0 else R.ARM_R
	var chest := rig.get_bone_global_pose(R.CHEST)
	var start: Vector3 = chest*(R.REST[arm]-R.REST[R.CHEST])
	var direction := (aim-start).normalized()
	if direction.length_squared()<0.5:
		return
	var reach := clampf(start.distance_to(aim),0.22,UPPER+LOWER-0.012)
	var along := (UPPER*UPPER-LOWER*LOWER+reach*reach)/(2.0*reach)
	var bend := Vector3(side*0.74,-1.0,0.30).slide(direction).normalized()
	var elbow := start+direction*along+bend*sqrt(maxf(0.0,UPPER*UPPER-along*along))
	var upper := Basis(Quaternion(Vector3.DOWN,(elbow-start).normalized()))
	var lower := Basis(Quaternion(Vector3.DOWN,(start+direction*reach-elbow).normalized()))
	var wrist := Basis.from_euler(Vector3(0.055,side*(0.08+0.28*sin(timer*3.1)),0.0))
	_blend(rig,arm,chest.basis.transposed()*upper)
	_blend(rig,arm+1,upper.transposed()*lower)
	_blend(rig,arm+2,wrist)

func _blend(rig: Skeleton3D, index: int, target: Basis) -> void:
	var base := rig.get_bone_pose_rotation(index)
	var rotation := target.orthonormalized().get_rotation_quaternion()
	rig.set_bone_pose_rotation(index,base.slerp(rotation,smoothstep(0.0,1.0,weight)))
