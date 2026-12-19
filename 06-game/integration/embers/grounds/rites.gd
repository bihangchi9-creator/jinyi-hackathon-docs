extends Node3D
## A freestanding, two-sided shrine in the rear bay. A visual interpretation
## of the hall's ritual use, not an inventory of Dingling in 1644.
const F = preload("res://world/architecture/fabric.gd")
const K = preload("res://world/architecture/study.gd")
const VESSELS = preload("res://integration/embers/craft/Garniture.scn")
const HUB := Vector3(0.,0.,-3.787)
const DARK := Color("40231b")
const LAC := Color("69291c")
const WARM := Color("85422b")
const GOLD := Color("d7ad64")
const BRASS := Color("a77b41")
const PATINA := Color("5c5841")
const BLUE := Color("193c42")
const LEVEL := .98
var collision: StaticBody3D
var haze: MeshInstance3D
var bounce: OmniLight3D
var fittings := K.new()
var tablets := K.new()

func build() -> void:
	name = "HallOfOfferings"
	position = HUB
	scale = Vector3.ONE * .935
	var g := F.new(self)
	_table(g)
	_screen(g)
	_incense(Vector3(0.,LEVEL,.232))
	_vessels()
	g.flush()
	fittings.attach(self,"BurnishedEdges",K.finish(.068,.66))
	tablets.attach(self,"TabletFaces",K.finish(.039,.21))
	fittings = null
	tablets = null
	collision=K.hitbox(self,"Altar",Vector3(0,1.29,0),Vector3(2.245,2.58,.895))
	K.shadow(self,Vector3(0,.017,0),Vector2(3.33,1.62))
	bounce = OmniLight3D.new()
	bounce.name = "ReflectedSun"
	bounce.light_color = Color("ffd098")
	bounce.omni_range = 2.295
	bounce.omni_attenuation = 1.38
	bounce.light_specular = .71
	bounce.light_volumetric_fog_energy = .0
	bounce.position = Vector3(-.714,2.213,1.041)
	add_child(bounce)

func sample(past: bool, fire: float) -> void:
	collision.collision_layer = 4 if past else 0
	if not past: return
	bounce.light_energy = .61 * (1.-fire*.9)
	haze.visible = fire < .62

func _table(g: F) -> void:
	# Stepped foot, recessed waist and raised panel. Keep the depth of
	# the table visible from the aisle on either side and from behind.
	for r in [[.028,2.29,.056,.935,DARK],[.076,2.218,.042,.88,WARM],[.114,2.186,.041,.853,LAC],
			[.148,2.232,.034,.91,DARK],[.823,2.127,.124,.78,LAC],[.887,2.24,.036,.85,WARM],
			[.917,2.19,.032,.828,DARK],[.953,2.31,.054,.923,LAC]]:
		g.box(F.HARDWOOD,Vector3(0,r[0],0),Vector3(r[1],r[2],r[3]),r[4])
	g.box(F.BRASS,Vector3(0,.941,0),Vector3(2.316,.008,.93),BRASS)
	g.box(F.BRASS,Vector3(0,.088,0),Vector3(2.227,.007,.896),BRASS)
	for side: float in [-1.,1.]:
		var z := side*.343
		g.box(F.HARDWOOD,Vector3(0,.253,z),Vector3(2.,.067,.062),LAC)
		g.box(F.LACQUER,Vector3(0,.764,z),Vector3(2.,.03,.096),DARK)
		for dir: float in [-1.,1.]:
			var x := .986*dir
			g.box(F.HARDWOOD,Vector3(x,.508,z),Vector3(.112,.694,.098),LAC)
			g.box(F.HARDWOOD,Vector3(x,.21,z),Vector3(.14,.095,.126),DARK)
			g.box(F.BRASS,Vector3(x,.248,z),Vector3(.144,.019,.135),BRASS)
			g.beam(F.HARDWOOD,Vector3(x,.501,z),Vector3(x-.299*dir,.794,z),.066,.059,LAC)
			var scroll := PackedVector3Array()
			for i in 15:
				var a := i*PI/28.
				scroll.append(Vector3(x-dir*(.065+.268*(1.-cos(a))),.468+.266*sin(a),z+.032*side))
			fittings.cord(scroll,.0085,BRASS)
			g.box(F.HARDWOOD,Vector3(x,.694,0),Vector3(.074,.096,.68),DARK)
			g.box(F.HARDWOOD,Vector3(x,.276,0),Vector3(.064,.049,.68),DARK)
		for n in 11:
			var v := Vector3((n-5)*.177,.818,.394*side)
			fittings.box(v,Vector3(.054,.054,.006),BRASS,Basis(Vector3.BACK,PI/4.))
			fittings.box(v+Vector3(0,0,.004*side),Vector3(.038,.038,.006),BLUE,Basis(Vector3.BACK,PI/4.))
	# Mat hem on the front, carrying the same woven lozenge as the canopy.
	_silk(Vector3(0,.58,.476),.608,.812,.0075,5.,false)

