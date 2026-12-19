extends Node3D
## One final local return, driven solely by Inquiry's shuttle coordinate.
## Geometry is in metres. The shuttle tip is the origin of the moving part.
const K = preload("res://world/architecture/study.gd")
const Frame = preload("res://integration/embers/kesi/frame.gd")
const Tools = preload("res://integration/embers/kesi/tools.gd")
const Cloth = preload("res://integration/embers/kesi/cloth.gd")
const Sett = preload("res://integration/embers/kesi/sett.gd")
const Wrist = preload("res://player/wrist.gd")
const EDGE := .60
const LIMIT := .050001
const CENTRE := Vector3(.048,Frame.BED+.002,.054)
const PIN := Vector3(-.083,Frame.BED+.003,.155)
var frame := Frame.new()
var kit := Tools.new()
var fabric := Cloth.new()
var distant := Sett.new()
var left := Wrist.new()
var forearm: MeshInstance3D
var body: StaticBody3D
var shuttle: Node3D
var marker: Node3D
var pulse := K.finish(.12,.5)
var arcs: Array[MeshInstance3D] = []
var key := SpotLight3D.new()
var row := 1
var finishing := -1.
var edge_x := EDGE
var return_age := -1.
var occupied_hands := false
var x := 1.
var moving := false
var pin := PIN
var strain := 0.
var sway := 0.
var slack_time := -1.
var slack_start := 1.
var last_pull := 1.
var drift := .0
var speed := .0

func build() -> void:
	body = K.hitbox(self,"Timber",Vector3(0,.47,-.01),Vector3(1.236,.94,1.415))
	body.set_meta("witness","loom")
	frame.build(self)
	kit.kit(self)
	fabric.build(self)
	add_child(distant)
	distant.build()
	shuttle = kit.main
	fabric.rest(kit)
	marker = K.pivot(self,"ColourBoundary",CENTRE+Vector3(-.0036,.021,.018))
	for i in 2:
		var g := K.new()
		var turn := Basis(Vector3.RIGHT,-PI*.5)
		g.ring(Vector3.ZERO,.022,.00164,Color("ffc55e"),turn,35,i*PI+.032,PI-.064)
		arcs.append(g.attach(marker,"Half",pulse))
		arcs[i].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	left.name = "Tension"
	add_child(left)
	left.build(false,true)
	forearm = Wrist.sleeve(self,Wrist.CLOTH)
	add_child(key)
	key.name = "Window"
	key.position = Vector3(-.68,2.038,-.31)
	key.look_at(to_global(Vector3(.02,.87,.191)))
	key.light_color = Color("fff2d8")
	key.light_energy = 1.12
	key.light_specular = .53
	key.light_volumetric_fog_energy = 0.
	key.spot_range = 2.27
	key.spot_angle = 37.
	key.spot_angle_attenuation = .7
	key.shadow_enabled = true
	key.shadow_bias = .024
	key.shadow_normal_bias = .46
	key.shadow_blur = 1.7
	update_model()

func activate(on: bool) -> void:
	visible = on
	body.collision_layer = 4 if on else 0

func fold(clock: float) -> void:
	# Turn the very same bobbin back through the shed when the hand opens.
	# Progress is already saved. Leaving the seat never costs the stitch.
	finishing=clock
	edge_x=x
	moving=false
	slack_time=-1.

func cancel() -> void:
	finishing = -1.
	return_age = -1.
	moving = false
	slack_time = -1.
	x = 1.
	last_pull = x
	drift = .0
	speed = .0
	update_model()

func recoil(clock: float) -> void:
	slack_start = x
	slack_time = clock
	moving = false
	x = 1.

func fits() -> bool:
	return absf(x-EDGE)<=LIMIT

func update_model() -> void:
	_place(x)

func _place(at: float) -> void:
	# Keep the event window strictly linear. Beyond the missed edge the
	# reed takes up slack and the wrist can no longer cross the other hand.
	var over := maxf(0.,.49-at)
	var travel := maxf(.49,at)-over/(1.+2.45*over)
	shuttle.position = CENTRE+Vector3.RIGHT*((travel-EDGE)*.399)
	shuttle.rotation = Tools.TILT
	kit.spindle.rotation.x = (1.-at)*48.
	var gap := smoothstep(.05,.161,absf(at-EDGE))*.0126
	arcs[0].position.z = -gap
	arcs[1].position.z = gap

