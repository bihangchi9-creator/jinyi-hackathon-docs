extends Node3D
## When a player has already safeguarded the lattice in an earlier
## morning, a splinter breaks off the burning roof above the weaver.
## Everything here follows incident seconds, including the rebound.
const K=preload("res://world/architecture/study.gd")
const Fire=preload("res://integration/embers/hearth.gd")
const IMPACT:=5.328
const ORIGIN:=Vector3(-3.57,5.52,.68)
const END:=Vector3(-4.433,.045,-.477)
var brand:=Node3D.new()
var edge:=K.finish(.4)
var torch:=Fire.new()
var floor_fire:=Fire.new()
var splinters:Array[Node3D]=[]
var mark:Node3D

func build() -> void:
	hide()
	add_child(brand)
	var wood:=K.new()
	var lines:=K.new()
	var rng:=RandomNumberGenerator.new()
	rng.seed=619
	wood.box(Vector3.ZERO,Vector3(.424,.054,.077),Color("311d17"))
	for i in 8:
		var p:=Vector3(.17,rng.randf_range(-.015,.016),rng.randf_range(-.033,.032))
		var tip:=p-Vector3(rng.randf_range(.239,.441),rng.randf_range(-.012,.008),rng.randf_range(-.026,.021))
		wood.rod(p,tip,.013,.002,Color("3b2418").darkened(rng.randf()*.66),5)
		var q:=Vector3(.0,.02,.0)
		lines.rod(p+q,tip+q,.003,.0007,Color("fe621e").lerp(Color("feac5b"),rng.randf()),5)
	wood.attach(brand,"Lath",K.finish(.037))
	lines.attach(brand,"Edge",edge)
	brand.add_child(torch)
	torch.build(.667,.363,.731)
	mark=K.shadow(self,Vector3(END.x,.012,END.z),Vector2(1.17,.77))
	add_child(floor_fire)
	floor_fire.position=Vector3(END.x+.024,.0,END.z-.036)
	floor_fire.build(1.78,1.17,1.527,true)
	var spark:=K.new()
	spark.rod(Vector3.ZERO,Vector3(.023,.01,.012),.011,.004,Color("ff7632"),5)
	for i in 18: splinters.append(spark.attach(self,"Kindling",edge))

func sample(t:float,needed:bool,heat:float,air:=.0) -> void:
	visible=needed and t>=3.72
	if not visible: return
	var x:=clampf((t-4.228)/1.1,0.,1.)
	var lift:=maxf(0.,t-IMPACT)
	var bounce:=sin(PI*clampf(lift/.398,0.,1.))
	brand.position=ORIGIN.lerp(END,x)
	brand.position.y=lerpf(ORIGIN.y,END.y,x*x)+bounce*.171
	brand.rotation=Vector3(1.49*x-.066*bounce,-.33-3.14*x+.057*bounce,sin(6.283*x)*.714+bounce*.231)
	mark.visible=x>.979
	var burn:=smoothstep(3.72,4.12,t)*(1.-smoothstep(5.53,6.17,t))
	torch.sample(t,burn,3.72,air)
	floor_fire.sample(t,heat,IMPACT,air)
	edge.set_shader_parameter("glow",2.27*maxf(burn,heat)*(.96+.16*sin(t*17.)))
	for i in splinters.size():
		var a:=i*13.74
		var u:=clampf(lift/(.479+fmod(i*4.96,.68)),.0,1.)
		var p:=END+Vector3.RIGHT.rotated(Vector3.UP,a)*u*(.17+.43*absf(sin(i*.71)))
		p.y=.033+sin(PI*u)*(.16+.134*sin(i))
		splinters[i].position=p
		splinters[i].rotation=Vector3(5.*u,i*1.25+a*u,a)
		splinters[i].visible=t>IMPACT and u<1.
