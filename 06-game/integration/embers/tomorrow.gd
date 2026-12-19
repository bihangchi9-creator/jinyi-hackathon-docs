extends Node3D
## The field table, two separate records, free end of a visitor rope and
## the child live in the same coordinate system as the surviving plinth.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Record = preload("res://integration/embers/kesi/record.gd")
const Register = preload("res://integration/embers/remnants.gd")
const Wrist = preload("res://player/wrist.gd")
const Casting = preload("res://player/casting.gd")
const DESK := Vector3(-.13,.928,7.78)
const HOOK := Vector3(1.068,.855,8.55)
const GRIP := Vector3(.076,.0,.0)
const OTHER := Vector3(4.34,.855,8.55)
const METAL := Color("6c6250")
const BLUE := Color("193647")
const Visitor = preload("res://integration/embers/visitor.gd")
const ROPE := Color("923126")
const Step = preload("res://integration/embers/visitor_step.gd")
const EYE_LEVEL := Visitor.EYE
var visitor := Visitor.new()
var guest := preload("res://integration/embers/cast/ensemble.gd").new()
var props: StaticBody3D
var cord := []
var end: Node3D
var knot: Node3D
var shadow: Node3D
var brass := Casting.material()
var child: Node3D
var head: Node3D
var body: Node3D
var arms: Array[Node3D] = []
var elbows: Array[Node3D] = []
var legs: Array[Node3D] = []
var steps: Array[Step] = []
var pointer: Wrist
var paper: Node3D
var restored: MeshInstance3D
var touch := Vector3.ZERO
var child_time := .0
var living := .0
var date_slip: MeshInstance3D
var seal: Label3D
var host: Node3D
var rail: StaticBody3D
var glow: OmniLight3D

func build(m: Node3D) -> void:
	host = m
	props = StaticBody3D.new()
	add_child(props)
	props.name = "FieldEquipment"
	props.collision_mask = 0
	_station()
	_boundary()
	_visitor()
	glow = OmniLight3D.new()
	glow.position = DESK+Vector3(.48,1.46,1.)
	glow.light_color = Color("ffefcc")
	glow.omni_range = 3.66
	glow.light_energy = .44
	glow.light_specular = .25
	add_child(glow)

func _station() -> void:
	var metal := F.new(props)
	var d := DESK
	metal.box(F.HARDWOOD,d-Vector3.UP*.041,Vector3(1.59,.082,.93),Color("725544"))
	metal.box(F.BRASS,d-Vector3.UP*.063,Vector3(1.601,.039,.94),METAL)
	for side in [-1.,1.]:
		var x: float = d.x+side*.644
		for k in [-1.,1.]:
			var a := Vector3(x,0.,d.z+.401*k)
			var b := Vector3(x,d.y-.05,d.z-.295*k)
			metal.rod(F.BRASS,a,b,.023,.023,METAL,14)
			metal.rod(F.BRASS,a,a+Vector3.UP*.055,.038,.038,BLUE,14)
		metal.rod(F.BRASS,Vector3(x-.03,.491,d.z),Vector3(x+.03,.491,d.z),.039,.039,BLUE,12)
	metal.solid(d-Vector3.UP*d.y*.5,Vector3(1.61,d.y,.919))
	K.shadow(props,d-Vector3.UP*(d.y-.012),Vector2(2.36,1.42))
	paper = K.pivot(self,"Comparison",DESK)
	paper.rotation.x = .16
	paper.position.y += .109
	K.shadow(props,d+Vector3.UP*.001,Vector2(2.11,1.47))
	var k := K.new()
	k.box(Vector3(0,-.025,0),Vector3(1.44,.039,.82),BLUE)
	for side in [-1.,1.]:
		var x: float = .348*side
		k.box(Vector3(x,-.0007,0),Vector3(.66,.0106,.76),Color("b59e7e") if side<0 else Color("cfc3a1"))
		for i in 3:
			k.box(Vector3(x,.0008+i*.0015,.0006*sin(i)),Vector3(.6604,.001,.76+.0004*i),Color("e1d6b9"))
		_clip(k,x)
		# A folding stay at the high end of the sloped display.
		metal.rod(F.BRASS,d+Vector3(x,.012,-.221),d+Vector3(x,.119,-.316),.011,.011,METAL,12)
		metal.rod(F.BRASS,d+Vector3(x-.065,.012,-.221),d+Vector3(x+.065,.012,-.221),.011,.011,BLUE,12)
		Register.lettering(paper,Vector3(x,.009,.307),"甲　残样示意" if side<0 else "乙　创作复原",.031,BLUE)
	metal.flush()
	k.attach(paper,"Folder",K.finish(.094))
	restored = Record.build(paper)
	var ink := K.new()
	ink.box(Vector3(.608,.011,.188),Vector3(.073,.0019,.073),Color("ab3e20"))
	date_slip = ink.attach(paper,"ReconstructionStamp",K.finish(.21))
	seal = Register.lettering(paper,Vector3(.608,.014,.188),"复原",.032,Color("fff2d8"))

