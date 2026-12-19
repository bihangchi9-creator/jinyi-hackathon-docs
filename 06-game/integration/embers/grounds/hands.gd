extends RefCounted
## The action camera and both sleeves use the same two bars on the wood.
## The second rig lives under a local mirror, leaving the bell on the right.
const K=preload("res://world/architecture/study.gd")
const Wrist=preload("res://player/wrist.gd")
var mirror:Node3D
var left:Wrist
var sleeve:MeshInstance3D
var s:Node3D
var m:Node3D

func setup(stage:Node3D) -> void:
	s=stage
	m=s.m
	mirror=K.pivot(s.camera,"OtherArm")
	mirror.scale.x=-1.
	left=Wrist.new()
	mirror.add_child(left)
	left.build(false,true)
	Wrist.Tailor.band(left,Wrist.CLOTH,false)
	sleeve=Wrist.sleeve(mirror,Wrist.CLOTH)
	for mesh in mirror.find_children("*","MeshInstance3D",true,false):
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mirror.hide()

func lift_lens() -> void:
	var elapsed:float=s.west.pin_time
	var rise:float=smoothstep(.0,1.,m.lift)
	var pin:=1.-smoothstep(.58,1.11,elapsed)
	var x:float=clampf(m.start_position.x-s.GATE.x,-.168,.168)
	var target:Vector3=s.west.beam.position+Vector3(x,-.064,.186)
	var pos:Vector3=s.GATE+Vector3(x,.789+.89*rise,1.289+.06*rise)
	var head:Vector3=s.west.SOCKET+Vector3(-.405,.183,.997)
	var eye:=pos.lerp(head,pin)
	var mark:=target.lerp(s.west.SOCKET,pin)
	s.aim(eye,mark,66.-5.*pin,m.jolt*.047)

func bars() -> void:
	var elapsed:float=s.west.pin_time
	var screen:Camera3D=s.camera
	var pin:=1.-smoothstep(.605,1.07,elapsed)
	var grip:=smoothstep(.72,1.14,elapsed)
	var reach:=smoothstep(.19,.521,m.age)
	var x:float=clampf(m.start_position.x-s.GATE.x,-.168,.168)
	mirror.visible=grip>.03
	s.hand.show()
	s.sleeve.show()
	for i in 2:
		var side:=1.-2.*i
		var hand:Wrist=s.hand if i==0 else left
		var arm:MeshInstance3D=s.sleeve if i==0 else sleeve
		var handle:Vector3=s.west.beam.to_global(Vector3(side*.263,-.156,.263))
		var palm:=screen.to_local(handle)*Vector3(side,1.,1.)
		var angle:=Vector3(.21+.143*m.lift,.13+.2*x*side,-.085)
		if i==0:
			var latch:Vector3=s.west.needle.to_global(Vector3(-.15,.091,.053))
			palm=palm.lerp(screen.to_local(latch),pin)
			angle=angle.lerp(Vector3(.62,-.336,-.61),pin)
		hand.rotation=angle
		var dock:=palm-hand.basis*Wrist.GRIP
		var touching:=reach*maxf(pin,grip) if i==0 else minf(reach,grip)
		hand.position=Vector3(.264,-.436,-.316).lerp(dock,touching)
		hand.pose(touching,.15+touching*(.45-.093*pin),5.)
		hand.remember(0,false,.0)
		Wrist.Tailor.fasten(arm,Vector3(.394,-.305,-.094),hand)

func respond(state:String) -> void:
	mirror.hide()
	if state=="beam":
		bars()
		return
	# Flinch when the first bowl hits the floor. The left wrist has no bell.
	var u:=0.
	if state=="opening": u=smoothstep(7.87,9.22,m.age)
	if state=="collapse" and m.coming==1: u=1.-smoothstep(.0,1.24,m.age)
	if state=="rewind": u=.92*smoothstep(7.74,9.14,s.spool.time-s.Incident.OPEN_AT)*(1.-smoothstep(.0,.89,s.spool.fall_time))
	if state=="day" and m.day.pat>.0: u=sin(PI*clampf((1.-m.day.pat)*5.06,.0,1.))
	if u>.015:
		mirror.show()
		left.position=Vector3(.255,-.454,-.255).lerp(Vector3(.183,-.128,-.453),u)
		left.rotation=Vector3(.51*u,.165+.113*u,.108)
		left.pose(u,.27-.194*u,6.)
		Wrist.Tailor.fasten(sleeve,Vector3(.364,-.413,-.11),left)


