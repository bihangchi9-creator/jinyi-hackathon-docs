extends Node3D
## D01-03 stand-ins. Placed at P. PenTip is the origin of the crayon, in metres.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Motif = preload("res://integration/doorway/fire_pattern.gd")
const Wrist = preload("res://player/wrist.gd")
const HEIGHT := .786
const PAPER := Vector2(.30,.21)
const RED := Color("ad1c14")
var stone: StaticBody3D
var board: Node3D
var pen: Node3D
var child: Wrist
var adult: Wrist
var wrist: MeshInstance3D
var support: MeshInstance3D
var upper_child: MeshInstance3D
var upper_adult: MeshInstance3D
var guardian: Node3D
var contact: Area3D
var marks: Array[MeshInstance3D] = []
var paper: Node3D
var taps := 0
var taps_heard := 0
var replies := 0
var time := 0.
var approach := 0.
var stroke := 0.
var pen_touched := false
var finished := false
var lifted := false
var tap_time := 0.
var wait_to_reply := 0.
var begun := false
var slides := 0

func build() -> void:
	stone = K.hitbox(self,"ReferenceStone",Vector3(0,HEIGHT*.5,0),Vector3(.89,HEIGHT,.5))
	var base := F.new(self)
	base.box(F.STONE,Vector3(0,.045,0),Vector3(.97,.09,.59),F.GREY)
	base.box(F.STONE,Vector3(0,.369,0),Vector3(.821,.659,.42),F.WHITE)
	base.box(F.STONE,Vector3(0,.654,0),Vector3(.841,.045,.46),F.GREY)
	base.box(F.STONE,Vector3(0,HEIGHT-.047,0),Vector3(.915,.094,.541),F.WHITE)
	base.box(F.STONE,Vector3(0,HEIGHT-.104,0),Vector3(.88,.026,.479),F.GREY)
	base.flush()
	board = K.pivot(self,"DrawingBoard")
	var board_mesh := K.new()
	board_mesh.box(Vector3.ZERO,Vector3(.337,.012,.241),Color("b38c57"))
	board_mesh.box(Vector3(.0,.006,-.103),Vector3(.065,.013,.021),Color("514736"))
	board_mesh.attach(board,"Wood",K.finish(.04))
	paper = K.pivot(board,"PaperSurface",Vector3(0,.008,0))
	var page := K.new()
	page.box(Vector3(0,-.001,0),Vector3(PAPER.x,.002,PAPER.y),Color("fff6d4"))
	page.attach(paper,"Paper",K.finish(.14))
	contact = Area3D.new()
	contact.collision_layer = 32
	contact.collision_mask = 0
	paper.add_child(contact)
	K.solid(contact,Vector3(0,-.001,0),Vector3(PAPER.x,.002,PAPER.y))
	var tint := K.finish(.13)
	for i in Motif.STEPS:
		var wax := K.new()
		var a := path(float(i)/Motif.STEPS)
		var b := path(float(i+1)/Motif.STEPS)
		wax.rod(a,b,.0029,.0027,RED,8)
		wax.rod(a+Vector3(.0016,0,.0015),b+Vector3(.0013,0,.0019),.0012,.0009,RED.lightened(.14),6)
		marks.append(wax.attach(paper,"Crayon",tint))
	pen = K.pivot(self,"PenTip")
	var pencil := K.new()
	pencil.rod(Vector3.ZERO,Vector3.UP*.013,.0014,.0063,RED,14)
	pencil.rod(Vector3.UP*.012,Vector3.UP*.096,.0063,.0063,Color("c73020"),14)
	for y in [.021,.026,.073,.079]:
		pencil.rod(Vector3.UP*y,Vector3.UP*(y+.002),.0066,.0066,Color("ffe4a1"),14)
	pencil.attach(pen,"Wax",K.finish(.16))
	adult = Wrist.new()
	child = Wrist.new()
	for h in [adult,child]:
		add_child(h)
		h.build(false,true)
	child.scale = Vector3.ONE*.71
	child.pose(0.,.91,5.)
	adult.pose(0.,.54,5.)
	wrist = Wrist.sleeve(self,Color("dd9b32"))
	support = Wrist.sleeve(self,Color("36526a"))
	upper_child = _arm(Color("c68032"))
	upper_adult = _arm(Color("28435a"))
	guardian = _onlooker(-1.,1.0,Color("28435a"))
	_onlooker(1.,.73,Color("c68032"))
	reset()

func _arm(dye: Color) -> MeshInstance3D:
	var part := K.new()
	part.loft([Vector3(.026,-.16,.026),Vector3(.094,-.02,.082),Vector3(.105,.29,.1),
		Vector3(.09,.66,.086),Vector3(.085,1.02,.09),Vector3(.052,1.18,.052)],Vector3.ZERO,dye,Basis.IDENTITY,.045)
	return part.attach(self,"Shoulder",K.finish(.046))

func _bend(upper: MeshInstance3D, lower: MeshInstance3D, shoulder: Vector3, hand: Vector3, side: float, size: float) -> void:
	var direction := shoulder.direction_to(hand)
	var away := Vector3(.13*side,-.97,-.63).slide(direction).normalized()
	var elbow := shoulder.lerp(hand,.47)+away*sqrt(maxf(.007,.12*size*size-.25*shoulder.distance_squared_to(hand)))
	K.stretch(upper,shoulder,elbow,size)
	K.stretch(lower,elbow,hand,size)

