extends Node3D
## Dust carried off the actual stone treads, not the continuous ramp that
## keeps the capsule steady. Two prints continue away, a worn heel turns back.
const K=preload("res://world/architecture/study.gd")
const TURN:=Vector3(2.31,-3.165,19.39)
const ASH:=preload("res://integration/embers/soot.gdshader")
var marks:=K.new()
var rng:=RandomNumberGenerator.new()
var film:=ShaderMaterial.new()

func _print_at(p:Vector3,yaw:float,index:int,path:int,strength:float) -> void:
	var side:=1. if index%2==0 else -1.
	var size:float=[.882,1.092,1.012][path]
	var rotation:=Basis(Vector3.UP,yaw+side*.092+rng.randf_range(-.059,.059))
	var u:=rotation.x*.082*size
	var v:=rotation.z*.157*size
	var q:=p+rotation.x*(side*.084+rng.randf_range(-.028,.028))
	var packed:=Color(rng.randf(),float(side>0.),clampf(strength*rng.randf_range(.81,1.),.0,1.),float(path==2))
	marks.quad(q-u+v,q+u+v,q+u-v,q-u-v,packed)

func build() -> void:
	rng.seed=76473
	var loose:=K.new()
	for path in 3:
		var retreat:=path==2
		var yaw:=0. if retreat else PI
		var x:=1.51+.681*path
		# Change stride at the head of the flight.
		for i in 7:
			var z:=7.988+i*.456
			var lane:float=[-.69,.751,.139][path]
			var u:=smoothstep(7.32,11.13,z)
			_print_at(Vector3(lerpf(lane,x,u),.008,z),yaw+(1.-u)*.72,i,path,.72)
		for i in 16:
			var spread:=x+.072*sin(i*.451+path)
			_print_at(Vector3(spread,.006-i*.2,11.187+i*.4),yaw,i,path,.838-.29*absf(sin(i*.288)))
		for i in 12 if not retreat else 6:
			var f:=.436*i
			var dx:=(-.141 if path==0 else .168)*pow(f,1.34)
			if retreat: dx=.307*smoothstep(.49,2.74,f)
			var pos:=Vector3(x+dx,-3.178+.00038*path,17.716+f)
			var turn:=yaw+(.18 if path!=0 else -.2)
			if retreat: turn=.1+.938*smoothstep(1.1,2.38,f)
			_print_at(pos,turn,i,path,.996 if retreat else .95-.462*smoothstep(2.,5.,f))
	_print_at(Vector3(2.861,-3.177,20.116),-1.64,6,2,.97)
	_print_at(Vector3(2.588,-3.177,19.952),-2.58,7,2,.77)
	film.shader=ASH
	var track:=marks.attach(self,"ReturningHeel",film)
	track.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marks=null
	# Stains scatter toward the apron, with a snapped silk thread snagged
	# where a boot pivoted. Their positions are independent of view angle.
	for i in 153:
		var f:=rng.randf()
		var at:=Vector3(2.712+f*1.4+rng.randf_range(-.314,.25),-3.179,19.223+.73*absf(sin(4.53*f))+rng.randf_range(-.19,.21))
		var span:=rng.randf_range(.003,.021)
		if absf(at.x-3.68)<.165: continue
		loose.box(at,Vector3(span,.006,span*1.3),Color("55392a").darkened(f*.59),Basis(Vector3.UP,7.*f))
	loose.attach(self,"Dusting",K.finish(.024))
	var fibre:=K.new()
	for j in 3:
		var last:=Vector3(2.698,-3.174,19.993)+Vector3.RIGHT*.008*j
		for i in 21:
			var f:=float(i)/20.
			var pt:=Vector3(2.698+.171*f+.043*sin(f*5.7)+.009*j,-3.173+.006*pow(absf(sin(f*9.45+j*.43)),2.),19.993-.205*f+.027*sin(f*7.1))
			if last.distance_squared_to(pt)>.0000001: fibre.rod(last,pt,.002,.00193,Color("ede2ca"),5,false)
			last=pt
	fibre.attach(self,"ThreeEnds",K.finish(.55))
	hide()

func update(state:String) -> void:
	visible=state in ["day","print","book","trace","truth","bearing","thread","beam"]
