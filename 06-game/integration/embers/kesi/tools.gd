extends RefCounted
## Willow-leaf slit shuttles. Modelled in hand space, the left nose at x = 0.
## The wooden walls converge around a pierced spindle, never a painted slot.
const Stock = preload("res://integration/embers/kesi/joinery.gd")
const Frame = preload("res://integration/embers/kesi/frame.gd")
const NOSE := Vector3(.017,.0032,.003)
const EXIT := Vector3(.045,-.001,.012)
const PINCH := Vector3(.146,.006,.001)
const TILT := Vector3(.0,-.44,.071)
const LENGTH := .184
const LOBES := [
	# x, outside width, aperture, half-height, lift (mm)
	[.1,.32,.01,.36,2.37],[3.,1.82,.01,1.62,1.85],[9.,3.96,.01,2.68,1.36],
	[19.,7.31,.01,4.14,.73],[31.,10.44,.01,5.67,.23],[37.,11.98,.01,5.94,.12],
	[39.,12.34,3.46,6.04,.07],[44.,13.07,6.35,6.32,.032],[51.,13.96,8.31,6.62,.0],
	[72.,15.78,9.86,6.96,.0],[94.,16.31,10.36,7.21,.0],[110.,15.96,10.03,7.06,.0],
	[130.,14.57,8.96,6.85,.0],[139.,13.47,6.83,6.43,.027],[145.,12.37,3.17,6.18,.042],
	[147.,11.95,.01,6.07,.068],[154.,10.21,.01,5.51,.19],[164.,7.11,.01,4.13,.63],
	[174.,4.1,.01,2.7,1.07],[181.,1.93,.01,1.63,1.4],[184.,.31,.01,.48,1.87]]
var main: Node3D
var spindle: Node3D
var comb: Node3D
var spare: Array[Node3D] = []

static func _side(body: Stock, side: float, dye: Color) -> void:
	var profile := PackedVector2Array([
		Vector2(.0,-.59),Vector2(.032,-.89),Vector2(.104,-1.),Vector2(.747,-1.),
		Vector2(.924,-.793),Vector2(1.,-.231),Vector2(1.,.245),Vector2(.938,.809),
		Vector2(.81,.982),Vector2(.346,1.04),Vector2(.12,1.),Vector2(.025,.811),Vector2(0,.59)])
	for j in LOBES.size():
		var v: Array = LOBES[j]
		var a: Array = LOBES[maxi(j-1,0)]
		var b: Array = LOBES[mini(LOBES.size()-1,j+1)]
		for i in profile.size()+1:
			var uv := profile[i%profile.size()]
			var d := profile[(i+1)%profile.size()]-profile[posmod(i-1,profile.size())]
			var w := lerpf(v[2],v[1],uv.x)
			var t := Vector3(b[0]-a[0],(b[3]-a[3])*uv.y+b[4]-a[4],side*lerpf(b[2]-a[2],b[1]-a[1],uv.x))
			var across := Vector3(0.,d.y*v[3],side*d.x*(v[1]-v[2]))
			var n := across.cross(t).normalized()*-side
			var p := Vector3(v[0],v[3]*uv.y+v[4],w*side)*.001
			var c := dye.darkened(.25*(1.-smoothstep(.0,.26,uv.x)))*(.915+.09*uv.y)
			c.a = .47 if uv.y>.93 and uv.x>.77 else 1.
			body.point(p,n,c,Vector2(p.z+p.y*.34,p.x))
			if j>0 and i>0:
				var k := body.verts.size()-1
				var w0 := profile.size()+1
				if side>0:
					body.indices(k-1-w0,k-1,k,k-w0)
				else:
					body.indices(k-1-w0,k-w0,k,k-1)

