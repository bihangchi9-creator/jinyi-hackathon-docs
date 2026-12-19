extends Node3D
## The wings of the south entry are real occluders. They open away from
## the room. A return from the side aisle must never wedge the player.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const W = preload("res://integration/embers/west.gd")
const SOUTH := Vector3(0.,1.42,4.61)
const BRAZIER := Vector3(-11.963,0.,-7.518)
const CLAY := Color("823326")
const IRON := Color("483731")
const OCHRE := Color("b18045")
var wings: Array[AnimatableBody3D] = []
var hinges: Array[Node3D] = []
var rack: StaticBody3D
var passage: SpotLight3D
var m: Node3D
var turn := 0.
var delay := 0.
var out := false
var opened_once:=false
var glow: OmniLight3D
var charcoal: Node3D
var cover:=preload("res://integration/embers/grounds/coal.gd").new()

func build(owner_node: Node3D) -> void:
	m=owner_node
	for k in [-1.,1.]: _door(k)
	passage=SpotLight3D.new()
	passage.name="Morning"
	add_child(passage)
	passage.position=Vector3(.89,3.49,6.29)
	passage.look_at(to_global(Vector3(-.86,.1,1.15)))
	passage.light_color=Color("ffdfac")
	passage.light_specular=.45
	passage.light_volumetric_fog_energy=1.76
	passage.spot_range=10.
	passage.spot_angle=32.
	passage.spot_angle_attenuation=1.58
	passage.spot_attenuation=.69
	passage.shadow_bias=.032
	passage.shadow_normal_bias=.43
	passage.shadow_enabled=true
	_brazier()

func _door(k: float) -> void:
	var leaf := AnimatableBody3D.new()
	leaf.sync_to_physics=false
	leaf.name="LacquerEast" if k>0. else "LacquerWest"
	leaf.collision_mask=0
	leaf.set_meta("witness","south")
	add_child(leaf)
	leaf.position=Vector3(1.366*k,0.,SOUTH.z)
	wings.append(leaf)
	var g:=F.new(leaf)
	var x:=-k*.673
	g.solid(Vector3(x,2.16,0),Vector3(1.338,4.32,.115))
	g.box(F.HARDWOOD,Vector3(x,.936,0),Vector3(1.29,1.802,.086),F.DARK)
	g.box(F.LACQUER,Vector3(x,3.94,0),Vector3(1.274,.84,.084),CLAY)
	for l in [0.,.19,1.018,1.202,1.342]:
		g.box(F.LACQUER,Vector3(-l*k,2.2,0),Vector3(.077,4.38,.179),F.RED)
	for h in [.135,1.072,1.654,1.82,3.54,3.85,4.31]:
		g.box(F.LACQUER,Vector3(x,h,0),Vector3(1.345,.115,.168),F.RED)
	for j in range(1,10):
		g.box(F.HARDWOOD,Vector3(-k*(.063+.124*j),2.68,0),Vector3(.033,1.686,.054),F.DARK)
	for j in 7:
		g.box(F.HARDWOOD,Vector3(x,1.97+.236*j,0),Vector3(1.28,.031,.054),F.DARK)
	var metal:=K.new()
	var handle:=K.pivot(leaf,"Knockers",Vector3(-k*1.112,1.45,0.))
	hinges.append(handle)
	var rings:=K.new()
	for face in [-1.,1.]:
		var z:float=.067*face
		for p in [Vector3(.603,.598,.744),Vector3(1.347,.599,.419),Vector3(4.084,.664,.305)]:
			var centre:=Vector3(x+k*.049,p.x,z)
			g.box(F.LACQUER,centre,Vector3(.741,p.z,.053),CLAY)
			for a in [-1.,1.]:
				g.box(F.LACQUER,centre+Vector3(.347*a,0,.022*face),Vector3(.026,p.z,.037),F.RED)
				g.box(F.BRASS,centre+Vector3(0,(p.z*.5-.021)*a,.035*face),Vector3(.679,.011,.009),OCHRE)
			g.box(F.LACQUER,centre+Vector3(0,0,.033*face),Vector3(.123,.123,.029),F.DARK,Basis(Vector3.BACK,PI*.25))
			g.box(F.BRASS,centre+Vector3(0,0,.05*face),Vector3(.082,.082,.016),OCHRE,Basis(Vector3.BACK,PI*.25))
		for h in [1.07,1.659,3.859]:
			for j in 5:
				var u:=-k*(.129+.27*j)
				metal.oval(Vector3(u,h,face*.092),Vector3(.03,.03,.024),F.GOLD)
		var point:=Vector3(-k*1.112,1.45,face*.086)
		g.rod(F.BRASS,point-Vector3(0,0,.056*face),point+Vector3(0,0,.018*face),.148,.117,OCHRE,12)
		metal.ring(point+Vector3(0,0,.019*face),.105,.009,F.GOLD)
		metal.oval(point+Vector3(0,0,.041*face),Vector3(.05,.048,.043),F.GOLD)
		rings.ring(Vector3(0.,-.111,.153*face),.112,.018,F.GOLD)
	for h in [.27,1.78,3.24,4.04]:
		g.rod(F.BRASS,Vector3(0,h-.09,0),Vector3(0,h+.09,0),.098,.098,OCHRE,14)
	g.flush()
	metal.attach(leaf,"Bosses",K.finish(.052,.71))
	rings.attach(handle,"Rings",K.finish(.076,.77))

