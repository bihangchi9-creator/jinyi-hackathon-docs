extends Node3D
## Three physically distinct traces at the threshold. The same unequal stitch
## lengths appear in the dust, in the gate ledger and on both right wrists.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Table = preload("res://integration/embers/offering.gd")
const Figure = preload("res://integration/doorway/figure.gd")
const Lettering = preload("res://integration/embers/lettering.gd")
const Tailor = preload("res://player/tailor.gd")
const Mending = preload("res://integration/embers/mending.gd")
var scrap: Node3D
const STEPS := preload("res://integration/embers/grounds/paces.gd").TURN
const BOOK := Vector3(3.68,.956,3.57)
const GUARD := Vector3(.68,0,2.315)
const STITCH := Color("f9ecd5")
const COVER := Color("203343")
var keeper: Figure
const Warden = preload("res://integration/embers/warden.gd")
var garb: Warden
var desk: StaticBody3D
var light: OmniLight3D
var m: Node3D
var ring_age := 10.
var seam := K.finish(1.14)
var cuff_lift := 0.
var memory_walk:=.0
func footsteps(t:float) -> Vector3:
	var z:=19.21-minf(16.895,maxf(.0,t-.68)*3.56)
	var x:=2.872+.18*smoothstep(17.7,19.23,z)
	x=lerpf(.133,x,smoothstep(7.51,11.29,z))
	x=lerpf(GUARD.x,x,smoothstep(2.316,4.21,z))
	return Vector3(x,-clampf((z-11.)*.5,.0,3.165),z)

func _retracing(t:float) -> float:
	var delayed:=smoothstep(.68,.84,t)*(1.-smoothstep(5.26,5.45,t))
	var p:=footsteps(t)
	var axis:=footsteps(t+.054)-footsteps(t-.054)
	var bearing:=atan2(axis.x,axis.z) if axis.length_squared()>.0001 else PI
	var turn:=lerp_angle(.26,PI,smoothstep(.0,.671,t))
	turn=lerp_angle(turn,bearing,delayed)
	var rest:=smoothstep(5.436,6.42,t)
	var hesitate:float=m.day.heel_rest
	delayed*=1.-hesitate
	keeper.position=p
	keeper.rotation.y=lerp_angle(turn-.78*hesitate,.0,rest)
	var d:=19.21-p.z
	var along:=minf(d,1.87)/.537+clampf(d-1.87,.0,6.4)/.4+maxf(.0,d-8.27)/.599
	keeper.stride=PI*along
	keeper.animate(t,.0,delayed,.0,5.)
	keeper.head.rotation.x=.092+.17*delayed
	keeper.head.rotation.y=.21*sin(TAU*rest)-.74*hesitate
	if int(along)!=m.day.returned_step and m.state=="trace":
		m.day.returned_step=int(along)
		m.sound(&"step_stone_a" if m.day.returned_step%2==0 else &"step_stone_b",keeper.global_position,.418)
		if m.day.returned_step%8==0: m.sound(&"bell",keeper.global_position+Vector3.UP,.29)
	return delayed


func build(owner_: Node3D) -> void:
	m = owner_
	_tracks()
	_register()
	keeper = Figure.new()
	add_child(keeper)
	keeper.build("Guard")
	keeper.position = GUARD
	if ResourceLoader.exists(Warden.SOURCE):
		garb=Warden.new()
		keeper.add_child(garb)
		if not garb.fit(keeper):
			garb.hide()
			garb.queue_free()
			garb=null
	light = OmniLight3D.new()
	light.position = Vector3(.92,2.48,4.59)
	light.light_color = Color("ffe1b3")
	light.light_specular = .32
	light.omni_range = 5.32
	light.light_volumetric_fog_energy = .017
	add_child(light)

static func three(k: K, p: Vector3, scale_: float) -> void:
	for i in 3:
		var a := Vector3((i-1)*.013,0.,-.017)*scale_
		var b := Vector3((i-1)*.013+(.007 if i==2 else 0.),0.,[.014,.003,.009][i])*scale_
		var arc := p+(a+b)*.5+Vector3.UP*.0022*scale_
		k.cord([p+a,arc,p+b],.00172*scale_,STITCH,8)

func _tracks() -> void:
	var s := K.new()
	var rand := RandomNumberGenerator.new()
	rand.seed = 17102
	for path in 3:
		var size_: float = [.93,1.12,1.03][path]
		for i in (16 if path==2 else 15):
			var foot := 1 if i%2==0 else -1
			var x := (.079*foot+.026*sin(i*2.1))*size_
			var z := 2.59+.357*i
			var angle := foot*.115
			if path==2:
				x += .13+.52*smoothstep(9.,15.,i)
				z = 7.682-.357*i
				angle -= .25*smoothstep(9.,14.,i)
			else:
				x += (-1. if path==0 else 1.)*(.78+.21*sin(i*.41))
				angle += PI+.19*(1.-float(path)*2.)
			# Top surfaces are 20.5 mm inside and 4 mm outside the door.
			var height := .022 if z<4.674 else .0055
			var q := Vector3(x,height+path*.00032,z)
			var orient := Basis(Vector3.UP,angle)
			var u := orient.x*.09*size_
			var v := orient.z*.157*size_
			var packed := Color(rand.randf(),float(foot==1),rand.randf_range(.83,.98) if path!=2 else .996,float(path==2))
			s.quad(q-u+v,q+u+v,q+u-v,q-u-v,packed)
	var dust := ShaderMaterial.new()
	dust.shader = preload("res://integration/embers/soot.gdshader")
	var prints := s.attach(self,"Soles",dust)
	prints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var threads := K.new()
	three(threads,Vector3(.373,.025,2.31),2.83)
	threads.cord([Vector3(.401,.026,2.34),Vector3(.43,.024,2.378),Vector3(.5,.021,2.369),Vector3(.52,.021,2.396)],.0028,STITCH)
	threads.attach(self,"BrokenThread",seam)

