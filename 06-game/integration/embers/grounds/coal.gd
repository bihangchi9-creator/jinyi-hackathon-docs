extends Node3D
## Copper spark guard. The brass ribs stay hinged to the same stand.
## Leaves and small brands show the wind even if the grate is closed.
const K=preload("res://world/architecture/study.gd")
const Fit=preload("res://integration/embers/grounds/furnish.gd")
const IRON=Color("45312b")
const GOLD=Color("b98951")
var hinge:Node3D
var rim:Node3D
var mesh:=ShaderMaterial.new()
var flag:ShaderMaterial
var gust:Array[Node3D]=[]
var embers:Array[Node3D]=[]
var turn:=0.
var active:=false
var last:=-50.

func assemble() -> void:
	hinge=K.pivot(self,"Hinge",Vector3(-.37,1.457,.0))
	rim=K.pivot(hinge,"Hood",Vector3(.37,0.,0.))
	var arch:=K.new()
	var guard:=K.new()
	var horiz:=Basis(Vector3.RIGHT,PI/2.)
	arch.ring(Vector3.ZERO,.371,.018,GOLD,horiz,48)
	arch.ring(Vector3.UP*.039,.368,.011,IRON,horiz,48)
	arch.rod(Vector3(-.368,0.,-.062),Vector3(-.368,0.,.062),.026,.026,IRON)
	arch.ring(Vector3(.385,.035,.0),.055,.008,GOLD,horiz)
	for i in 6:
		arch.ring(Vector3.ZERO,.371,.008,GOLD if i%2==0 else IRON,Basis(Vector3.UP,i*PI/6.),24,.0,PI)
	arch.rod(Vector3.UP*.35,Vector3.UP*.4,.05,.039,GOLD)
	arch.oval(Vector3.UP*.412,Vector3(.035,.046,.035),IRON)
	arch.attach(rim,"Band",K.finish(.053,.47))
	var profile:=[]
	for i in 16:
		var a:=float(i)*1.563/15.
		profile.append(Vector3(cos(a),sin(a),cos(a))*.367)
	guard.loft(profile,Vector3.ZERO,Color.WHITE,Basis.IDENTITY,.0,80)
	mesh.shader=preload("res://integration/embers/grounds/hood.gdshader")
	guard.attach(rim,"FineMesh",mesh)
	var sash:=Fit.sash(self,Vector3(.331,1.311,.027),Vector2(.097,.896),Color("b0321d"),.35,.611)
	flag=sash.get_active_material(0)
	var clasp:=K.new()
	clasp.ring(Vector3(.33,1.29,.025),.041,.008,GOLD)
	clasp.attach(self,"Charm",K.finish(.08,.31))
	var leaf:=K.new()
	var grass:=Color("b97b29")
	for s in [-1.,1.]:
		var edge:=Vector3(.032*s,.012,.017)
		leaf.quad(Vector3(.0,.0,.089),edge,Vector3(.009*s,.009,-.046),Vector3(.0,.0,-.083),grass.lightened(.056*s))
	leaf.rod(Vector3(.0,.0,-.103),Vector3(.0,.0,.066),.003,.0008,Color("634227"),4)
	var flake:=K.new()
	flake.oval(Vector3.ZERO,Vector3(.007,.012,.005),Color("fa6729"),Basis.IDENTITY,5)
	var leaf_mat:=K.finish(.076)
	var coal_mat:=K.finish(4.15)
	for i in 11:
		var twig:=leaf.attach(self,"Poplar",leaf_mat)
		twig.scale*=.584+.244*sin(i)
		gust.append(twig)
	for i in 18:
		var c:=flake.attach(self,"Cinder",coal_mat)
		c.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		embers.append(c)

func sample(t:float,covered:bool,received:bool,dt:float) -> void:
	if not active: turn=float(covered)
	active=true
	turn=move_toward(turn,float(covered),dt*1.68)
	hinge.rotation.z=1.952*(1.-smoothstep(.0,1.,turn))+.069*sin(turn*PI*6.)*turn
	var wind:=smoothstep(-12.,.17,t)*(1.-smoothstep(1.22,9.,t))
	flag.set_shader_parameter("gust",.61+.94*wind)
	var blocked:=received and t>=.0
	mesh.set_shader_parameter("heated",turn*(.114+.042*cos(t*9.)+wind*.19+.33*float(blocked)*(1.-smoothstep(.03,1.41,t))))
	for i in gust.size():
		var k:=gust[i]
		var u:=(t+4.7-float(i)*.416)/5.3
		k.visible=u>.0 and u<1.
		if not k.visible: continue
		var spin:=float(i)*7.2+u*18.
		var h:=(1.-u)*(.1+absf(sin(i))+.337*sin(spin))
		k.position=Vector3(-1.53+u*6.38+.38*cos(spin),.027+h+1.36*sin(u*PI),-1.09+3.62*u+.39*sin(spin*.7))
		k.rotation=Vector3(2.76*sin(spin),u*9.,cos(spin)*1.92)
	for i in embers.size():
		var k:=embers[i]
		var u:=(t+.461-float(i)*.072)*.493
		k.visible=u>=0. and u<1.
		if not k.visible: continue
		var v:=u*5.1+i*6.81
		var drift:=Vector3(.136*cos(v)+u*(1.91+.856*sin(i)),.79*sin(u*3.69)+u*.186,.171*sin(v)+u*1.87)
		if blocked or covered and t<0.:
			drift=drift.limit_length(.253)*(1.-smoothstep(.163,.69,u))
		k.position=Vector3.UP*1.506+drift
		k.rotation=Vector3(.2,v,-.92-u)
		k.scale=Vector3.ONE*(1.-smoothstep(.36,1.,u))
