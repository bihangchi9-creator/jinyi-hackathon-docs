extends Node3D
## Coordinates in LandmarkSlot space. The only vertical movement is the gate stop.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const SINGLE := Vector3(1.12,1.38,3.76)
const DOUBLE := Vector3(.54,1.38,3.76)
const HOME := Vector3(.83,.82,3.68)
const WEDGE := Vector3(1.179,2.172,4.416)
const WEDGE_START := .46
const TAKE_LOAD := .89
const IRON := Color("494338")
const TWINE := Color("c59d63")
const RUST := Color("82231c")
const GOLD := Color("e8b85a")
var gate: AnimatableBody3D
var wedge: Node3D
var ring: Node3D
var latch: Node3D
var tail: Node3D
var knots: Array[Node3D] = []
var glint: Node3D
var tail_trim: Node3D
var pulse: Array[ShaderMaterial] = []
var highlights: ShaderMaterial
var tether: Array[Node3D] = []
var grips: Array[Node3D] = []
var haul: Array[Node3D] = []
var bearing: bool:
	get:
		if not wedge or not wedge.is_visible_in_tree() or tension<1.:
			return false
		# Check the underside of the moving outer strap in peg coordinates.
		# Replays cannot bear weight with a hidden or misplaced support.
		var local := wedge.to_local(gate.to_global(Vector3(1.172,0.,-.022)))
		return absf(local.x)<.048 and absf(local.y-.03)<.003 and local.z>=.0 and local.z<=.106
var slide := 0.
var tension := 0.
var hook := 0
var offset := 0.
var deflection := 0.
var winch_body: StaticBody3D
var post_body: StaticBody3D
var step_body: StaticBody3D
var shoe_finish: ShaderMaterial
var beam: Node3D
var traces: Node3D
var dark_wood := Color("53311c")