static func lettering(parent: Node3D, p: Vector3, words: String, height: float, colour: Color) -> Label3D:
	var inscription := Label3D.new()
	inscription.font = Lettering.typeface()
	inscription.text = words
	inscription.font_size = 64
	inscription.pixel_size = height/64.
	inscription.outline_size = 0
	inscription.modulate = colour
	inscription.position = p
	inscription.rotation.x = -PI*.5
	inscription.double_sided = false
	inscription.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inscription)
	return inscription

func _register() -> void:
	desk = Table.table(self,Vector3(BOOK.x,0,BOOK.z),1.69,.88,.907,"RegisterDesk")
	var leaf := K.pivot(self,"Register",BOOK)
	leaf.rotation.y = PI-.126
	var k := K.new()
	for side in [-1.,1.]:
		var x: float = .18*side
		k.box(Vector3(x,-.039,0),Vector3(.36,.017,.519),COVER)
		for pag in 8:
			k.box(Vector3(x,-.029+pag*.004,0),Vector3(.346-.003*cos(pag),.004,.495-.003*absf(cos(pag*2.))),Color("dfc890").lightened(.027*pag))
		for z in [-.209,.209]:
			k.rod(Vector3(x-.145,.0015,z),Vector3(x+.145,.0015,z),.0013,.0013,Color("804736"),6)
		for j in 7:
			var p := Vector3(x-.144+.048*j,.0014,0)
			k.rod(p-Vector3.BACK*.21,p+Vector3.BACK*.21,.00082,.00082,Color("8a5c43"),5)
	for j in 10:
		var z := j*.047-.209
		k.cord([Vector3(-.013,.001,z),Vector3(0,.006,z),Vector3(.014,.001,z+.005)],.0028,Color("946039"))
	# Each ruled column reads top to bottom, the name of the book at right.
	for col in 3:
		var words: String = ["值守名册","祾恩殿","当值壹人"][col]
		var x := .298-.096*col
		for i in words.length():
			var c := Vector3(x,.004,-.146+.058*i+.047*col)
			lettering(leaf,c,words[i],.036 if col==0 else .032,Color("852e1b") if col==2 else Color("342417"))
	k.rod(Vector3(.487,-.03,-.289),Vector3(.492,-.03,.123),.011,.01,Color("926339"))
	k.rod(Vector3(.492,-.03,.123),Vector3(.494,-.043,.18),.013,.002,Color("19161b"))
	k.attach(leaf,"Bound",K.finish(.23))
	scrap = Mending.build(leaf)

func apply(s: String, dt: float) -> void:
	visible = s in ["title","day","book","print","trace","truth","bearing","lifting","setting","brocade","thread","beam","sip"]
	desk.collision_layer = 4 if visible and s!="title" else 0
	if s=="unwind" and m.coming==4: visible=true
	$Soles.visible=not m.touring and s!="title"
	$BrokenThread.visible=s!="title"
	if not visible: return
	ring_age=minf(5.,ring_age+dt)
	keeper.visible=(s=="trace" and m.age>=1.16) or s in ["truth","title"]
	var instant:float=m.clock
	light.light_energy=.926
	cuff_lift=0.
	seam.set_shader_parameter("glow",1.01+.15*sin(instant*3.1))
	if not keeper.visible:
		return
	keeper.position = GUARD
	keeper.rotation.y = 0.
	memory_walk=.0
	if s=="title":
		keeper.position=Vector3(-1.982,.007,10.59)
		keeper.rotation.y=PI+.57
		keeper.animate(instant,.0,.0,.0,5.)
		keeper.reach(Vector3(-.3,.85+.006*cos(2.1*instant),.093),.0,5.)
	elif s=="truth":
		keeper.rotation.y = -PI*smoothstep(.1,2.88,m.age)
		var steps:=smoothstep(2.6,6.16,m.age)
		keeper.position.z-=steps*1.73
		keeper.position.x-=steps*.28
		keeper.stride=steps*10.97
		memory_walk=sin(PI*steps)*.81
		keeper.animate(instant,0.,sin(steps*PI),cuff_lift,ring_age)
		keeper.visible=m.age<5.18 or m.age>=9.09 and m.age<13.11
		if m.age>=9.09:
			var advance:=smoothstep(9.09,13.11,m.age)
			keeper.position.z-=advance*1.56
			keeper.position.x-=advance*.39
			keeper.stride+=advance*10.97
			memory_walk=sin(advance*PI)*.81
			keeper.animate(instant,.0,memory_walk,.0,ring_age)
			keeper.reach(Vector3(-.26,.951+.193*advance,.227+.114*advance),advance*.364,5.)
	elif s=="trace":
		memory_walk=_retracing(m.day.retrace)
	else:
		keeper.animate(instant,dt,0.,cuff_lift,ring_age)
	for echo in keeper.right.echoes: echo.hide()
	if garb:
		garb.serve(m.clock,.0,s,m.age,.0)
		var climbing:=keeper.position.z>11.02 and keeper.position.z<17.42
		garb.walk(keeper.stride,memory_walk,climbing)