func _clip(k: K,x: float) -> void:
	# Keep the saddle and the spring separate from the mounted paper.
	k.box(Vector3(x,.01,-.364),Vector3(.144,.008,.053),METAL)
	k.box(Vector3(x,.018,-.364),Vector3(.114,.004,.036),Color("979583"))
	var lip := Color("746f61")
	for d in [-1.,1.]:
		var a := Vector3(x+.064*d,.012,-.364)
		k.rod(a,a+Vector3(0.,.016,.0),.0062,.0053,lip,9)
		k.rod(a+Vector3(0.,.016,.0),a+Vector3(0.,.0,.038),.003,.0027,lip,9)
		k.rod(a+Vector3(0.,.016,.0),a+Vector3(-.023*d,.032,-.031),.0024,.0024,lip,9)
	k.rod(Vector3(x-.044,.044,-.395),Vector3(x+.044,.044,-.395),.0027,.0027,lip,9)
	k.rod(Vector3(x-.068,.029,-.364),Vector3(x+.068,.029,-.364),.0067,.0067,lip,10)
	k.rod(Vector3(x-.069,.011,-.326),Vector3(x+.069,.011,-.326),.004,.004,BLUE,10)

func _boundary() -> void:
	var k := K.new()
	for p in [HOOK,OTHER]:
		var center: Vector3 = p+Vector3.FORWARD*.08
		k.loft([Vector3(.164,-.853,.164),Vector3(.164,-.832,.164),Vector3(.069,-.796,.069),
			Vector3(.041,-.718,.041),Vector3(.034,.034,.034),Vector3(.056,.044,.056),
			Vector3(.043,.058,.043),Vector3(.005,.066,.005)],center,METAL)
		for h in [-.751,-.13,.025]:
			k.rod(center+Vector3.UP*h,center+Vector3.UP*(h+.017),.044,.044,Color("aa955d"))
		k.cord([center-Vector3.UP*.035,p-Vector3.UP*.031,p+Vector3(.0,-.012,.022),p+Vector3(.0,.022,.02)],.009,Color("ad8956"))
		K.solid(props,center-Vector3.UP*.401,Vector3(.194,.91,.201))
	k.attach(self,"Stanchions",K.finish(.171,.75))
	rail = K.hitbox(self,"RopeSpan",(HOOK+OTHER)*.5-Vector3.UP*.406,Vector3(3.19,.85,.038))
	var line := K.new()
	line.rod(Vector3.ZERO,Vector3.UP,.016,.016,ROPE,12)
	for i in 6:
		var a := Vector3(0,i/6.,.016)
		line.rod(a,a+Vector3(.013,.08,-.007),.0016,.0016,Color("d0875b"),4)
	var part := line.attach(self,"HempenRope",K.finish(.2))
	cord.append(part)
	for i in 35:
		var next := part.duplicate() as MeshInstance3D
		add_child(next)
		cord.append(next)
	var hanging := K.new()
	var profile := []
	for j in 19:
		var a := float(j)*TAU/18.
		var r := .039+.0084*cos(a)
		profile.append(Vector3(r,.0083*sin(a),r))
	hanging.loft(profile,Vector3.ZERO,Casting.WARM,Basis(Vector3.RIGHT,PI*.5),0.,72)
	hanging.loft([Vector3(.013,.032,.013),Vector3(.018,.042,.018),Vector3(.021,.049,.021),
		Vector3(.021,.056,.021),Vector3(.02,.058,.020),Vector3(.021,.087,.021),
		Vector3(.022,.092,.022),Vector3(.02,.105,.02),Vector3(.016,.11,.016)],
		Vector3.ZERO,Casting.BRONZE,Basis(Vector3.BACK,-PI*.5),.0,32)
	end = hanging.attach(self,"Eyelet",brass)
	var tie := K.new()
	tie.ring(Vector3.ZERO,.044,.007,ROPE,Basis(Vector3.RIGHT,.24))
	tie.cord([Vector3(.012,-.032,0),Vector3(.033,-.071,.013),Vector3(.018,-.145,.03)],.006,ROPE)
	knot = tie.attach(self,"Holdfast",K.finish(.24))
	knot.position = HOOK
	shadow = K.shadow(self,Vector3.ZERO,Vector2(.29,.18))