func _brazier() -> void:
	rack=K.hitbox(self,"CharcoalStand",BRAZIER+Vector3.UP*.721,Vector3(.672,1.442,.672))
	rack.set_meta("witness","brazier")
	var foot:=K.pivot(rack,"Legs",-Vector3.UP*.721)
	foot.add_child(cover)
	cover.assemble()
	var g:=F.new(foot)
	for i in 3:
		g.local(Vector3.ZERO,i*TAU/3.)
		g.rod(F.HARDWOOD,Vector3(.329,.016,0),Vector3(.211,1.289,0),.038,.026,IRON)
		g.rod(F.BRASS,Vector3(.329,.016,0),Vector3(.32,.096,0),.049,.046,OCHRE)
		g.rod(F.BRASS,Vector3(.276,.612,0),Vector3(.268,.689,0),.04,.04,OCHRE)
	g.local()
	g.rod(F.HARDWOOD,Vector3.UP*1.16,Vector3.UP*1.29,.195,.335,IRON,28)
	g.rod(F.BRASS,Vector3.UP*1.288,Vector3.UP*1.324,.353,.35,OCHRE,28)
	g.rod(F.HARDWOOD,Vector3.UP*1.315,Vector3.UP*1.437,.351,.327,IRON,28)
	g.rod(F.BRASS,Vector3.UP*1.421,Vector3.UP*1.449,.336,.341,OCHRE,28)
	g.flush()
	var cage:=K.new()
	var horizontal:=Basis(Vector3.RIGHT,PI*.5)
	cage.ring(Vector3.UP*.616,.279,.018,IRON,horizontal)
	cage.ring(Vector3.UP*1.445,.331,.013,F.GOLD,horizontal)
	for i in 6:
		cage.ring(Vector3.UP*1.437,.329,.009,IRON,Basis(Vector3.UP,i*PI/6.),14,0.,PI)
	for i in 21:
		var r:=.271*sqrt(i/21.)
		cage.oval(Vector3(cos(i*2.4)*r,1.475-r*.18,sin(i*2.4)*r),Vector3(.057,.048,.062),Color("2e211a").lightened(.032*(i%3)),Basis(Vector3.UP,i),7)
	for i in 39:
		var r:=(i%11)*.14
		cage.oval(Vector3(.267+r*.69+.25*sin(i),.009,.283+r*.6+.28*cos(i*25.)),Vector3(.017,.007,.012)*(.5+absf(cos(i*55.))),IRON,Basis(Vector3.UP,i),5)
	cage.attach(foot,"ColdIron",K.finish(.008,.24))
	K.shadow(foot,Vector3.UP*.013,Vector2(1.13,1.13))
	var embers:=K.new()
	for i in 14:
		var r:=.237*sqrt(i/14.)
		embers.oval(Vector3(cos(i*4.)*r,1.514-r*.18,sin(i*4.)*r),Vector3(.027,.014,.032),Color("ff7930"),Basis.IDENTITY,7)
	charcoal=embers.attach(foot,"Coals",K.finish(2.4))
	glow=OmniLight3D.new()
	charcoal.add_child(glow)
	glow.position=Vector3.UP*1.57
	glow.light_color=Color("ff7938")
	glow.omni_range=2.13

func reset() -> void:
	opened_once=false
	turn=0.
	out=false
	delay=.0

func open() -> void:
	if opened_once: return
	opened_once=true
	m.ledger.visit("south")
	m.sound(&"hinge",to_global(SOUTH),.67)
	if m.line=="" and m.ledger.data.n in [1,2]: m.say("能听见东边的织机声。",3.)
	delay=.78
	out=true

func update(s: String,dt: float,active: bool) -> void:
	var p:Vector3=m.to_local(m.player.global_position)
	var live:bool=m.exploring() or s in ["lifting","setting"]
	var door:bool=active and s not in ["title","history"]
	var closed:bool=door and m.ledger.data.n>0 and s!="collapse" and not opened_once
	var waiting:bool=closed
	if waiting and m.day.time>8.3:
		open()
		waiting=false
	if waiting and absf(p.x)<1.57 and (absf(p.z-SOUTH.z)<.99 or (p.z>SOUTH.z and p.z<6.61)):
		open()
		waiting=false
	if not door:
		out=false
		delay=0.
	if waiting:
		turn=0.
	elif out:
		delay=maxf(0.,delay-dt)
		turn=1.-delay/.78
		if delay==0.: out=false
	else:
		turn=1.
	var opened:=smoothstep(.0,1.,turn)
	for i in 2:
		var leaf:=wings[i]
		leaf.visible=door
		# Do not enable the final leaf over someone who approached from
		# behind while the door was swinging out into the colonnade.
		var clear:bool=turn<.92 or absf(p.x-leaf.position.x)>.415 or p.z<SOUTH.z-.42 or p.z>SOUTH.z+1.78
		leaf.collision_layer=4 if door and not out and (leaf.collision_layer==4 or clear) else 0
		leaf.rotation.y=(-1. if i==0 else 1.)*(.235+1.325*opened+.016*sin(PI*turn*3.))
		hinges[i].rotation.x=sin(14.*turn)*sin(PI*turn)*.42
	passage.visible=door and live
	passage.shadow_enabled=not m.game.economy
	passage.light_energy=(.29+3.54*opened+sin(turn*PI)*1.618)*(1.-.957*m.studio.shower.overcast)
	rack.collision_layer=4 if active else 0
	charcoal.visible=active
	if active:
		cover.sample(m.studio.scene_time,m.ledger.data.brazier,m.day.hooded,dt)
		glow.light_energy=(.655+.105*sin(m.studio.scene_time*19.)+.68*smoothstep(-5.,.0,m.studio.scene_time)*(1.-smoothstep(.22,1.79,m.studio.scene_time)))*(1.-.65*cover.turn)
	else: cover.active=false
