extends RefCounted
## The loom stays in one place and keeps one shuttle. She checks the tension
## at the right selvedge and yields the red weft as the keeper leans in.
const Kit=preload("res://integration/embers/kesi/tools.gd")
# Origin of the carved handle, relative to the rotating Takeup hub.
const TURN := Vector3(-.009,.168,-.174)

func _touch(s:Node3D,index:int,place:Vector3,direction:Basis,weight:float,slot:Vector3) -> void:
	var w:Node3D=s.sleeves.wrists[index]
	var side:=index*2.-1.
	var flip:=Basis.from_scale(Vector3(-side,1.,1.))
	var local:Transform3D=s.woman.global_transform.affine_inverse()*s.shop.loom.global_transform
	var aim:=local.basis.orthonormalized()*direction
	var grip:=local*place-aim*flip*slot
	w.basis=(w.basis*flip).slerp(aim,weight)*flip
	w.position=w.position.lerp(grip,weight)
	var elbow:Vector3=s.woman.body.transform*Vector3(.226*side,.257,.12)
	s.sleeves.elbows[index]=s.sleeves.elbows[index].lerp(elbow,weight)

func tend(s:Node3D,t:float,seated:float) -> void:
	var m:Node3D=s.m
	var loom:Node3D=s.shop.loom
	var driven:bool=m.state=="thread"
	var handoff:=smoothstep(.0,.47,m.age) if driven else .0
	var u:=fposmod(t*3.04,TAU)
	var easing:=sin(u+.37)*.5+.5
	var wheel:Node3D=loom.frame.spindle
	# A short ratchet stroke, not a whole revolution of the cloth beam.
	wheel.rotation.x=-seated*(.56-.267*cos(u))*(1.-handoff)
	var crank:Vector3=loom.to_local(wheel.to_global(TURN))
	var left:Node3D=s.panel.hand
	left.pose(.0,lerpf(.25,.921,seated),7.)
	_touch(s,1,crank,Basis.looking_at(Vector3(-.801,-.563,.048),Vector3.UP),seated,Vector3(.0,-.029,-.087))

	var tip:Vector3=Vector3(.311+.075*easing,.899+.016*easing,.085+.026*cos(u))
	var grasp:=tip+Basis.from_euler(Kit.TILT)*Kit.PINCH
	var right:Node3D=s.woman.right
	var pinch:=.421-.166*handoff
	right.pose(.0,pinch,7.)
	right.form.bend(0,.294,-.028,.96,1.09,.813)
	right.form.oppose(.46)
	var slot:Vector3=right.form.contact(0).lerp(right.form.contact(4),.5)
	if not driven:
		loom.shuttle.visible=true
		loom.shuttle.position=tip
		loom.shuttle.rotation=Kit.TILT
		loom.kit.spindle.rotation.x=easing*3.
		loom.fabric.present(.0,loom.row==2,true,t,tip,crank,.0,.4+.29*easing,.19*absf(cos(u)))
	else:
		if m.age<.37 and loom.row<2:
			loom.shuttle.position=tip.lerp(loom.shuttle.position,smoothstep(.0,.364,m.age))
			grasp=loom.shuttle.transform*Kit.PINCH
		grasp=grasp.lerp(Vector3(.591,1.119,.15),handoff)
	_touch(s,0,grasp,Basis.looking_at(Vector3(-.968,-.26,-.059),Vector3.UP)*Basis(Vector3.BACK,.192),seated,slot)

	# Look up to speak, then follow the thread back into the shed.
	var turn:=.0
	if m.cast.role=="w" and m.cast.rest>.0:
		turn=smoothstep(.0,.416,m.cast.pulse)*smoothstep(.046,.54,m.cast.rest)
	var at:Vector3=s.woman.to_local(s.camera.global_position)
	var e:Vector3=at-Vector3.UP*1.48
	var head:Node3D=s.woman.head
	head.rotation.y=lerp_angle(head.rotation.y,clampf(atan2(e.x,e.z),-.985,.985),turn)
	head.rotation.x=lerpf(head.rotation.x,clampf(-.296-asin(e.normalized().y),-.638,.34),turn)+.044*turn*sin(m.cast.pulse*5.46)