func present(s: String,t: float,clock: float,occupied: bool) -> void:
	frame.spindle.rotation.x=.0
	return_age=clock-finishing if finishing>=.0 and s=="thread" else -1.
	var turning:=return_age>=.0 and return_age<1.18
	var working := s=="thread" and (row<2 or turning)
	occupied_hands=working
	left.visible = working
	forearm.visible = working
	shuttle.visible = working or return_age>=1.18
	marker.visible = working and not turning
	key.visible = s in ["cloth","motif","thread"]
	distant.visible = not key.visible
	frame.far_lintels.visible = key.visible
	fabric.threads.visible = key.visible
	var burn := Cloth.Sample.SCAR*t if s=="cloth" else 0.
	var at := x
	var release := .0
	if return_age>=.0:
		var back:=smoothstep(.049,.597,return_age)
		var rest:=smoothstep(.575,.963,return_age)
		at=lerpf(edge_x,1.,back)
		_place(at)
		shuttle.position+=Vector3(.0,.007,.013)*sin(PI*back)
		shuttle.position=shuttle.position.lerp(Vector3(.288,Frame.BED+.023,.177),rest)
		shuttle.rotation.y+=.316*rest
	elif working and slack_time<.0:
		_place(at)
	if working and slack_time>=0. and not occupied:
		var age := clock-slack_time
		release = 1.-smoothstep(.0,.51,age)
		var amount := smoothstep(.033,.294,age)+.019*sin(33.*(age-.11))*smoothstep(.135,.298,age)*release
		at = lerpf(slack_start,1.,amount)
		_place(at)
		if release<=0.:
			slack_time = -1.
	var draw := clampf((1.-at)/.4,.0,1.)
	strain = .29+.526*draw+(.18 if occupied else .0)
	if turning:
		draw=1.
		strain*=1.-smoothstep(.41,.85,return_age)
		frame.spindle.rotation.x=-.174*smoothstep(.519,.884,return_age)
	# Stop oscillating when the player rests in the assisted catch.
	var change := absf(last_pull-at)
	speed = move_toward(speed,clampf(change*190.,0.,1.),.124)
	sway = minf(1.,release+.17*speed+drift)*(.72+.28*sin(clock*18.))
	drift *= .869
	if change>0. and fits() and absf(last_pull-EDGE)>LIMIT:
		drift = 1.
	last_pull = at
	pin = PIN+Vector3(.013*draw,-.0016*draw,.006*(1.-draw))
	pin += Vector3(-.043,.0,.046)*(1.-smoothstep(.128,.492,at))
	if working:
		pulse.set_shader_parameter("glow",2.26+.65*drift if occupied and fits() else .51+.19*sin(clock*7.))
		marker.scale = Vector3.ONE*(1.+.139*drift-.19*release)
		_hold_warp()
	fabric.present(burn if row<2 else 0.,row>=2,working,clock,shuttle.position,pin,draw,strain,sway)
	if turning:
		fabric.silk.set_shader_parameter("done",smoothstep(.061,.834,return_age))
		fabric.strand.visible=return_age<.684

func _hold_warp() -> void:
	left.pose(1.,.27+.05*strain,5.)
	left.form.bend(0,.14+.09*strain,.03,.8,.85,.56)
	left.basis = Basis.from_euler(Vector3(-.253,-.51,.241))*Basis.from_scale(Vector3(-1,1,1))
	left.position = pin-left.basis*left.form.contact(0)

func grip(right: Wrist,sleeve: MeshInstance3D,age: float) -> void:
	# Ease in from the eye, even when sitting down from the side. The left
	# wrist lives on the loom but both sleeves start behind the picture.
	var eye:Node3D=right.get_parent()
	var eye_to_loom:=global_transform.affine_inverse()*eye.global_transform
	var meet:=smoothstep(.113,.45,age)
	var away:=smoothstep(.81,1.18,return_age)
	var offer:=smoothstep(.12,.51,age)*(1.-smoothstep(.6,1.12,return_age))
	left.position=(eye_to_loom*Vector3(-.216,-.376,-.285)).lerp(left.position,offer)
	var bow:=.071*sin(PI*offer)
	left.position+=Vector3(-bow,bow*.96,.0)
	Wrist.Tailor.fasten(forearm,eye_to_loom*Vector3(-.352,-.34,-.083),left,true)
	right.global_basis = global_basis*Basis.from_euler(Vector3(-.272-.031*sway,.461+.12*(strain-.79),.646-.041*speed))
	right.pose(1.,.351+.035*strain,5.)
	right.form.bend(1,.265+.051*strain,-.023,.995,1.22,.728)
	right.form.bend(2,.317+.047*strain,.021,1.074,1.275,.818)
	right.form.bend(3,.394+.084*strain,.072,1.127,1.292,.873)
	var centre := right.form.contact(0).lerp(right.form.contact(4),.5)
	right.global_position = shuttle.to_global(Tools.PINCH)-right.global_basis*centre
	fabric.silk.set_shader_parameter("bronze",to_local(right.bell.to_global(Vector3.DOWN*.06)))
	right.position=Vector3(.22,-.281-.17*away,-.348).lerp(right.position,meet*(1.-away))
	right.position.y+=.061*sin(PI*meet)+.026*sin(PI*away)
	right.remember(1,false,.0)
	Wrist.Tailor.fasten(sleeve,Vector3(.355,-.288,-.163),right)
