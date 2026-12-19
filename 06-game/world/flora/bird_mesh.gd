extends RefCounted
## Reusable, metre-scale silhouettes. UV.x marks the skeletal region, independent
## of the pigment in vertex colour. All geometry faces -Z in its resting pose.
const Kit = preload("res://world/mesh_kit.gd")
const BODY := 0
const HEAD := 1
const WING := 2
const TARSUS := 3
const TAIL := 4
var _mesh := Kit.new()
var _swift := false

func build(material: ShaderMaterial, swallow: bool) -> ArrayMesh:
	_swift = swallow
	var cap := Color("18232d") if swallow else Color("202b35")
	var throat := Color("b36744") if swallow else Color("293944")
	var belly := Color("e1d8c0")
	_oval(Vector3.ZERO, Vector3(.054,.059,.115), cap, BODY)
	_oval(Vector3(0,-.022,.001), Vector3(.058,.047,.098), belly, BODY)
	_oval(Vector3(0,.014,-.057), Vector3(.046,.054,.059), cap, BODY)
	_oval(Vector3(0,.051,-.084), Vector3(.048,.048,.054), cap, HEAD)
	_oval(Vector3(0,.031,-.108), Vector3(.036,.030,.036), throat, HEAD)
	_rod(Vector3(0,.057,-.118), Vector3(0,.052,-.175), .013, .001, Color("161b20"), HEAD)
	for sign_x in [-1.,1.]:
		var eye := Vector3(sign_x*.041,.061,-.108)
		_oval(eye, Vector3(.006,.008,.008), Color("ad9062"), HEAD, 6, 4)
		_oval(eye+Vector3(sign_x*.002,0,-.002), Vector3(.006,.007,.007), Color("101418"), HEAD, 6, 4)
		_leg(sign_x)
		_wing(sign_x)
	_tail()
	return _mesh.mesh(material)

func _oval(p: Vector3, radii: Vector3, tint: Color, part: int, sides := 12, levels := 8) -> void:
	for j in levels+1:
		var angle := (float(j)/levels-.5)*PI
		for k in sides+1:
			var turn := TAU*k/sides
			var r := Vector3(cos(turn)*cos(angle),sin(angle),sin(turn)*cos(angle))
			var i := _mesh.verts.size()
			_mesh.point(p+r*radii,(r/radii).normalized(),tint*(.89+r.y*.105),Vector2(part,0))
			if j < levels and k < sides:
				_mesh.indices(i,i+sides+1,i+sides+2,i+1)

func _rod(p: Vector3, q: Vector3, start_width: float, end_width: float, tint: Color, part: int) -> void:
	var index := _mesh.verts.size()
	_mesh.rod(p,q,start_width,end_width,tint,5,false)
	for i in range(index,_mesh.verts.size()):
		_mesh.tex[i] = Vector2(part,0)

func _leg(side: float) -> void:
	var hip := Vector3(.021*side,-.035,.004)
	var heel := Vector3(.026*side,-.092,.04)
	var ankle := Vector3(.024*side,-.125,.005)
	var tone := Color("463e36")
	_rod(hip,heel,.012,.004,tone,TARSUS)
	_rod(heel,ankle,.004,.003,tone,TARSUS)
	for dx in [-.016,0.,.016]:
		_rod(ankle,ankle+Vector3(dx,0.,-.037),.003,.0008,tone,TARSUS)
	_rod(ankle,ankle+Vector3(.007*side,.001,.02),.003,.0008,tone,TARSUS)

func _wing(side: float) -> void:
	# Short arm coverts, secondaries, then the distinct hand primaries.
	var slate := Color("354557")
	var band := slate if _swift else Color("ede8d1")
	for j in 9:
		var t := float(j)/8.
		var p := Vector3((.034+t*.17)*side,.022+sin(t*PI)*.013,-.046+sin(t*PI)*.025)
		var q := Vector3(side*(.061+t*.18),.006,.085-.037*t)
		_feather(p,q,.024 if not _swift else .021,slate,Color("5a6b74"),WING)
		_feather(p+Vector3.UP*.003,p.lerp(q,.65)+Vector3.UP*.009,.023,band,band.darkened(.08),WING)
	for j in 8:
		var t := float(j)/7.
		var p := Vector3(side*(.168+.041*t),.017,-.024-.014*t)
		var q := Vector3(side*(.225+.118*t),.00,.081-.095*t)
		q.z += (t*t)*(.097 if _swift else .045)
		q.x += side*(.037 if _swift else .011)*sin(t*PI)
		if _swift:
			q.x += .043*side*pow(t,2.)
		var dark := Color("263449").lerp(Color("415775"),t)
		_feather(p,q,.022 if not _swift else .016,dark,Color("152434"),WING)
		_feather(p+Vector3.UP*.004,p.lerp(q,.56)+Vector3.UP*.013,.022,Color("304958"),slate,WING)
	_feather(Vector3(side*.048,.026,-.033),Vector3(side*.222,.018,-.05),.032,slate,slate,WING)

func _tail() -> void:
	for j in range(-4,5):
		var t := float(j)/4.
		var length_z := (.19+.126*pow(absf(t),3.)) if _swift else (.302-.093*t*t)
		var p := Vector3(.019*t,.012,.065)
		var q := Vector3((.075 if _swift else .053)*t,.016-.009*t*t,length_z)
		_feather(p,q,.012 if _swift else .016,Color("2e4656"),Color("172c38"),TAIL)

func _feather(a: Vector3, b: Vector3, width: float, root: Color, tip: Color, part: int) -> void:
	var d := b-a
	var cross := d.cross(Vector3.UP).normalized()
	var first := _mesh.verts.size()
	for j in 5:
		var t := float(j)*.25
		var p := a+d*t+Vector3.UP*(.008*sin(t*PI))
		var half_width := width * (.04+pow(maxf(0.,sin(t*PI)),.43))
		for k in range(-1,2):
			var hinge := p+cross*half_width*k
			var tone := root.lerp(tip,t)
			if k == 0:
				hinge.y += half_width*.20
				tone = tone.lightened(.034)
			_mesh.point(hinge,(Vector3.UP+cross*.38*k).normalized(),tone,Vector2(part,t))
			if j < 4 and k < 1:
				var idx := first+j*3+k+1
				_mesh.indices(idx,idx+1,idx+4,idx+3)
