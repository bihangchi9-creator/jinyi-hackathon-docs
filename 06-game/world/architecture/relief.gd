extends RefCounted
## Low relief cut into the sloping centre block. Figures are an original cloud-and-crane motif.
const F = preload("res://world/architecture/fabric.gd")
const Kit = preload("res://world/mesh_kit.gd")
const SLATE := Color("686359")
const POLISH := Color("92856e")
const EDGE := Color("beb29a")
var base: Vector3
var basis: Basis
var mesh: Kit

func carve(g: F,p: Vector3,slope: Basis) -> void:
	base = g.at(p)
	basis = g.frame * slope
	mesh = g.detail[F.STONE]
	g.box(F.STONE,p-slope.y*.086,Vector3(2.1,.172,7.14),SLATE,slope)
	for side in [-1.0,1.0]:
		g.box(F.STONE,p+Vector3(side*1.061,-.016,0),Vector3(.125,.142,7.137),F.GREY,slope)
		g.box(F.STONE,p+Vector3(side*.948,.012,0),Vector3(.026,.03,7.115),POLISH,slope)
		for j in 9:
			var pos := Vector2(side*.79,j*.758-3.02)
			_curl(pos,.096,.025,side,1.25+j*.69)
			_curl(pos+Vector2(-side*.13,.112),.059,.02,-side,.72)
			_curl(pos+Vector2(.0,.269),.066,.021,side,2.7)
	for j in 9:
		var x := -.53+.523*(j%3)
		var z := -.32 + .31*floorf(j/3.)
		_curl(Vector2(x,z),.112,.025,1.0,2.72)
		_curl(Vector2(x+.149,z-.051),.092,.025,-1.0,1.19)
		_curl(Vector2(x-.174,z+.047),.063,.019,-1.0,-1.02)
	for side in [-1.0,1.0]:
		_crane(Vector2(0,1.75*side),side)
		for j in 4:
			var pos := Vector2(-.514+j*.339,side*3.098)
			_curl(pos,.115,.029,side,.18)
			_curl(pos+Vector2(.11,.19*side),.076,.021,-side,1.64)

func _curl(p: Vector2,r: float,thickness: float,sign_x: float,offset: float) -> void:
	var path := PackedVector2Array()
	for i in 14:
		var t := i/13.0
		var angle := offset+TAU*t*1.28
		path.append(p+Vector2(sign_x*cos(angle),sin(angle))*lerpf(.173,1.1,t)*r)
	_stroke(path,thickness,.86,POLISH)

func _crane(p: Vector2,side: float) -> void:
	# Elongated neck, folded tail and overlapping primary feathers.
	var path := PackedVector2Array([Vector2(.29,-.86),Vector2(.041,-.93),Vector2(-.159,-.83),Vector2(-.22,-.675),Vector2(-.158,-.51),Vector2(.038,-.33),Vector2(.08,-.235),Vector2(.038,-.11),Vector2(0,.02)])
	_stroke(_curve(p,side,path),.067,.85,POLISH)
	_stroke(_curve(p,side,[Vector2(.062,-.91),Vector2(.239,-.887),Vector2(.484,-.798)]),.034,1.0,EDGE)
	_stroke(_curve(p,side,[Vector2(-.08,-.886),Vector2(.037,-.918),Vector2(.125,-.901)]),.087,.87,POLISH)
	_stroke(_curve(p,side,[Vector2(-.004,-.241),Vector2(.003,-.083),Vector2(-.027,.208),Vector2(.0,.356)]),.164,.446,POLISH)
	for s in [-1.0,1.0]:
		for j in 9:
			var u := j/8.0
			var d := .6+.12*sin(PI*u)
			var offset := .102 if s<0 else -.06
			var wing := [Vector2(.033*s,-.114+u*.318),Vector2((.291-u*.112)*s,-.272+u*.672+offset),Vector2((.468-u*.146)*s,-.425+u*1.054+offset),Vector2(d*(1.0-.40*u)*s,-.603+u*1.372+offset)]
			_stroke(_curve(p,side,wing),.071-.023*u,.67,POLISH.lerp(EDGE,.46*u))
		for j in 3:
			var t := j/2.
			var tail := [Vector2(.047*s,.188),Vector2(.074*t*s,.398),Vector2(.084*s*t,.658),Vector2(s*(.081+.144*t),.793+.282*t)]
			_stroke(_curve(p,side,tail),.045,.71,POLISH)

func _curve(p: Vector2,side: float,control: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for j in range(control.size()-1):
		var a: Vector2 = control[maxi(0,j-1)]
		var b: Vector2 = control[j]
		var c: Vector2 = control[j+1]
		var d: Vector2 = control[mini(control.size()-1,j+2)]
		for k in 4:
			points.append(p+b.cubic_interpolate(c,a,d,k*.25)*side)
	points.append(p+control.back()*side)
	return points

func _stroke(path: PackedVector2Array,thickness: float,lift: float,color: Color) -> void:
	var steps := 5
	for i in path.size():
		var tangent := (path[mini(path.size()-1,i+1)]-path[maxi(0,i-1)]).normalized()
		var lateral := basis*Vector3(tangent.y,0,-tangent.x)
		var p := base+basis*Vector3(path[i].x,.002,path[i].y)
		var width := thickness*(.023+.977*pow(maxf(0.0,sin(PI*i/(path.size()-1))),.41))
		for j in steps:
			var angle := PI*j/(steps-1)
			var normal := lateral*cos(angle)+basis.y*sin(angle)
			var v := p+lateral*(width*cos(angle))+basis.y*(width*lift*sin(angle))
			var a := mesh.verts.size()
			mesh.point(v,normal,color.darkened(.39*(1.0-sin(angle))),Vector2.ZERO)
			if i<path.size()-1 and j<steps-1:
				mesh.indices(a,a+1,a+1+steps,a+steps)
