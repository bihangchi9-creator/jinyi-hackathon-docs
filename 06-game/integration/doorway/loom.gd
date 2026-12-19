extends Node3D
## One shuttle, uninterrupted warp and two local returns. No screen-space gauge.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Motif = preload("res://integration/doorway/fire_pattern.gd")
const WIDE := .30
const NARROW := .60
const BORDER := .05
const WIDTH := .648
const RED := Color("be3020")
const IVORY := Color("ead4a0")
const GOLD := Color("f4b34c")
const HEART := Vector3(0,1.15,.125)
var x := 1.
var row := 0
var cooldown := 0.
var moving := false
var error := ""
var flash := 0.
var shuttle: Node3D
var body: StaticBody3D
var guide: Array[Node3D] = []
var weft: Array[Node3D] = []
var finished_rows: Array[MeshInstance3D] = []
var marker: Node3D
var edges: Array[MeshInstance3D] = []
var hint_latched := false
var sample: MeshInstance3D
var sample_line: MeshInstance3D
var pulse: ShaderMaterial
var pattern: MeshInstance3D
var projection: Node3D
var echo := false
var robe_material: ShaderMaterial
var bobbin: Node3D
var wrong := 0

func build() -> void:
	body = K.hitbox(self,"Timber",Vector3(0,.82,0),Vector3(1.39,1.64,.454))
	var wood := F.new(self)
	var work := K.new()
	for side in [-1.,1.]:
		var u: float = side*.62
		wood.box(F.HARDWOOD,Vector3(u,.85,0),Vector3(.094,1.7,.104),Color("814525"))
		wood.box(F.HARDWOOD,Vector3(u,.068,0),Vector3(.15,.136,.76),F.TIMBER)
		wood.beam(F.HARDWOOD,Vector3(u,.09,-.324),Vector3(u,.71,0),.066,.068,F.TIMBER)
		wood.beam(F.HARDWOOD,Vector3(u,.09,.334),Vector3(u,.62,0),.066,.063,F.TIMBER)
		for h in [.32,.596,1.5,1.64]:
			wood.box(F.BRASS,Vector3(u,h,0),Vector3(.105,.023,.114),Color("a67c43"))
		for i in 4:
			var d := .011*i
			work.cord([Vector3(u-.053,.63+d,.06),Vector3(u+.055,.686+d,.06)],.006,IVORY)
			work.cord([Vector3(u-.053,1.45+d,.06),Vector3(u+.055,1.42+d,.06)],.006,IVORY)
	for h in [.27,.695,1.582]:
		wood.rod(F.HARDWOOD,Vector3(-.73,h,0),Vector3(.73,h,0),.057,.057,Color("a66b37"),22)
		for side in [-1.,1.]:
			wood.rod(F.BRASS,Vector3(.715*side,h,0),Vector3(.75*side,h,0),.06,.051,Color("c59857"),16)
	wood.rod(F.CLOTH,Vector3(-.447,.695,0),Vector3(.447,.695,0),.092,.092,Color("b98852"),24)
	wood.flush()
	work.box(Vector3(0,1.142,.048),Vector3(.851,.88,.011),Color("80502e"))
	for i in 101:
		var u := (i-50)*.0081
		var c := Color("d7b476") if i%8 else Color("ffe5a6")
		work.rod(Vector3(u,.68,.086),Vector3(u,1.59,.07),.0027,.0027,c,5)
	for i in 103:
		var h := .725+i*.00805
		if h<1.03 or h>1.34:
			work.rod(Vector3(-.41,h,.082),Vector3(.41,h,.082),.0039,.0039,IVORY if i%4 else Color("bb8b55"),5)
	for s in [-1.,1.]:
		for i in 4:
			var u: float = (.365+i*.012)*s
			work.rod(Vector3(u,.703,.093),Vector3(u,1.574,.093),.005,.005,RED if i%2 else GOLD)
		for i in 14:
			var u: float = .388*s
			work.box(Vector3(u,.735+.061*i,.094),Vector3(.026,.026,.008),IVORY,Basis(Vector3.BACK,PI*.25))
	work.attach(self,"Warp",K.finish(.12))
	pattern = Motif.outline(self,.683,Color("853924"),.006,.08)
	pattern.position = Vector3(-.003,1.13,.099)
	for i in 2:
		var patch := Motif.stitch(self,.683,i==1)
		patch.position = Vector3(-.003,1.13,.106)
		finished_rows.append(patch)
		var h := level(i)
		var stop := coordinate(edge(i))
		var filigree := K.new()
		for j in 11:
			var u := coordinate(j*.1)
			filigree.rod(Vector3(u,h-.034,.115),Vector3(u,h+.035,.115),.002,.002,IVORY)
		for j in 6:
			var y := h-.024+j*.008
			filigree.rod(Vector3(-WIDTH*.5,y,.109),Vector3(stop,y,.109),.0042,.0042,Color("f7c974"))
			filigree.rod(Vector3(stop,y,.109),Vector3(WIDTH*.5,y,.109),.0042,.0042,Color("762119"))
		for s in [-1.,1.]:
			filigree.cord([Vector3(stop-.023,h+s*.063,.116),Vector3(stop,h+s*.033,.116),Vector3(stop+.023,h+s*.063,.116)],.005,IVORY)
		guide.append(filigree.attach(self,"Notch",K.finish(.12)))
		var thread := K.new()
		for j in 4:
			thread.rod(Vector3(0,-.012+.008*j,0),Vector3(1.,-.012+.008*j,0),.004,.004,RED,6)
		var ribbon := thread.attach(self,"Weft",K.finish(.28))
		ribbon.position = Vector3(0,h,.121)
		weft.append(ribbon)
	var cane := K.new()
	cane.loft([Vector3(.001,0,.001),Vector3(.018,.036,.012),Vector3(.02,.127,.015),Vector3(.001,.175,.001)],Vector3.ZERO,Color("edb363"),Basis(Vector3.BACK,-PI/2),0.,16)
	for i in 13:
		var u := .061+i*.004
		cane.rod(Vector3(u,0,0),Vector3(u+.0038,0,0),.019,.019,RED if i%2 else RED.darkened(.18))
	shuttle = cane.attach(self,"Bamboo",K.finish(.23))
	bobbin = K.pivot(self,"Spool")
	marker = K.pivot(self,"EdgeLight")
	pulse = K.finish(.15,.45)
	for i in 2:
		var point := K.new()
		point.ring(Vector3(0,0,.016),.031,.0044,GOLD,Basis.IDENTITY,16,i*PI,PI)
		edges.append(point.attach(marker,"Half",pulse))
	# A worked row above the two incomplete ones demonstrates a local turn.
	sample = cane.attach(self,"Example",K.finish(.13))
	var pass_back := K.new()
	for i in 2:
		pass_back.rod(Vector3(0,.008*i,0),Vector3(1.,.008*i,0),.004,.004,RED)
	sample_line = pass_back.attach(self,"ReturnThread",K.finish(.19))
	example(0.)
	_robe()
	reset()

