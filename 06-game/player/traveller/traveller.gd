extends Node3D
## Visual only. The controller supplies unscaled physical values and rotates this root.
const R = preload("res://player/traveller/rig.gd")
const Outfit = preload("res://player/traveller/outfit.gd")
const Footwork = preload("res://player/traveller/footwork.gd")
@export var conform_feet := true
@export var breeze := Vector3(1,0,-0.35)
var reach := preload("res://player/traveller/reach.gd").new()
var feet := [Footwork.new(-1), Footwork.new(1)]
var settling := 0.0
var rig: Skeleton3D
var textile: ShaderMaterial
var drag := -0.06
var drag_velocity := 0.0
var clock := 0.0
var air := 0.0
var bank := 0.0
var landing := 0.0
var airborne := false
var flight_time := 0.0
var air_side := -1
var gait := 0.0
var run := 0.0

func _ready() -> void:
	rig = R.make_skeleton()
	add_child(rig)
	var garment := MeshInstance3D.new()
	garment.name = "Threadwork"
	rig.add_child(garment)
	garment.mesh = Outfit.new().make()
	textile = garment.mesh.surface_get_material(0)
	garment.skeleton = NodePath("..")
	garment.skin = rig.create_skin_from_rest_transforms()
	garment.extra_cull_margin = 0.65
	pose(0.0,0.0,0.0,true,0.0,0.0)

## World-space contact point and held input strength. Release with zero.
func set_reach(target: Vector3, strength: float) -> void:
	reach.request(self,target,strength)

func _rotate(bone: int, euler: Vector3) -> void:
	rig.set_bone_pose_rotation(bone,Quaternion.from_euler(euler))

func pose(delta: float, speed: float, vertical: float, grounded: bool, phase: float, turn: float) -> void:
	if not rig:
		return
	clock += delta
	if not grounded:
		flight_time += delta
	if not grounded and not airborne:
		air_side = -1 if cos(phase) >= 0.0 else 1
	elif grounded and airborne:
		landing = smoothstep(0.08,0.25,flight_time)
		flight_time = 0.0
	airborne = not grounded
	landing = move_toward(landing,0,delta*4.2)
	var jumping := airborne and (vertical>0.0 or flight_time>0.08)
	air = move_toward(air,1.0 if jumping else 0.0,delta*9.0)
	bank = lerpf(bank,clampf(turn*0.052,-0.35,0.35),1.0-exp(-delta*9))
	gait = move_toward(gait,smoothstep(0.0,1.30,speed),delta*10.0)
	run = smoothstep(3.10,6.40,speed)
	var breathing := sin(clock*2.3)
	var stride := cos(phase)*gait*(1.0-air)
	var compression := sin(PI*landing)
	var y := lerpf(0.943,lerpf(0.902-0.025*cos(2*phase),0.886-0.040*sin(2*phase),run),gait)
	y += 0.0025*breathing-0.080*compression
	var origin := Vector3(-0.031*sin(phase)*gait+0.009*sin(clock*0.81)*(1-gait),y,0)
	var pelvis := Basis.from_euler(Vector3(0,-0.116*stride,0.026*sin(phase)*gait))
	var sample_floor := conform_feet and grounded and Engine.is_in_physics_frame() and get_parent() is CharacterBody3D
	var drop := 0.0
	for foot in feet:
		var offset: float = phase if foot.side < 0 else phase + PI
		foot.stride_cycle(fposmod(offset/TAU,1.0),run,gait,air,foot.side==air_side,vertical)
		foot.settle(self,sample_floor,delta)
		drop = maxf(drop,foot.dip(origin,pelvis))
		_arm(foot.side,offset)
	settling = maxf(drop,settling-delta*0.53)
	origin.y -= settling
	for foot in feet:
		foot.place(rig,origin,pelvis)
	rig.set_bone_pose_position(R.HIPS,origin)
	rig.set_bone_pose_rotation(R.HIPS,pelvis.get_rotation_quaternion())
	reach.update(self,delta,grounded,speed)
	var lean := -0.017-0.054*gait-0.225*run-0.103*compression-0.116*reach.weight+0.12*reach.pitch
	_rotate(R.SPINE,Vector3(lean*0.68,-0.03*bank+0.124*stride+0.15*reach.yaw,bank*0.55))
	_rotate(R.CHEST,Vector3(lean*0.32+0.009*breathing,0.126*stride+0.18*reach.yaw,bank*0.19-0.018*sin(phase)*gait))
	_rotate(R.HEAD,Vector3(-lean*0.72+0.010*sin(clock)+0.74*reach.pitch,-0.118*stride+bank*0.44+0.043*sin(clock*0.66)+0.61*reach.yaw,-bank*0.39))
	reach.apply(rig)
	_cloth(phase,delta)

func _cloth(phase: float, delta: float) -> void:
	var wind := global_basis.transposed()*breeze
	var sway := wind.x*(0.10+0.041*sin(clock*1.94))
	var flutter := sin(phase*2-0.6)*0.055*gait+sin(clock*2.3)*0.019
	# A critically damped hinge lets the fabric settle after a sudden stop.
	var load_angle := -0.06-0.153*gait-0.106*run-0.235*air-0.06*maxf(0.0,wind.z)
	var spring := 15.0
	var displacement := drag-load_angle
	var bend := drag_velocity+spring*displacement
	var decay := exp(-spring*delta)
	drag_velocity = (drag_velocity-spring*bend*delta)*decay
	drag = load_angle+(displacement+bend*delta)*decay
	textile.set_shader_parameter("motion",Vector4(clock,0.66*gait+0.34*run+0.24*air,bank,wind.x))
	_rotate(R.MANTLE,Vector3(drag+flutter,bank*-0.35,0.038*sin(phase)*gait-bank*0.15))
	_rotate(R.TAIL,Vector3(0.061*sin(clock*4.2)+flutter,0.09*sin(phase-1)*gait,0.073*sin(clock*1.53)+0.54*sway))
	_rotate(R.STREAMER,Vector3(drag-0.102+0.05*sin(clock*3.6),-0.13+bank,-0.09))
	_rotate(R.KNOT,Vector3(0.09*sin(clock*6)-0.032*run,0.12*sin(clock*2.4),-bank*0.4+0.12*cos(clock*2.2)+sway))
	_rotate(R.TIP,Vector3(0.24*sin(clock*6-1.0),-bank,0.28*cos(clock*3.0-0.5)+sway))

func _arm(side: int, phase: float) -> void:
	var arm := R.ARM_L if side<0 else R.ARM_R
	var swing := gait*cos(phase-0.22)
	var shoulder := -0.070-0.34*run-(0.39+0.26*run)*swing
	var elbow := 0.19+0.15*gait+0.77*run-(0.10+0.24*run)*swing
	var lift := 0.127+0.036*gait+0.015*sin(clock*1.7)+0.055*maxf(0.0,swing)
	shoulder = lerpf(shoulder,-1.17 if side==air_side else 0.50,air)
	elbow = lerpf(elbow,0.60 if side==air_side else 0.84,air)
	_rotate(arm,Vector3(shoulder,side*(0.035+run*0.11),side*(lift+0.54*air)))
	_rotate(arm+1,Vector3(elbow,0.0,-side*0.13))
	_rotate(arm+2,Vector3(0.078*swing,side*0.15,side*-0.077))