func _visitor() -> void:
	child = K.pivot(self,"Visitor")
	# Keep the child's proportions, with a standing height of about 1.34 m.
	child.scale = Vector3.ONE*Step.HEIGHT
	body = K.pivot(child,"Jacket",Vector3.UP*.516)
	Visitor.jacket(body)
	head = K.pivot(body,"Head",Vector3(0,.374,.003))
	visitor.portrait(head)
	for side in [-1.,1.]:
		var limb := K.pivot(child,"Leg",Vector3(side*Step.WIDTH,Step.HIP,0))
		var step := Step.new()
		step.build(limb,side)
		steps.append(step)
		legs.append(limb)
		limb = K.pivot(body,"Shoulder",Vector3(.135*side,.264,.016))
		arms.append(limb)
		var bend := K.pivot(limb,"Elbow",Vector3.DOWN*.163)
		elbows.append(bend)
		var hand := Wrist.new()
		bend.add_child(hand)
		hand.position = Vector3.DOWN*.173
		hand.build(false,true)
		# Relax the palms inward. The mirrored hand keeps its handedness
		# even when its parent turns across the path of travel.
		hand.basis = Basis(Vector3.UP,-1.12*side)*Basis(Vector3.RIGHT,-PI*.5)*Basis.from_scale(Vector3(-side*.58,.58,.58))
		hand.pose(0.,.48,9.)
		visitor.join(limb,hand,side)
		if side<0:
			pointer = hand
	guest.dress(child,"Visitor",[pointer])

func _reach(held: float) -> void:
	var grab := smoothstep(.09,1.22,held)
	end.position = Vector3(1.322,.046,8.934).lerp(HOOK,grab)
	end.position += Vector3(.036,.24,.05)*sin(PI*grab)
	end.rotation = Vector3(-1.49,-.48,.07)*(1.-grab)
	shadow.position = Vector3(end.position.x,.013,end.position.z)
	shadow.visible = grab<.06
	brass.set_shader_parameter("glow",.061+.16*grab)
	var prev: Vector3 = end.position+end.basis.x*.074
	for i in cord.size():
		var t := float(i+1)/cord.size()
		var p := (end.position+end.basis.x*.074).lerp(OTHER,t)
		p.y = maxf(.023,p.y-(.46-.34*grab)*4.*t*(1.-t))
		p.z += (1.-grab)*.148*sin(TAU*t)
		K.stretch(cord[i],prev,p)
		prev = p

func lay_sample(wrist:Wrist,sleeve:MeshInstance3D,t:float) -> void:
	# First lower the corner, then slide the fingers free over the surface.
	var release:=smoothstep(2.16,2.62,t)
	var back:=smoothstep(2.55,3.32,t)
	var joint:=paper.global_basis*Basis(Vector3.UP,.578)*Basis(Vector3.RIGHT,-.38+.23*release)*Basis(Vector3.BACK,-.13)
	var lift:=Vector3(.039,.019,.012)*release+Vector3(.367,.144,.493)*back
	wrist.global_basis=joint
	wrist.global_position=touch+paper.global_basis*(lift+Vector3(.0,.014,.0))-joint*Wrist.GRIP
	wrist.pose(1.-back,lerpf(.423,.118,release),maxf(.0,t-.33))
	wrist.remember(0,false,0.)
	Wrist.Tailor.fasten(sleeve,Vector3(.443,-.349,-.149),wrist)

func apply(s: String, age: float,dt:float) -> void:
	visible = s in ["today","placing","protect","secure","tomorrow","end","after"]
	props.collision_layer = 4 if visible else 0
	rail.collision_layer = 0
	if not visible:
		return
	var tied := s in ["tomorrow","end","after"]
	restored.visible = s!="today" and (s!="placing" or age>.4)
	if restored.visible:
		touch=Record.lay(restored,age if s=="placing" else 4.)
	date_slip.visible = s!="today" and (s!="placing" or age>2.858)
	seal.visible = date_slip.visible
	knot.visible = tied
	rail.collision_layer = 4 if tied else 0
	_reach(2. if tied else (host.held if s=="secure" else 0.))
	child.visible = s!="today" and s!="placing"
	if not child.visible:
		child_time=0.
		living=0.
	else:
		var before:=child_time
		living+=dt
		if s in ["after","end"]: child_time=8.1+age
		else: child_time=minf(9.,child_time+dt) if tied else minf(Step.BEATS[2],child_time+dt*.84)
		var t:=child_time
		if s!="after":
			for i in range(1,Step.BEATS.size()):
				if before<Step.BEATS[i] and t>=Step.BEATS[i]:
					host.sound(&"step_stone_a" if i%2==0 else &"step_stone_b",to_global(Step.position_at(t)),.312)
		var pointing := smoothstep(1.93,3.19,t)
		var phase := Step.rhythm(t)
		var swing := cos(phase)*smoothstep(.09,.54,t)*(1.-smoothstep(1.68,2.6,t))
		child.position = Step.position_at(t)
		child.rotation.y = Step.bearing(t)
		var hip := Step.pelvis(t,phase)
		for step in steps:
			step.pose(t,child,hip)
		body.position = hip+Vector3.UP*(-.004+.0056*sin(living*3.))
		body.rotation.z = -.96*hip.x
		body.rotation.x = .031*pointing
		arms[1].rotation = Vector3(.323*swing+.056,0.,.11)
		elbows[1].rotation.x = -.205-.181*absf(swing)
		_show_record(pointing,swing,t)
		if not tied:
			head.rotation.y+=.35+.167*sin(living*1.3)
			head.rotation.x+=.132+.06*cos(living*1.9)
		if guest.rig: guest.visitor(self)
		else: visitor.pose(self,fmod(living,6.394))