func construct() -> void:
	var frame := F.new(self)
	for side in [-1.,1.]:
		var x: float = 1.311*side
		frame.box(F.HARDWOOD,Vector3(x,1.85,4.48),Vector3(.084,3.7,.256),dark_wood)
		for h in [.17,.91,2.12,2.86,3.41]:
			frame.box(F.BRASS,Vector3(x,h,4.48),Vector3(.101,.063,.28),IRON)
			frame.rod(F.BRASS,Vector3(x,h,4.615),Vector3(x,h,4.636),.016,.014,F.GOLD)
		frame.rod(F.HARDWOOD,Vector3(x,3.11,4.47),Vector3(x*.74,3.58,4.47),.067,.076,F.TIMBER)
	frame.box(F.HARDWOOD,Vector3(0,3.55,4.46),Vector3(2.68,.182,.223),dark_wood)
	frame.box(F.BRASS,Vector3(0,3.43,4.46),Vector3(2.58,.034,.202),F.GOLD)
	var rope := K.new()
	for x in [-.94,.94]:
		frame.rod(F.BRASS,Vector3(x,3.38,4.265),Vector3(x,3.38,4.655),.111,.111,IRON,18)
		rope.ring(Vector3(x,3.38,4.663),.076,.014,TWINE)
		rope.rod(Vector3(x,3.38,4.64),Vector3(x,3.38,4.693),.032,.026,GOLD)
		for j in 8:
			haul.append(_segment(self,"Lift"))
	# An outer tread lets the carpenter set a shoulder-high wedge above the opening.
	frame.box(F.HARDWOOD,Vector3(1.04,.067,4.945),Vector3(.51,.134,.412),dark_wood)
	for z in [4.805,4.938,5.071]:
		frame.box(F.HARDWOOD,Vector3(1.04,.14,z),Vector3(.532,.039,.129),F.TIMBER)
	step_body = K.hitbox(self,"Tread",Vector3(1.04,.079,4.945),Vector3(.525,.159,.412))
	for side in [-1.,1.]:
		var x: float = WEDGE.x+side*.088
		frame.box(F.BRASS,Vector3(x,2.202,4.642),Vector3(.028,.235,.081),IRON)
		frame.rod(F.BRASS,Vector3(x,2.254,4.668),Vector3(x,2.254,4.688),.012,.01,GOLD)
	frame.box(F.HARDWOOD,Vector3(WEDGE.x,2.101,4.486),Vector3(.348,.082,.428),Color("8a4823"))
	frame.box(F.BRASS,Vector3(WEDGE.x,2.104,4.299),Vector3(.35,.092,.047),IRON)
	frame.box(F.BRASS,Vector3(WEDGE.x,2.103,4.69),Vector3(.338,.085,.032),F.GOLD)
	frame.flush()
	_build_stop()
	var crane := F.new(self)
	crane.box(F.HARDWOOD,Vector3(1.24,1.34,3.981),Vector3(.096,2.68,.128),F.TIMBER)
	crane.box(F.HARDWOOD,Vector3(.88,1.48,3.981),Vector3(.846,.118,.128),dark_wood)
	crane.box(F.HARDWOOD,Vector3(.88,.75,3.981),Vector3(.846,.113,.128),F.TIMBER)
	crane.beam(F.HARDWOOD,Vector3(.57,.748,3.98),Vector3(1.24,.19,3.98),.074,.072,F.TIMBER)
	crane.beam(F.HARDWOOD,Vector3(.47,1.49,3.98),Vector3(1.26,2.13,3.98),.081,.099,F.TIMBER)
	crane.flush()
	winch_body = K.hitbox(self,"WinchFrame",Vector3(.896,.855,3.991),Vector3(.788,1.71,.15))
	post_body = K.hitbox(self,"Guide",Vector3(-1.31,1.39,4.48),Vector3(.09,2.78,.24))
	for i in 2:
		var p: Vector3 = [SINGLE,DOUBLE][i]
		rope.cord([p+Vector3(0,.11,.195),p+Vector3(0,.0,.105),p,p+Vector3(0,.078,-.016)],.017,GOLD,12)
		rope.ring(p+Vector3(0,.007,.04),.066,.009,GOLD,Basis.IDENTITY,16,.14,PI-.28)
		rope.rod(p+Vector3.UP*.083,p+Vector3.UP*.38,.017,.017,TWINE)
		for j in 1+i:
			for n in 4:
				rope.ring(p+Vector3.UP*(.14+j*.092+n*.014),.029,.009,Color("e0cea1") if n<3 else RUST,Basis(Vector3.RIGHT,PI/2))
		rope.rod(p+Vector3.UP*.38,Vector3(.94,3.38,4.31),.014,.014,TWINE)
		rope.cord([HOME+Vector3.BACK*.097,p+Vector3.BACK*.094],.009,IRON)
		var knot := K.pivot(self,"Knot"+str(i),p+Vector3(-.079,.135,0))
		var wrap := K.new()
		wrap.ring(Vector3.ZERO,.042,.011,Color("db4522"))
		wrap.cord([Vector3(0,-.04,0),Vector3(.012,-.09,0),Vector3(.045,-.092,0)],.005,Color("e83821"))
		wrap.attach(knot,"Loop",K.finish(.31))
		knots.append(knot)
	rope.attach(self,"Cordage",K.finish(.065,.18))
	var hoop := K.new()
	hoop.ring(Vector3.ZERO,.062,.014,GOLD)
	hoop.rod(Vector3(0,-.068,0),Vector3(0,-.194,0),.02,.014,TWINE)
	for i in 6:
		hoop.ring(Vector3(0,-.134-i*.008,0),.022,.005,Color("ae3422"),Basis(Vector3.RIGHT,PI/2))
	ring = K.pivot(self,"GuideRing",HOME)
	highlights = K.finish(.38,.72)
	hoop.attach(ring,"Bronze",highlights)
	var stop := K.new()
	stop.box(Vector3(.068,0,0),Vector3(.146,.031,.038),GOLD)
	latch = stop.attach(ring,"Latch",K.finish(.15,.63))
	for i in 14:
		var section := _segment(self,"Return") as MeshInstance3D
		tether.append(section)
		pulse.append(section.mesh.surface_get_material(0))
	for i in 2:
		grips.append(_segment(self,"InHand"))
		grips[i].hide()
	tail = K.pivot(self,"Tail")
	var silk := K.new()
	silk.cord([Vector3(.34,.035,7.05),Vector3(.39,.05,7.36),Vector3(.59,.04,7.4),Vector3(.7,.035,7.28),Vector3(.48,.04,7.1)],.015,TWINE)
	silk.attach(tail,"Tassel",K.finish(.19))
	var trim := K.new()
	for i in 3:
		trim.ring(Vector3(.345+.005*i,.042,7.095+.014*i),.024,.006,GOLD)
	trim.ring(Vector3(.36,.042,7.08),.081,.009,GOLD,Basis(Vector3.RIGHT,PI/2))
	tail_trim = trim.attach(tail,"EchoBorder",K.finish(1.85,.55))
	var spark := K.new()
	spark.oval(Vector3.ZERO,Vector3.ONE*.034,Color("ffc665"))
	glint = spark.attach(self,"Reversal",K.finish(3.))
	_beam()