func _onlooker(side: float, size: float, color: Color) -> Node3D:
	var actor := K.pivot(self,"Visitor",Vector3(side*.695,0,-.16))
	K.shadow(actor,Vector3(0,.023,.032),Vector2(1.,.81))
	actor.scale = Vector3.ONE*size
	actor.rotation.y = -side*1.26
	var shape := K.new()
	shape.loft([Vector3(.206,.694,.16),Vector3(.192,1.08,.14),Vector3(.228,1.35,.128),Vector3(.1,1.43,.103)],Vector3.ZERO,color,Basis.IDENTITY,.034)
	shape.rod(Vector3(0,1.38,0),Vector3(0,1.58,.035),.066,.068,Color("cd926f"))
	for s in [-1.,1.]:
		shape.rod(Vector3(s*.102,.85,0),Vector3(s*.13,.088,.022),.105,.073,Color("3b4049"))
		shape.oval(Vector3(s*.13,.074,.057),Vector3(.081,.071,.151),Color("433d37"))
	shape.rod(Vector3(-side*.188,1.35,0),Vector3(-side*.245,.949,.067),.093,.078,color)
	shape.oval(Vector3(-side*.245,.88,.074),Vector3(.046,.088,.054),Color("b9825c"))
	shape.attach(actor,"Coat",K.finish(.06))
	var head := K.pivot(actor,"Face",Vector3(0,1.56,.09))
	var face := K.new()
	face.oval(Vector3.ZERO,Vector3(.102,.136,.115),Color("c48964"))
	face.oval(Vector3(0,.049,-.03),Vector3(.117,.123,.135),Color("282427"))
	face.oval(Vector3(0,-.02,.111),Vector3(.013,.022,.021),Color("bd8766"))
	for s in [-1.,1.]:
		face.rod(Vector3(.017*s,.005,.115),Vector3(.061*s,.008,.093),.004,.006,Color("352224"))
	if side<0:
		face.oval(Vector3(0,.105,.006),Vector3(.121,.072,.156),color)
		face.oval(Vector3(0,.065,.127),Vector3(.115,.013,.103),color)
	face.attach(head,"Profile",K.finish(.05))
	head.rotation.x = .48
	return head

func reset() -> void:
	approach = 0.
	stroke = 0.
	begun = false
	pen_touched = false
	finished = false
	lifted = false
	taps = 0
	taps_heard = 0
	replies = 0
	time = 0.
	tap_time = 0.
	wait_to_reply = 0.
	slides = 0
	for mark in marks:
		mark.hide()
	tick(0.,0.)

func activate(on: bool) -> void:
	visible = on
	stone.collision_layer = 4 if on else 0
	contact.collision_layer = 32 if on else 0

func chime() -> void:
	if finished:
		return
	if not begun:
		begun = true
		slides += 1
	taps = mini(3,taps+1)
	wait_to_reply = .65

func path(f: float) -> Vector3:
	var p := Motif.pos(f)*.183
	return Vector3(p.x,.0012,-p.y)

func under_tip() -> bool:
	var relative := paper.to_local(pen.global_position)
	if absf(relative.x)>PAPER.x*.5 or absf(relative.z)>PAPER.y*.5:
		return false
	# Probe only the paper face. A stone hit may never authorize ink.
	var q := PhysicsRayQueryParameters3D.create(pen.global_position+Vector3.UP*.03,pen.global_position-Vector3.UP*.16,32)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	return get_world_3d().direct_space_state.intersect_ray(q).get("collider")==contact

func tick(dt: float, t: float) -> void:
	if begun:
		time += dt
	approach = smoothstep(.47,1.82,time)
	guardian.rotation.y = smoothstep(.01,.59,time)*(1.-smoothstep(1.05,1.92,time))
	guardian.rotation.x = .52-.21*guardian.rotation.y
	board.position = Vector3(-.416*(1.-approach),HEIGHT+.007+.087*(1.-approach),0)
	board.rotation.z = -.148*(1.-approach)
	var p := path(stroke)+Vector3.UP*(HEIGHT+.015)
	var float_height := .064+sin(t*2.7)*.008
	if approach>=1. and not lifted and under_tip():
		float_height *= 1.-smoothstep(1.96,2.41,time)
		if float_height<.0001 and absf(paper.to_local(pen.global_position).y)<.004:
			pen_touched = true
			stroke = move_toward(stroke,1.,dt*.177)
			var complete := floori(stroke*Motif.STEPS)
			if complete>0:
				marks[complete-1].visible = true
			p = paper.position+board.position+path(stroke)
			if stroke>=1.:
				lifted = true
	if lifted:
		tap_time += dt
		wait_to_reply = maxf(0.,wait_to_reply-dt)
		float_height = .093*smoothstep(.0,.54,tap_time)
		if tap_time>.64:
			var beat := (tap_time-.64)/.51
			var hits := mini(taps,floori(beat+.02))
			if hits>taps_heard:
				taps_heard = hits
				replies += 1
			float_height = .086 if taps_heard==taps else .012+.075*absf(cos(beat*PI*.99))
			if beat>taps+.82 and wait_to_reply<=0.:
				finished = true
	pen.position = p+Vector3.UP*float_height
	pen.rotation.z = -.43-(2.19*smoothstep(.05,.53,tap_time) if lifted else .0)
	if lifted:
		pen.position.y += .089*smoothstep(.05,.54,tap_time)
	child.position = pen.position+pen.basis.y*.05+Vector3(.076,.026,-.024)
	child.rotation = Vector3(-.19,1.78,.41)
	adult.position = board.position+Vector3(-.228,.031,-.027)
	adult.rotation = Vector3(-.14,-1.67,-.21)
	_bend(upper_child,wrist,Vector3(.613,.97,-.031),child.position,1.,.76)
	_bend(upper_adult,support,Vector3(-.635,1.31,.017),adult.position,-1.,1.)
