extends Node3D
## A tea service at the inner face of the western post. Sharing the blue
## and white bowl keeps the held piece identical to the one on the tray.
const K=preload("res://world/architecture/study.gd")
const Cup=preload("res://integration/doorway/teacup.gd")
const Offering=preload("res://integration/embers/offering.gd")
const PLACE:=Vector3(-2.715,.0,2.064)
const LIP:=.898
const BLUE:=Color("25456a")
const RIM:=Color("b5985c")
const WOOD:=Color("64321f")
const WARM:=Color("c6cdbd")
const BISQUE:=Color("a8b4a6")
var cup:MeshInstance3D
var table:StaticBody3D
var seat:=Vector3(.074,LIP,.213)

func build(_host:Node3D) -> void:
	name="TeaService"
	position=PLACE
	var base:=K.pivot(self,"Stand")
	base.rotation.y=PI*.5
	table=Offering.table(base,Vector3.ZERO,1.128,.52,.862,"TeaTable")
	table.set_meta("witness","tea")
	var tray:=K.new()
	var top:=Vector3(.0,.862,.0)
	tray.box(top+Vector3.UP*.011,Vector3(.456,.022,1.046),WOOD)
	tray.box(top+Vector3.UP*.025,Vector3(.421,.006,1.013),Color("38201a"))
	for side in [-1.,1.]:
		tray.box(top+Vector3(side*.217,.035,0),Vector3(.019,.044,1.046),WOOD)
		tray.box(top+Vector3(side*.215,.054,0),Vector3(.004,.004,1.046),RIM)
		tray.box(top+Vector3(0,.037,.516*side),Vector3(.43,.05,.019),WOOD)
		for r in [.418,.449]:
			tray.box(top+Vector3(.0,.029,r*side),Vector3(.378,.002,.005),RIM)
	var axis:=Basis(Vector3.RIGHT,PI*.5)
	var pivot:=Vector3(-.019,.89,-.133)
	for centre:Vector3 in [seat,Vector3(-.091,LIP,.318)]:
		var mat:=centre-Vector3.UP*.008
		tray.rod(mat,centre,.098,.102,Color("965d31"),40)
		for i in range(2,12): tray.ring(centre,.0081*i,.0011,Color("c49b5b"),axis,43)
	tray.attach(self,"LacquerAndRush",K.finish(.035))
	cup=Cup.porcelain(self)
	model()
	var other:=Cup.porcelain(self)
	other.position=Vector3(-.091,LIP+.063,.318)
	other.basis=Basis(Vector3.RIGHT,PI).scaled(Vector3.ONE*.816)
	other.material_override=cup.material_override
	var clay:=K.new()
	clay.loft([Vector3(.069,0,.069),Vector3(.072,.012,.072),Vector3(.1,.046,.1),
		Vector3(.11,.101,.11),Vector3(.097,.144,.097),Vector3(.067,.175,.067),
		Vector3(.058,.182,.058),Vector3(.065,.189,.065),Vector3(.062,.202,.062),
		Vector3(.018,.21,.018),Vector3(.001,.21,.001)],pivot,WARM,Basis.IDENTITY,.016,46)
	clay.oval(pivot+Vector3(0,.223,0),Vector3(.015,.016,.015),BLUE)
	var loop:=PackedVector3Array()
	for i in 24:
		var t:=i*PI/23.
		loop.append(pivot+Vector3(0,.104+.062*cos(t),-.083-.073*sin(t)))
	clay.cord(loop,.011,BISQUE,12)
	var lip:=pivot+Vector3(.135,.188,.108)
	for i in 12:
		var t:=i/12.
		var u:=(i+1)/12.
		var start:=pivot+Vector3(.062,.067,.052)
		var ctrl:=pivot+Vector3(.145,.082,.116)
		clay.rod(start.bezier_interpolate(ctrl,lip-Vector3.UP*.048,lip,t),start.bezier_interpolate(ctrl,lip-Vector3.UP*.048,lip,u),.029-.016*t,.03-.016*u,BISQUE,16)
	clay.rod(lip,lip+Vector3.UP*.003,.01,.01,BLUE,16)
	for row in [[.072,.013],[.109,.082],[.111,.093],[.098,.142],[.067,.189]]:
		clay.ring(pivot+Vector3.UP*row[1],row[0],.0028,BLUE,axis,52)
	clay.attach(self,"LiddedEwer",K.finish(.06,.052))
	K.shadow(self,pivot+Vector3.UP*.002,Vector2(.296,.288))

func model() -> void:
	cup.position=seat
	cup.rotation=Vector3.ZERO

func activate(on:bool) -> void:
	visible=on
	table.collision_layer=4 if on else 0