func _build_stop() -> void:
	gate = AnimatableBody3D.new()
	gate.name = "StopSlide"
	gate.sync_to_physics = false
	gate.collision_layer = 4
	gate.collision_mask = 0
	add_child(gate)
	var g := F.new(gate)
	for i in 4:
		g.box(F.HARDWOOD,Vector3(0,.086+i*.162,0),Vector3(2.546,.157,.128),Color("854620").darkened(.064*i))
	for x in [-1.172,-.93,0.,.93,1.172]:
		g.box(F.BRASS,Vector3(x,.33,0),Vector3(.08,.661,.159),IRON)
		for y in [.066,.565]:
			g.rod(F.BRASS,Vector3(x,y,-.095),Vector3(x,y,.095),.021,.021,F.GOLD)
			g.box(F.BRASS,Vector3(x,y,0),Vector3(.072,.072,.166),F.GOLD,Basis(Vector3.BACK,.785))
	g.box(F.HARDWOOD,Vector3(0,.036,0),Vector3(2.54,.065,.179),dark_wood)
	g.solid(Vector3(0,.33,0),Vector3(2.514,.66,.177))
	g.flush()
	var peg := K.new()
	peg.box(Vector3(0,0,.089),Vector3(.114,.06,.381),Color("ecb36a"))
	peg.box(Vector3(0,.002,.264),Vector3(.132,.078,.068),Color("c98641"))
	for z in [-.081,.246]:
		peg.box(Vector3(0,0,z),Vector3(.122,.073,.024),IRON)
	peg.box(Vector3(0,0,-.105),Vector3(.111,.062,.01),Color("ffd180"))
	shoe_finish = K.finish(.24)
	wedge = peg.attach(self,"Wedge",shoe_finish)

func _segment(parent: Node, tag: String) -> Node3D:
	var mesh := K.new()
	mesh.rod(Vector3.ZERO,Vector3.UP,.013,.013,TWINE,10,false)
	return mesh.attach(parent,tag,K.finish(.07))

func _beam() -> void:
	beam = K.pivot(self,"FallingBeam",Vector3(-2.22,4.88,3.73))
	var g := F.new(beam)
	g.box(F.HARDWOOD,Vector3(2.28,0,0),Vector3(4.56,.35,.36),Color("592e21"))
	for x in [.27,1.69,3.75,4.15]:
		g.box(F.BRASS,Vector3(x,0,0),Vector3(.082,.375,.377),IRON)
		g.rod(F.BRASS,Vector3(x,0,-.204),Vector3(x,0,.204),.036,.036,F.GOLD)
	g.flush()

func show_fixture(on: bool) -> void:
	visible = on
	for body in [winch_body,post_body,step_body,gate]:
		body.collision_layer = 4 if on else 0