# The right hand wraps the narrow waist of the celadon lamp. Only after
# it has cleared the table can the left hand turn upwards under its foot.
func vessel(carry:float,setting:bool) -> void:
	var body:Node3D=s.offering.lamp
	var touch:=smoothstep(.01,.31,carry)
	var grasp:=smoothstep(.146,.314,carry)
	var under:=smoothstep(.297,.87,carry)
	if setting:
		under*=1.-smoothstep(.16,.727,m.age)
		var away:=smoothstep(.869,1.035,m.age)
		touch*=1.-away
		grasp*=1.-smoothstep(.72,.855,m.age)
	s.hand.show()
	s.sleeve.show()
	var angle:float=m.orbit.yaw
	var direction:=Basis(Vector3.UP,angle)
	var socket:=body.to_global(Vector3(.0,.137,.0))
	var screen:Camera3D=s.camera
	var hand:Wrist=s.hand
	var local:Basis=screen.global_basis.inverse()*direction
	hand.basis=local*Basis(Vector3.UP,.512)*Basis(Vector3.BACK,-1.553)
	var nest:=screen.to_local(socket)-hand.basis*Vector3(.012,-.0707,-.13)
	# When within reach the stem is registered to the fingers. With a
	# distant reach the same gold thread that raised the bowl reels it in.
	var extended:=maxf(.0,nest.length()-.745) if m.state=="lifting" else .0
	var tug:=smoothstep(.0,.39,extended)
	hand.position=Vector3(.293,-.47,-.274).lerp(nest.lerp(nest.limit_length(.698),tug),touch)
	# Reach around the flared rim. Keep the fingers at the neck as
	# the body bends down, then let the hand slide sideways before
	# withdrawing towards the viewer. Camera-up would cross the oil.
	var clear_lip:=smoothstep(.751,.883,m.age) if setting else smoothstep(.014,.107,extended)
	hand.position+=local*Vector3(.143,.0,.041)*touch*clear_lip
	if tug>.0: under*=1.-tug
	# The flaring shoulder is wider than the foot of the neck. Seat
	# the long fingers opposite the thumb, with the index at the flare.
	var hold:=grasp*(1.-tug)
	hand.pose(touch,.16+.118*hold,5.)
	if not setting and tug>.01:
		s.line.wind(hand.joints[1].global_position,socket,carry*8.,touch,.71*tug)
	hand.form.bend(0,.158-.087*hold,-.004,.911,1.163,.661)
	hand.form.bend(2,.16+.023*hold,.006,1.074,1.275,.818)
	hand.form.bend(3,.159-.089*hold,.007,1.127,1.292,.873)
	hand.form.oppose(.11+.89*hold)
	hand.remember(0,false,0.)
	var elbow:=hand.position+hand.basis.z*.342+Vector3(.046,-.091,.021)
	Wrist.Tailor.fasten(s.sleeve,elbow.lerp(Vector3(.402,-.397,-.084),smoothstep(.38,.93,carry)),hand)
	mirror.visible=under>.005
	if not mirror.visible: return
	var invert:=Basis.FLIP_X
	left.basis=invert*local*invert*Basis(Vector3.UP,1.078)*Basis(Vector3.BACK,-2.962)
	var foot:Vector3=invert*screen.to_local(body.global_position)
	var palm:=foot-left.basis*Vector3(.003,-.04,-.105)
	left.position=palm.lerp(palm.limit_length(.688),1.-under)+Vector3(.281,-.184,.068)*(1.-under)
	left.pose(under,.18-.085*under,5.)
	left.form.oppose(.119)
	Wrist.Tailor.fasten(sleeve,Vector3(.362,-.426,-.043),left)

func cling() -> void:
	var seen:bool=(m.orbit.story or m.orbit.arm<.72) and absf(angle_difference(m.orbit.yaw,m.grove.angle))<.8 and absf(m.orbit.pitch)<.85
	s.hand.visible=seen
	s.sleeve.visible=seen
	mirror.visible=seen
	if not seen: return
	var reach:=smoothstep(.04,.4,m.grove.age)
	if m.grove.direction<0: reach*=smoothstep(.0,.407,m.player.global_position.y-m.grove.base.y)
	for i in 2:
		var hand:Node3D=left if i==0 else s.hand
		var arm:MeshInstance3D=sleeve if i==0 else s.sleeve
		var phase:float=m.grove.phase+i*PI
		var step:=sin(phase)
		var swing:=maxf(.0,cos(phase))
		hand.position=Vector3(.238,-.465,-.29).lerp(Vector3(.144+.028*swing,-.13+.124*step,-.361+.075*swing),reach)
		hand.rotation=Vector3(.876+.215*step,.24+.128*swing,.147)
		hand.pose(reach,.42-.228*swing,6.)
		hand.remember(0,false,.0)
		Wrist.Tailor.fasten(arm,Vector3(.328,-.425,-.099),hand)


func outdoor() -> void:
	var swim:bool=m.player.swimming
	var seen:bool=m.orbit.first_person and m.orbit.arm<.78
	s.hand.visible=seen
	s.sleeve.visible=seen
	mirror.visible=seen and swim
	if not seen: return
	if not swim:
		var t:float=m.player.swing
		var up:=smoothstep(.0,.15,t)*(1.-smoothstep(.382,.64,t))
		var jab:=smoothstep(.145,.237,t)*(1.-smoothstep(.26,.465,t))
		s.hand.position=Vector3(.256,-.414,-.26).lerp(Vector3(.201,-.107,-.298),up).lerp(Vector3(.062,-.069,-.554),jab)
		s.hand.rotation=Vector3(.287*up-.14*jab,.237-.167*jab,-.881*up+.741*jab)
		s.hand.pose(up,.27+.73*up,5.)
		s.hand.remember(0,false,.0)
		Wrist.Tailor.fasten(s.sleeve,Vector3(.356,-.374,-.087),s.hand)
		return
	var t:float=m.player.stroke/2.1
	var apart:=smoothstep(.06,.45,t)*(1.-smoothstep(.52,.78,t))
	var push:=smoothstep(.26,.61,t)*(1.-smoothstep(.68,.94,t))
	for i in 2:
		var hand:Wrist=left if i==0 else s.hand
		var arm:MeshInstance3D=sleeve if i==0 else s.sleeve
		var at:=Vector3(.093+.355*apart,-.244-.192*push,-.623+.293*push)
		hand.position=Basis(Vector3.RIGHT,-clampf(m.orbit.pitch,-.74,.58))*at
		hand.rotation=Vector3(.075-.46*push-clampf(m.orbit.pitch,-.74,.58),.154-.653*apart,.076-.36*apart)
		hand.pose(1.,.074+.11*push,5.)
		hand.remember(0,false,.0)
		Wrist.Tailor.fasten(arm,Vector3(.345,-.361,-.101),hand)
