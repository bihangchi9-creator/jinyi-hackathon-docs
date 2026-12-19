extends Node3D
## Rotating trestle. A hooked rope moves the keeper; reversing the hinge clears it.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
var frame: Node3D
var body: StaticBody3D
var peg: Node3D
var lip: Node3D
var shoulder: Node3D
var cords: Array[Node3D] = []
var cable: Node3D
var knots: Node3D
var slope := 0.
var relief := 0.
var secured := false
var flipped := 0.
var link: Node3D
var shoe: Node3D
var target: Node3D
var blocker: StaticBody3D
var screen: Node3D

func build(parent: Node3D) -> void:
	body = K.hitbox(self,"Braces",Vector3(0,.74,-.079),Vector3(1.56,1.48,.57))
	frame = K.pivot(self,"RackPivot",Vector3(-.64,.076,0))
	var g := F.new(frame)
	for x in [.0,1.219]:
		g.box(F.HARDWOOD,Vector3(x,.875,0),Vector3(.136,1.74,.133),F.TIMBER)
		for y in [.06,1.19,1.58]:
			g.box(F.BRASS,Vector3(x,y,0),Vector3(.155,.074,.151),Color("55473a"))
	for h in [.21,1.31,1.66]:
		g.box(F.HARDWOOD,Vector3(.61,h,0),Vector3(1.5,.128,.138),Color("8b5532"))
	g.beam(F.HARDWOOD,Vector3(.017,.224,.086),Vector3(1.16,1.575,.086),.084,.147,Color("66361e"))
	g.flush()
	var seat := F.new(self)
	seat.box(F.HARDWOOD,Vector3(0,.098,0),Vector3(1.59,.178,.35),F.TIMBER)
	seat.box(F.HARDWOOD,Vector3(.69,.65,.141),Vector3(.163,1.34,.169),Color("492e1c"))
	seat.box(F.BRASS,Vector3(.69,1.31,.14),Vector3(.18,.072,.186),F.GOLD)
	seat.rod(F.BRASS,Vector3(-.64,.12,-.24),Vector3(-.64,.12,.24),.066,.066,F.GOLD)
	seat.flush()
	var block := K.new()
	block.box(Vector3.ZERO,Vector3(.31,.196,.132),Color("bc8853"))
	block.cord([Vector3(-.094,.099,.074),Vector3(0,.001,.074),Vector3(.094,.099,.074)],.014,Color("ffe3a2"))
	shoulder = block.attach(frame,"RackShoulder",K.finish(.17))
	shoulder.position = Vector3(.74,1.18,.174)
	target = K.pivot(self,"WedgeGrip",Vector3(.39,.97,.343))
	var keeper := K.new()
	keeper.box(Vector3.ZERO,Vector3(.125,.18,.136),Color("765339"))
	keeper.box(Vector3(.115,-.071,0),Vector3(.312,.049,.132),Color("a77b42"))
	keeper.cord([Vector3(-.067,.0,.071),Vector3(.067,.0,.071)],.009,F.GOLD)
	lip = keeper.attach(self,"WedgeSlot",K.finish(.2))
	var wedge := K.new()
	wedge.box(Vector3.ZERO,Vector3(.121,.057,.243),Color("e4ac69"))
	wedge.box(Vector3(0,0,.075),Vector3(.135,.072,.044),Color("62503e"))
	peg = wedge.attach(self,"Peg",K.finish(.24))
	var rope := K.new()
	for i in 2:
		rope.ring(Vector3(.0,i*.056,0),.061,.017,Color("ac291e"))
	knots = rope.attach(self,"Double",K.finish(.25))
	cable = K.pivot(parent,"SideRope")
	var brackets := F.new(cable)
	var runners := K.new()
	for p in [Vector3(.54,2.84,3.76),Vector3(4.02,2.84,-.08)]:
		brackets.rod(F.HARDWOOD,p,p+Vector3.UP*2.98,.042,.046,Color("55301c"))
		brackets.rod(F.BRASS,p+Vector3.FORWARD*.064,p+Vector3.BACK*.064,.086,.086,Color("8b613e"))
		runners.ring(p+Vector3.BACK*.068,.062,.011,Color("ca9658"))
		runners.rod(p+Vector3.FORWARD*.071,p+Vector3.BACK*.091,.024,.021,Color("c6974c"))
	brackets.flush()
	runners.attach(cable,"Pulleys",K.finish(.08,.33))
	var twine := K.new()
	twine.rod(Vector3.ZERO,Vector3.UP,.015,.015,Color("c69856"))
	var mesh := twine.mesh(K.finish(.12))
	for i in 22:
		var part := MeshInstance3D.new()
		part.mesh = mesh
		cable.add_child(part)
		cords.append(part)
	# Simple timber shutter across the right side of the view, not the central escape lane.
	screen = K.pivot(parent,"BraceTail",Vector3(1.234,2.68,4.34))
	var diagonal := F.new(screen)
	diagonal.beam(F.HARDWOOD,Vector3.ZERO,Vector3(-.79,-1.68,0),.123,.165,F.TIMBER)
	diagonal.beam(F.HARDWOOD,Vector3(-.045,-.4,.087),Vector3(-.778,-1.58,.087),.077,.093,Color("956034"))
	diagonal.flush()
	reset()

func reset() -> void:
	secured = false
	relief = 0.
	slope = 0.
	flipped = 0.
	peg.visible = true
	model()

func activate(on: bool) -> void:
	visible = on
	body.collision_layer = 4 if on else 0
	cable.visible = on
	screen.visible = on and not secured

func free_of_slot() -> bool:
	var upper := to_local(shoulder.global_position)+Vector3.UP*.105
	return relief>=.99 and slope>=.8 and upper.x+.14<lip.position.x-.064

func tick(dt: float, tensioned: bool, turning: bool) -> void:
	relief = move_toward(relief,1. if tensioned else 0.,dt*1.26)
	if secured:
		flipped = move_toward(flipped,1.,dt*.93)
		slope = 1.
	else:
		var limit := 1. if relief>=.99 else .25
		slope = move_toward(slope,limit if turning else 0.,dt*(.79 if turning else 1.9))
	model()

func model() -> void:
	frame.rotation.z = lerpf(-.279+.403*slope,.98,smoothstep(.0,1.,flipped))
	lip.position = Vector3(.396,1.13+.426*relief,.28)
	peg.position = Vector3(.394,.97,.25)
	knots.position = lip.position+Vector3(0,.118,0)
	screen.rotation.z = smoothstep(.0,1.,flipped)*-1.39
	screen.visible = visible and flipped<.97
	var start := Vector3(.54,2.84,3.76)
	var runner := Vector3(4.02,2.84,-.08)
	var end := cable.to_local(knots.global_position)
	var from := start
	var count := cords.size()-2
	K.stretch(cords[count],Vector3(.54,1.76,3.76),start)
	K.stretch(cords[count+1],runner,end)
	for i in count:
		var u := float(i+1)/count
		var p := start.lerp(runner,u)
		# Slack runs below the two sheaves. The hanging return shortens as
		# the second hook takes the weight of the shoulder.
		p.y -= 4.*u*(1.-u)*lerpf(.77,.034,relief)
		K.stretch(cords[i],from,p)
		from = p