func _robe() -> void:
	projection = K.pivot(self,"RememberedRobe",Vector3(0,2.46,0))
	var silk := K.new()
	# The robe is light, never a collectible historical object.
	var points := PackedVector3Array([Vector3(-.38,.55,0),Vector3(-.81,.44,0),Vector3(-1.,-.05,0),
		Vector3(-.76,-.19,0),Vector3(-.41,.04,0),Vector3(-.51,-.72,0),Vector3(.51,-.72,0),
		Vector3(.41,.04,0),Vector3(.76,-.19,0),Vector3(1.,-.05,0),Vector3(.81,.44,0),
		Vector3(.38,.55,0),Vector3(.13,.56,0),Vector3(0,.42,0),Vector3(-.13,.56,0),Vector3(-.38,.55,0)])
	silk.cord(points,.012,GOLD)
	for s in [-1.,1.]:
		silk.ring(Vector3(.45*s,.37,0),.078,.013,GOLD,Basis.IDENTITY,24,0.,TAU if s<0 else 4.41)
		silk.cord([Vector3(.16*s,.54,0),Vector3(-.13*s,.18,0),Vector3(-.32*s,-.17,0)],.008,GOLD)
		for i in 5:
			silk.ring(Vector3(s*(.055+.091*i),-.624,0),.046,.004,GOLD,Basis.IDENTITY,10,0.,PI)
	for j in 22:
		var h := -.665+.049*j
		silk.rod(Vector3(-.36,h,0),Vector3(.36,h,0),.002,.002,GOLD)
	robe_material = ShaderMaterial.new()
	robe_material.shader = preload("res://integration/doorway/echo.gdshader")
	silk.attach(projection,"SunMoon",robe_material)
	Motif.outline(projection,.44,GOLD,.009,1.2).position.y = -.34