func _screen(g: F) -> void:
	# The back is panelled, not a one-sided plane facing the player.
	g.box(F.HARDWOOD,Vector3(0,1.943,-.366),Vector3(2.055,1.943,.079),DARK)
	for n in [-1.,0.,1.]:
		g.box(F.LACQUER,Vector3(.659*n,1.948,-.365),Vector3(.59,1.684,.098),LAC)
		g.box(F.HARDWOOD,Vector3(.659*n,1.948,-.419),Vector3(.543,1.596,.018),DARK)
	for rail in [1.02,2.824]:
		g.box(F.HARDWOOD,Vector3(0,rail,-.371),Vector3(2.057,.082,.126),WARM)
	_silk(Vector3(0.,1.973,-.274),1.92,1.918,.028,15.,true)
	for signum: float in [-1.,1.]:
		var x := signum*1.022
		for z in [-.355,.086]:
			g.rod(F.HARDWOOD,Vector3(x,LEVEL,z),Vector3(x,2.899,z),.048,.043,LAC,16)
			for h in [1.018,1.097,2.62,2.77]:
				g.rod(F.BRASS,Vector3(x,h,z),Vector3(x,h+.026,z),.051,.051,BRASS,16)
		g.beam(F.HARDWOOD,Vector3(x,2.449,.09),Vector3(.789*signum,2.71,.09),.056,.043,DARK)
	_silk(Vector3(0.,2.678,.199),2.155,.344,.033,21.,false)
	for r in [[2.89,2.345,.094,.857,DARK],[2.949,2.394,.032,.902,WARM],
			[2.999,2.262,.075,.77,LAC],[3.054,2.372,.044,.884,DARK]]:
		g.box(F.HARDWOOD,Vector3(0,r[0],-.091),Vector3(r[1],r[2],r[3]),r[4])
	for h in [2.858,2.968,3.037]:
		g.box(F.BRASS,Vector3(0,h,-.091),Vector3(2.373,.011,.889),BRASS)
	for n in 17:
		g.box(F.LACQUER,Vector3((n-8)*.126,2.804,.091),Vector3(.071,.158,.159),WARM)
	# Leave the plaques uninscribed. No invented imperial titles.
	g.box(F.HARDWOOD,Vector3(0,1.087,-.102),Vector3(1.43,.214,.274),LAC)
	g.box(F.BRASS,Vector3(0,1.165,-.102),Vector3(1.456,.014,.29),BRASS)
	g.box(F.HARDWOOD,Vector3(0,1.202,-.102),Vector3(1.484,.052,.31),DARK)
	for n in [-1.,0.,1.]:
		var x: float = n*.461
		var h := 1.05 if n==0 else .899
		for row in [[.022,.373,.044,.211,LAC],[.071,.316,.058,.166,DARK],[.117,.355,.035,.191,WARM],[.144,.289,.019,.175,BRASS]]:
			g.box(F.HARDWOOD,Vector3(x,1.228+row[0],-.105),Vector3(row[1],row[2],row[3]),row[4])
		var base := Vector3(x,1.363,-.108)
		# One curved solid per layer. Do not overlap a cylinder cap and a
		# slab on one plane; at the morning angle that shimmers badly.
		for layer in [[.289,0.,DARK],[.254,.012,BRASS],[.231,.019,LAC],[.149,.026,GOLD],[.134,.033,DARK]]:
			_round_top(base,layer[0],h-.151,layer[1],layer[2])
		var crest:=base+Vector3(0,h-.151,.07)
		fittings.ring(crest,.098,.0035,BRASS,Basis.IDENTITY,18,0.,PI)
		for j in [-1.,1.]:
			fittings.box(base+Vector3(.098*j,(h-.151)*.5,.056),Vector3(.006,h-.151,.008),BRASS)
			fittings.ring(crest+Vector3(.023*j,.011,0.),.023,.0036,BRASS,Basis.IDENTITY,13,.0,PI)
			fittings.ring(base+Vector3(.036*j,.071,.07),.028,.0037,BRASS,Basis.IDENTITY,11,.16,PI-.32)
		fittings.ring(crest+Vector3(.0,.039,0.),.019,.0039,GOLD,Basis.IDENTITY,12,.0,PI)

func _round_top(base:Vector3,width:float,h:float,step:float,c:Color) -> void:
	var r:=width*.5
	var p:=base+Vector3.BACK*(.0315+step)
	var back:=Vector3.FORWARD*.035
	for i in 16:
		var a:=PI*i/16.
		var b:=PI*(i+1)/16.
		var x:=p+Vector3(r*cos(a),0.,0.)
		var y:=p+Vector3(r*cos(b),0.,0.)
		var high_x:=x+Vector3.UP*(h+r*sin(a))
		var high_y:=y+Vector3.UP*(h+r*sin(b))
		tablets.quad(y,x,high_x,high_y,c)
		tablets.quad(high_y,high_x,high_x+back,high_y+back,c)
	if is_zero_approx(step):
		tablets.box(base+Vector3.UP*(h*.5),Vector3(width,h,.06),c)