func set_load(value: float, seat: float, person: Vector3) -> void:
	# An occupant blocks a downward stroke. The opening is never a teleporter.
	var occupied := absf(person.x)<1.58 and absf(person.z-4.48)<.48 and absf(person.y)<1.79
	# Proximity alone must never lift a closed stop. Ratchet only when the
	# previous clearance was sufficient to put the player's head below it.
	slide = maxf(.84 if occupied and slide>=.84 else 0.,value)
	var progress := smoothstep(WEDGE_START,.63,seat)*.62+smoothstep(.756,.856,seat)*.38
	wedge.position = WEDGE+Vector3.BACK*(1.-progress)*.25
	wedge.visible = seat>=WEDGE_START
	tension = smoothstep(TAKE_LOAD,1.,seat)
	shoe_finish.set_shader_parameter("glow",.16+.68*sin(PI*progress)+.33*tension)
	gate.position = Vector3(0,slide*2.226-.024*tension,4.48)
	for i in 2:
		var x: float = -.94 if i==0 else .94
		var start := Vector3(x,gate.position.y+.6,4.49)
		var from := start
		for j in 8:
			var u := float(j+1)/8.
			var p := start.lerp(Vector3(x,3.38,4.49),u)
			p += Vector3(-.164*x,-.11,.21)*sin(PI*u)*tension
			K.stretch(haul[i*8+j],from,p)
			from = p

func steer(u: float, toward: float) -> void:
	offset = clampf(u,-1.,1.)
	var slot := SINGLE.lerp(DOUBLE,(offset+1.)*.5)
	ring.position = HOME.lerp(slot,toward)
	deflection = (.54*(1.-absf(offset))+.35*(1.-toward))
	latch.rotation.z = deflection
	highlights.set_shader_parameter("glow",1. if seated()!=-1 else .24)

func seated() -> int:
	for i in 2:
		var p: Vector3 = [SINGLE,DOUBLE][i]
		if p.distance_to(ring.position)<=.09 and absf(latch.rotation.z)<deg_to_rad(15.):
			return i
	return -1

func strand(p: Vector3, unwind: float, show_tail: bool, grasp := Vector3.INF) -> void:
	tail.visible = show_tail
	tail_trim.visible = unwind<.99
	glint.visible = show_tail and unwind>.01 and unwind<.9
	var end := Vector3(.34,.035,7.05) if show_tail else Vector3(.83,.032,3.47)
	var weight := smoothstep(0.,.26,unwind)*(1.-smoothstep(.71,1.,unwind)) if grasp.is_finite() else 0.
	var tip := end.lerp(grasp,weight) if weight>0. else end
	var spark := (1.-smoothstep(.01,.89,unwind))*float(tether.size()-2)
	var start := p
	for i in tether.size():
		var t := minf(1.,float(i+1)/(tether.size()-2 if show_tail else tether.size()))
		var dest := p.lerp(tip,t)
		dest.y = maxf(.026,dest.y-sin(PI*t)*(.53-.44*weight if show_tail else .09))
		dest.x -= sin(t*TAU)*.067*(1.-weight)
		if show_tail and i>=tether.size()-2:
			dest = tip.lerp(end,.5 if i==tether.size()-2 else 1.)
			if i==tether.size()-2:
				dest.y -= .04*weight
		K.stretch(tether[i],start,dest)
		var trail := 1.-smoothstep(.0,2.28,absf(float(i)+.5-spark)) if glint.visible else 0.
		pulse[i].set_shader_parameter("glow",.07+trail*4.1)
		if i==floori(spark):
			glint.position = start.lerp(dest,spark-i)
		start = dest

func hold_at(point: Vector3, held: bool) -> void:
	if held:
		K.stretch(grips[0],point,Vector3(.096,3.49,4.42))
		K.stretch(grips[1],point,Vector3(.2,.03,3.87))
	for part in grips:
		part.visible = held