func _show_record(u: float, swing: float, time: float) -> void:
	# The child follows the reconstructed fire on the right, with the
	# hem of the jacket behind the new rope. Reach with the elbow first.
	var aim := paper.to_global(Vector3(Record.CENTRE.x,Record.LEVEL,Record.CENTRE.y-.04*Record.SIZE.y))
	var goal := body.to_local(aim)
	# Eyes find the red ink before the index finger unfolds. Solve from
	# the midpoint of the eyes, not the origin at the base of the neck.
	var sight := goal-head.position
	var yaw := atan2(sight.x,sight.z)
	var pitch := asin(EYE_LEVEL/sight.length())-atan2(sight.y,Vector2(sight.x,sight.z).length())
	var gaze := Quaternion(Vector3.UP,yaw)*Quaternion(Vector3.RIGHT,pitch)
	var walk := Quaternion.from_euler(Vector3(.09+.054*sin(time*2.8),.12+.041*sin(time*2.),0.))
	head.quaternion = walk.slerp(gaze,smoothstep(1.37,2.41,time))
	var from_shoulder := arms[0].position.direction_to(goal)
	var lift := .846+.023*sin(time*3.1)+.118*sin(PI*u)
	var upper := (from_shoulder+Vector3(-.152,lift,.0)).normalized()
	# Plan at the elbow. The yellow cuff should indicate the same page as
	# the short last phalanx, even when the viewer cannot see the hand.
	var elbow := arms[0].position+upper*elbows[0].position.length()
	var fore := elbow.direction_to(goal)
	var resting := Quaternion.from_euler(Vector3(-.35*swing,0.,-.17))
	var raised := Quaternion(Vector3.DOWN,upper)
	var following := Quaternion(Vector3.DOWN,fore)
	arms[0].quaternion = resting.slerp(raised,u)
	elbows[0].quaternion = Quaternion(Vector3.RIGHT,-.15).slerp(raised.inverse()*following,smoothstep(.17,1.,u))

	var unfurl := smoothstep(.25,.976,u)
	pointer.pose(u,lerpf(.48,.68,u),3.)
	# Hand.rotate updates the skin and the synchronous grip anchors.
	for i in range(1,4):
		var bone_rest := pointer.form.bones[i].quaternion
		var reach := Quaternion.from_euler(Vector3(-.031 if i==1 else -.011,-.067 if i==1 else .0,.0))
		pointer.form.rotate(i,bone_rest.slerp(reach,unfurl))
	var frame := elbows[0]
	var to_target := frame.to_local(aim)-pointer.position
	var up := frame.global_basis.inverse()*Vector3.UP
	var wrist := Basis.looking_at(to_target,up)
	# Compose the short links in hand space. Subtracting two world positions
	# far from the origin would amplify rounding along the sloping page.
	var distal := Transform3D.IDENTITY
	for i in range(1,4):
		distal = distal*pointer.form.bones[i].transform
	var tip := distal*pointer.form.ends[0].position
	var finger := distal.basis*pointer.form.ends[0].position.normalized()
	# Solve from the bent fingertip, including the scaled knuckle offset.
	# Projecting from the wrist instead can miss a sloping sheet by a page.
	var origin := tip*.58
	var depth := sqrt(maxf(.0,to_target.length_squared()-origin.slide(finger).length_squared()))
	var local_ray := origin.slide(finger)+finger*depth
	var straight := Quaternion(wrist*local_ray.normalized(),to_target.normalized())
	var through := (straight*wrist.get_rotation_quaternion()).normalized()
	var neutral := Quaternion(Vector3.UP,1.12)*Quaternion(Vector3.RIGHT,-PI*.5)
	pointer.basis = Basis(neutral.slerp(through,smoothstep(.09,.993,u))).scaled(Vector3.ONE*.58)