func reset() -> void:
	x = 1.
	row = 0
	cooldown = 0.
	error = ""
	wrong = 0
	moving = false
	echo = false
	hint_latched = false
	example(0.)
	flash = 0.
	projection.hide()
	update_model()

func activate(on: bool) -> void:
	visible = on
	body.collision_layer = 4 if on else 0

func edge(i: int) -> float:
	return WIDE if i==0 else NARROW

func level(i: int) -> float:
	return 1.096+.139*i

func coordinate(value: float) -> float:
	return WIDTH*(value-.5)

func rewind(dt: float) -> void:
	moving = true
	error = ""
	var speed := .16 if absf(x-edge(row))<=.09 else .48
	x = maxf(0.,x-speed*dt)
	update_model()

func example(progress: float) -> void:
	sample.visible = progress>0. and progress<1.
	sample_line.visible = sample.visible
	if sample.visible:
		var turn := smoothstep(0.,.5,progress)-smoothstep(.5,1.,progress)
		var start := .99-.348*turn
		sample.position = Vector3(coordinate(start),1.369,.15)
		sample_line.position = Vector3(coordinate(start),1.369,.129)
		sample_line.scale.x = maxf(.0001,WIDTH*(1.-start))

func fits() -> bool:
	return absf(x-edge(row))<=BORDER+.000001

func release() -> bool:
	moving = false
	hint_latched = false
	cooldown = .67
	if not fits():
		wrong += 1
		error = "还缺一点，再往回带" if x>edge(row) else "过了，留住两色之间那道光"
		return false
	x = edge(row)
	row += 1
	flash = .65
	update_model()
	return true

func cancel() -> void:
	moving = false
	hint_latched = false
	x = 1.
	cooldown = 0.
	update_model()

func tick(dt: float, time: float) -> void:
	flash = maxf(0.,flash-dt)
	if cooldown>0.:
		cooldown = maxf(0.,cooldown-dt)
		if cooldown<=0.:
			x = 1.
			update_model()
	var shine := 1.43 if fits() or flash>0. else .27+.22*sin(time*5.)
	pulse.set_shader_parameter("glow",shine)
	if row>=2:
		shuttle.visible = false
		marker.visible = false

func show_robe(progress: float) -> void:
	projection.visible = progress>.02
	if projection.visible:
		projection.scale = Vector3.ONE*progress
		projection.position.y = 1.23+1.29*progress
		robe_material.set_shader_parameter("amount",progress*.71)

func update_model() -> void:
	var current := mini(1,row)
	shuttle.position = Vector3(coordinate(x),level(current),.15)
	marker.position = Vector3(coordinate(edge(current)),level(current),.133)
	var gap := smoothstep(.05,.145,absf(x-edge(current)))*.014
	edges[0].position.y = gap
	edges[1].position.y = -gap
	shuttle.visible = row<2
	marker.visible = row<2
	for i in 2:
		var f := edge(i) if i<row else (x if i==row and cooldown<=.0 or i==row and not error.is_empty() else 1.)
		weft[i].position.x = coordinate(f)
		weft[i].scale.x = maxf(.0001,(1.-f)*WIDTH)
		weft[i].visible = f<.999 and i==row
		finished_rows[i].visible = i<row
		guide[i].visible = i==row
