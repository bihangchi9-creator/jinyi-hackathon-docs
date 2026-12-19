extends Node3D
## Replaceable A01–A03 rehearsal rig. Origin is the band centre. Fingers point -Z.
const K = preload("res://world/architecture/study.gd")
const Hand = preload("res://player/hand.gd")
var form := Hand.new()
const Tailor = preload("res://player/tailor.gd")
const Casting = preload("res://player/casting.gd")
const CLOTH := Tailor.CLOTH
const GRIP := Vector3(-.004,-.029,-.115)
const TIE := Color("b62419")
const BRASS := Color("d8a865")
const THREAD := Color("ffefd1")
const WRAP := Color("a59b84")
var bell: Node3D
var tongue: Node3D
var thread: Node3D
var shine: ShaderMaterial
var joints: Array[Node3D] = []
var thumb: Node3D
var echoes: Array[MeshInstance3D] = []
var skin := Color("b17654")
var raised := 0.
var untying := 0.
var memories: Array[Node3D] = []
var cores: Array[Node3D] = []
var gold: ShaderMaterial
var thread_tug := 0.

func build(soot := false, bare := false) -> void:
	if soot:
		skin = Color("815747")
	form.build(self,soot)
	K.pivot(self,"Grip_R",GRIP)
	for i in range(1,13):
		joints.append(form.bones[i])
	thumb = form.bones[13]
	if bare:
		return
	Tailor.band(self,Color("1d2d30") if soot else CLOTH)
	thread = Tailor.knots(self)
	_memories()
	_bell()

func _memories() -> void:
	gold = Casting.material()
	for i in 2:
		var x := -.022 if i==0 else .022
		var anchor := K.pivot(self,"Saved"+str(i+1),Tailor.back(Vector2(x,-.021),.00332))
		anchor.basis = Basis(Vector3.FORWARD,asin(x/.036))
		var cord := K.new()
		cord.ring(Vector3.ZERO,.00433,.00103,Casting.BRONZE,Basis(Vector3.RIGHT,1.41),24)
		cord.oval(Vector3(0,-.00061,0),Vector3(.00441,.00156,.00483),Casting.DARK)
		cord.attach(anchor,"Remembered",gold)
		var loop := K.new()
		loop.oval(Vector3(0,.00073,0),Vector3(.00347,.00157,.00347),Casting.WARM)
		cores.append(loop.attach(anchor,"Core",gold))
		anchor.hide()
		memories.append(anchor)

func remember(total: int, loose: bool, shine_strength: float) -> void:
	if not gold:
		return
	for i in memories.size():
		memories[i].visible = i<total and untying<.94
		cores[i].visible = not loose
		memories[i].scale = Vector3.ONE*(1.+shine_strength*.42 if i==total-1 else 1.)
	gold.set_shader_parameter("glow",.037+2.4*shine_strength)

func _bell() -> void:
	bell = K.pivot(self,"Bell_R",Vector3(-.046,.0033,.012))
	shine = Casting.material()
	Casting.make(bell,shine)
	tongue = K.pivot(bell,"ClapperPivot",Vector3(0,-.032,0))
	Casting.clapper(tongue,shine)
	for i in 2:
		var arc := K.new()
		arc.ring(Vector3.DOWN*.052,.041,.0015,THREAD,Basis.IDENTITY,16,2.49,1.35)
		var trace := arc.attach(bell,"Chime",K.finish(2.5))
		trace.visible = false
		echoes.append(trace)

func pose(amount: float, grip: float, ring_age: float) -> void:
	raised = amount
	form.curl(grip)
	if not bell:
		return
	var swing := sin(ring_age*25.)*exp(-ring_age*3.8)
	# Resolve gravity in the wrist frame. Repeatedly assigning a world
	# transform can round-trip the tiny knot origin through the entire hall.
	var to_wrist := global_basis.inverse()
	var hanging := Basis(Vector3.UP,global_rotation.y)*Basis(Vector3.BACK,.54*swing-.48)
	bell.basis = to_wrist*hanging
	tongue.rotation.z = -.48*swing
	var fall := Vector3.DOWN*.687+hanging.z*.714-hanging.x*.251
	thread.basis = to_wrist*Basis.looking_at(fall,hanging.z)*Basis(Vector3.BACK,swing*.41+untying*1.16-thread_tug*.71)
	thread.position.x = -.045-.032*untying-.009*thread_tug
	var glint := 0.
	for i in 2:
		var t := (ring_age-i*.24)/.22
		echoes[i].visible = t>=0. and t<1.
		if echoes[i].visible:
			var size := .9+t*(.83 if i==0 else .43)
			echoes[i].scale = Vector3.ONE*size
			echoes[i].position.y = .052*(size-1.)
			glint += sin(PI*t)*(1.5 if i==0 else .65)
	shine.set_shader_parameter("glow",.11+glint)

static func sleeve(parent: Node3D, dye: Color) -> MeshInstance3D:
	return Tailor.sleeve(parent,dye)
