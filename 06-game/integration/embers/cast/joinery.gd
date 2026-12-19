extends RefCounted
## Repairing a section of the lattice. The pegs and the impact face of the
## head share the same point, measured from the carpenter's original mark.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const GRAIN := Color("825439")
const CUT := Color("c59864")
const BRONZE := Color("8b7150")
const HEEL := Vector3(-.12,1.169,.414)
const GRIP := Vector3(.0,-.031,-.08)
const GRASP := Basis(Vector3.FORWARD,Vector3.LEFT,Vector3.UP)
const SQUARE := -1.489
const HIT := HEEL+GRASP*(GRIP+Vector3(-.216,.0,-.077))
var mallet: Node3D
var pin: Node3D
var tap := .0
var foot: Node3D

func build(s: Node3D) -> void:
	var a: Node3D=s.worker
	mallet=K.pivot(a.right,"Mallet",GRIP)
	var head:=F.new(mallet)
	head.rod(F.HARDWOOD,Vector3(.093,.0,.0),Vector3(-.272,.0,.0),.017,.014,Color("734429"),18)
	head.box(F.HARDWOOD,Vector3(-.216,.0,.0),Vector3(.085,.074,.154),Color("643b29"))
	for end in [-1.,1.]:
		head.box(F.BRASS,Vector3(-.216,.0,end*.056),Vector3(.088,.077,.013),BRONZE)
		head.box(F.HARDWOOD,Vector3(-.216,.0,end*.076),Vector3(.083,.073,.002),Color("a16d3d"))
	head.flush()
	var level := HIT.y*a.scale.x
	foot=K.pivot(s.room,"LatticeRepair",s.WORKER+Basis(Vector3.UP,SQUARE)*Vector3(HIT.x,.0,HIT.z)*a.scale.x)
	foot.rotation.y=SQUARE
	# Use the right edge of the original EastTable, clear of its brass rule,
	# the broken timber and the carpenter's path through the room.
	var wood:=F.new(foot)
	var y:=level-.013
	wood.box(F.HARDWOOD,Vector3(.296,(.89+y)*.5,.0),Vector3(.718,y-.89,.078),CUT)
	for x in [.0,.141,.282,.423,.564]:
		wood.box(F.HARDWOOD,Vector3(x,.926,.0),Vector3(.032,.037,.267),Color("ad7a4b"))
		wood.box(F.HARDWOOD,Vector3(x,.926,.1335),Vector3(.031,.036,.001),CUT)
		wood.box(F.HARDWOOD,Vector3(x,y,.0),Vector3(.038,.0018,.038),Color("7f512f"))
		if x!=.0: wood.rod(F.HARDWOOD,Vector3(x,y-.004,.0),Vector3(x,y+.002,.0),.01,.01,CUT)
	for z in [-.107,.107]:
		wood.box(F.HARDWOOD,Vector3(.295,.914,z),Vector3(.708,.048,.039),GRAIN)
	for i in 18:
		var p:=Vector3(.361+.074*sin(i*36.),.896,-.157+.023*cos(i*45.))
		wood.box(F.HARDWOOD,p,Vector3(.005,.003,.026+.012*cos(i)),CUT.darkened(.13*sin(i)),Basis(Vector3.UP,i*.91)*Basis(Vector3.RIGHT,sin(i)*.22))
	wood.flush()
	pin=K.pivot(foot,"Tenon")
	var dowel:=F.new(pin)
	dowel.rod(F.HARDWOOD,Vector3.DOWN*.037,Vector3.ZERO,.012,.012,CUT,20)
	dowel.flush()

func work(a: Node3D,t: float,attention: float) -> void:
	a.rotation.y=SQUARE
	var beat:=fposmod(t,2.73)
	tap=sin(PI*clampf(beat/.46,.0,1.)) if beat<.5 else sin(PI*clampf((beat-.57)/.47,.0,1.))
	var heft:=tap*tap*(3.-2.*tap)*(1.-attention)
	a.head.rotation.x+=.32-.068*heft
	a.body.rotation.x=.181-.096*heft-.13*attention
	# Index and thumb close diagonally over the shaft. The wrist follows
	# the forearm; the bottom face, rather than the wrist, hits the pin.
	var axis:=Basis(Vector3.RIGHT,-.723*heft)*GRASP
	var grip:=HEEL+Vector3(-.018,.228,-.046)*heft+axis*GRIP
	var palm:=Basis(Vector3.RIGHT,-.694+.129*heft)*axis
	a.reach(grip-palm*GRIP,.93,4.)
	a.right.basis=palm
	mallet.basis=palm.inverse()*axis
	a.right.pose(1.,.858,4.)
	pin.position.y=HIT.y*a.scale.x+.007*heft