func make(parent: Node3D, dye: Color, wood: Color, working := false) -> Node3D:
	var part := Stock.pivot(parent,"SilkShuttle" if working else "WaitingShuttle")
	var wall := Stock.new()
	var eyelets := Stock.new()
	var load_ := Stock.new()
	var guide := Stock.new()
	for side in [-1.,1.]:
		_side(wall,side,wood)
		var hole := Vector3(.0468,.0,.0116*side)
		eyelets.ring(hole,.0017,.00052,Stock.GLINT,Basis.IDENTITY,15)
		eyelets.rod(hole-Vector3.BACK*.0006,hole+Vector3.BACK*.0006,.0015,.0015,Stock.END,14)
		for x in [.039,.145]:
			var p := Vector3(x,.0,side*.0124)
			eyelets.peg(p,Vector3.BACK*side,.00169,Stock.BRONZE)
	var up := Basis(Vector3.RIGHT,-PI*.5)
	for x in [.028,.156]:
		eyelets.ring(Vector3(x,.00554,.0),.00314,.0006,Stock.BRONZE,up,18)
		eyelets.oval(Vector3(x,.00556,.0),Vector3(.0018,.00064,.0018),Stock.VERDIGRIS)
	for i in 3:
		var x := .021-.0031*i
		guide.cord([Vector3(x-.0017,.0046,-.0041),Vector3(x+.001,.005,0),Vector3(x-.0017,.0046,.0041)],.00061,Stock.SCARLET,5)
	# Iron skewer, removable bobbin, colour winding and the end leaving the eye.
	eyelets.rod(Vector3(.036,0,0),Vector3(.15,0,0),.00165,.00165,Stock.END,12)
	wall.rod(Vector3(.042,0,0),Vector3(.141,0,0),.00296,.00296,Stock.BAMBOO,13)
	load_.turned(Vector3.ZERO,Vector3.RIGHT,[[.049,.00291],[.054,.0049],[.065,.0071],[.09,.00774],[.116,.00729],[.127,.00556],[.132,.00291]],dye,24)
	var layers := 57 if working else 35
	for i in layers:
		var t := (i+.5)/layers
		var x := .054+.074*t
		var r := .00503+.00271*pow(sin(t*PI),.67)+.00016*cos(i*3.8)
		var c := dye.lightened(.057+.054*sin(i*3.6)) if i%4 else dye.darkened(.19)
		var spin := Basis(Vector3.UP,PI*.5)*Basis(Vector3.RIGHT,.076+.109*cos(i*.29))
		load_.ring(Vector3(x,0,0),r,.00052 if working else .00078,c,spin,13)
	guide.cord([Vector3(.077,.006,.004),Vector3(.047,.002,.009),EXIT,Vector3(.027,.001,.0089),NOSE],.0008,dye,5)
	wall.attach(part,"PearWood",Stock.coat())
	eyelets.attach(part,"TwoEyes",Stock.coat(Stock.Coat.BRASS))
	var bobbin := load_.attach(part,"WeftBobbin",Stock.coat(Stock.Coat.TWINE))
	guide.attach(part,"ToEye",Stock.coat(Stock.Coat.TWINE))
	if working:
		main = part
		spindle = bobbin
	else:
		spare.append(part)
	return part

func _reed_comb(parent: Node3D) -> void:
	comb = Stock.pivot(parent,"Beater",Vector3(.406,Frame.BED+.005,.503))
	comb.rotation.y = -.118
	var wood := Stock.new()
	var rake := Stock.new()
	wood.loft([Vector3(.003,-.171,.002),Vector3(.01,-.167,.004),Vector3(.0113,-.139,.0048),
		Vector3(.0121,-.088,.0049),Vector3(.0163,-.056,.0056),Vector3(.022,-.041,.0057),Vector3(.022,-.026,.005),
		Vector3(.0205,-.023,.0039)],Vector3.ZERO,Stock.BAMBOO,Stock.align_with(Vector3.BACK),0.,22)
	wood.stave(Vector3(0,0,-.025),Vector3(.045,.006,.008),Stock.PEAR,Vector3.BACK,.0012)
	for i in 13:
		var x := (i-6)*.00324
		wood.stave(Vector3(x,-.0006,-.0101),Vector3(.00223,.023,.0053),Stock.BAMBOO,Vector3.BACK,.00062)
		rake.cord([Vector3(x-.00056,-.0001,-.022),Vector3(x-.00054,.0002,-.003)],.00034,Stock.BRAID)
	for i in 3:
		rake.ring(Vector3(0,.005,-.134+i*.011),.0038,.00049,Stock.SCARLET,Basis(Vector3.RIGHT,PI/2),14)
	wood.attach(comb,"Bamboo",Stock.coat())
	rake.attach(comb,"Incised",Stock.coat(Stock.Coat.TWINE))

func kit(parent: Node3D) -> void:
	var loose := Stock.new()
	for i in 3:
		var c: Color = [Stock.BLUE,Color("d59128"),Color("80311b")][i]
		var t := make(parent,c,[Stock.ELM,Stock.PEAR,Stock.BAMBOO][i])
		t.position = Vector3(-.305+i*.048,Frame.BED+.0083,.178+i*.036)
		t.rotation.y = -PI*.5+.065*i-.088
		var tail := t.transform*NOSE
		var tuft := PackedVector3Array([tail])
		for j in 69:
			var a := TAU*j/14.
			var p := tail+Vector3(.011*sin(a+.38*i)+.004*cos(a*.44),0.,-.00212*j+.024*cos(a*.78))
			p.y = Frame.BED+.00187+.00049*sin(a)
			if p.z>Frame.FELL+.011:
				tuft.append(p)
		loose.cord(tuft,.00078,c,5)
	loose.attach(parent,"LooseColour",Stock.coat(Stock.Coat.TWINE))
	_reed_comb(parent)
	make(parent,Color("c32212"),Color("bd7942"),true)