func _silk(p: Vector3, w: float, h: float, depth: float, folds: float, backing: bool) -> void:
	var cloth := K.new()
	var strips := ceili(folds*8.)
	for i in strips+1:
		var u:=float(i)/strips
		var a:=u*folds*TAU
		var z:=depth*(sin(a)+.22*cos(a*2.))
		var normal := Vector3(-depth*folds*TAU*(cos(a)-.44*sin(2.*a)),0,w).normalized()
		var low := .0 if backing else (.008*sin(a+.9)+.01*cos(3.*a/folds))
		for j in 2:
			cloth.point(p+Vector3((u-.5)*w,(.5-j)*h-low*j,z),normal,Color.WHITE,Vector2(u,j))
		if i>0: cloth.indices(i*2-2,i*2-1,i*2+1,i*2)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://integration/embers/grounds/damask.gdshader")
	mat.set_shader_parameter("extent",Vector2(w,h))
	mat.set_shader_parameter("panel",backing)
	cloth.attach(self,"WovenFrontal",mat)

func _vessels() -> void:
	var set_piece:=VESSELS.instantiate() as Node3D
	add_child(set_piece)
	var vessel:=set_piece.get_node("EngravedBronze") as MeshInstance3D
	var other:=vessel.duplicate() as MeshInstance3D
	set_piece.add_child(other)
	vessel.position=Vector3(-.863,LEVEL,-.011)
	other.position=Vector3(.863,LEVEL,-.011)
	other.rotation.y=1.65
	for part in ["Dish","Pears"]:
		var first:=set_piece.get_node(part) as MeshInstance3D
		var second:=first.duplicate() as MeshInstance3D
		set_piece.add_child(second)
		first.position=Vector3(.533,LEVEL,.249)
		second.position=Vector3(-.533,LEVEL,.249)
		first.rotation.y=.55
		second.rotation.y=-1.33
	for dir:float in [-1.,1.]:
		K.shadow(self,Vector3(dir*.533,LEVEL+.003,.249),Vector2(.477,.408))
		K.shadow(self,Vector3(dir*.863,LEVEL+.003,-.011),Vector2(.254,.245))

func _incense(p:Vector3) -> void:
	# Coiled lip, hollow ash bed, three short feet and paired bridge handles.
	var rows:=[]
	for pair in [[.001,.046],[.079,.045],[.127,.062],[.157,.092],[.163,.122],[.157,.153],
			[.133,.182],[.131,.195],[.158,.198],[.162,.205],[.157,.218],[.126,.218],[.123,.187],[.099,.163]]:
		rows.append(Vector3(pair[0],pair[1],pair[0]))
	fittings.loft(rows,p,PATINA,Basis.IDENTITY,.008,42)
	var flat := Basis(Vector3.RIGHT,PI*.5)
	for row in [[.151,.213,.007],[.162,.123,.004],[.159,.103,.003],[.142,.17,.003]]:
		fittings.ring(p+Vector3.UP*row[1],row[0],row[2],BRASS,flat,36)
	for i in 3:
		var off:=Vector3(sin(TAU*i/3),0,cos(TAU*i/3))
		fittings.rod(p+off*.108,p+off*.096+Vector3.UP*.079,.024,.032,PATINA,12)
		fittings.oval(p+off*.108+Vector3.UP*.011,Vector3(.031,.012,.03),BRASS)
	for d:float in [-1.,1.]:
		var base := p+Vector3(d*.137,.149,0.)
		var loop := PackedVector3Array()
		for offset in [Vector2(0.,0.),Vector2(.046,.024),Vector2(.063,.067),Vector2(.062,.118),Vector2(.046,.139),Vector2(.021,.132),Vector2(.011,.094),Vector2(.007,.057)]:
			loop.append(base+Vector3(d*offset.x,offset.y,0.))
		fittings.cord(loop,.012,BRASS,10)
		fittings.oval(base+Vector3(.044*d,.026,0.),Vector3(.02,.021,.021),BRASS)
	for i in 22:
		var a:=TAU*i/22.
		var local:=Vector3(.156*sin(a),.142,.156*cos(a))
		fittings.box(p+local,Vector3(.019,.019,.007),BRASS,Basis(Vector3.UP,a)*Basis(Vector3.BACK,PI*.25))
	fittings.rod(p+Vector3.UP*.165,p+Vector3.UP*.186,.119,.124,Color("877965"),32)
	for i in 3:
		var start := p+Vector3(.028*(i-1),.185,0.)
		var tip:=start+Vector3(.022*(i-1),.249-absf(i-1)*.051,-.022)
		fittings.rod(start,tip,.0036,.0034,Color("8d5b32"))
		fittings.rod(tip-Vector3.UP*.016,tip,.0038,.004,Color("bbb19f"))
		if i==1:
			var q:=QuadMesh.new()
			q.size=Vector2(.674,1.134)
			var mist:=ShaderMaterial.new()
			mist.shader=preload("res://integration/embers/grounds/incense.gdshader")
			q.material=mist
			haze=MeshInstance3D.new()
			haze.position=tip+Vector3.UP*q.size.y*.5
			haze.mesh=q
			haze.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			haze.extra_cull_margin=.23
			add_child(haze)
	K.shadow(self,p+Vector3.UP*.003,Vector2(.507,.481))
