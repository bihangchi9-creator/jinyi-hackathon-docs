extends StaticBody3D
## An open hill pavilion. Two bays look towards the western hall and the southern water.
const F = preload("res://world/architecture/fabric.gd")
const Kit = preload("res://world/mesh_kit.gd")
const Wood = preload("res://world/architecture/joinery.gd")
const OPENING := -PI/9.
const SIDE := PI/3.
const APOTHEM := .8660254
const POSTS := 2.61
const RADIUS := 3.87
const PLATFORM := .15
const EAVE := 3.53
const TILE := Color("597271")
const RIDGE := Color("42544f")
const CHERRY := Color("6d3527")
const SEAL := Color("bb8d45")
const MORTAR := Color("9c978a")

func _ready() -> void:
	var g := F.new(self)
	_platform(g)
	for j in 6:
		g.local(Vector3.ZERO,OPENING+j*SIDE)
		_bay(g)
		_roof(g)
		if j == 2:
			_bench(g)
	g.local()
	_crown(g)
	g.flush()

func _platform(g: F) -> void:
	# The bevel doubles as a walkable ramp. The top and the visible stone share one hull.
	var ring := PackedVector3Array()
	var stone: Kit = g.parts[F.STONE]
	var paving: Kit = g.parts[F.PAVING]
	for j in 6:
		g.local(Vector3.ZERO,OPENING+j*SIDE)
		var edge := Vector3(.5,0,APOTHEM)
		var slope := edge*3.49+Vector3.UP*.017
		var top := edge*3.12+Vector3.UP*PLATFORM
		var bottom := edge*3.49-Vector3.UP*.23
		ring.append(g.at(bottom))
		ring.append(g.at(slope))
		ring.append(g.at(top))
		var reflect_x := Vector3(-1,1,1)
		stone.quad(g.at(bottom*reflect_x),g.at(bottom),g.at(slope),g.at(slope*reflect_x),F.GREY)
		stone.quad(g.at(slope*reflect_x),g.at(slope),g.at(top),g.at(top*reflect_x),MORTAR)
		var k := paving.verts.size()
		paving.point(g.at(top*reflect_x),Vector3.UP,F.PAVERS,Vector2.ZERO)
		paving.point(g.at(top),Vector3.UP,F.PAVERS,Vector2.RIGHT)
		paving.point(Vector3.UP*PLATFORM,Vector3.UP,F.PAVERS,Vector2.UP)
		paving.faces.append_array(PackedInt32Array([k,k+2,k+1]))
		g.box(F.STONE,Vector3(0,.133,3.043*APOTHEM),Vector3(3.05,.044,.127),MORTAR)
	var deck := ConvexPolygonShape3D.new()
	deck.points = ring
	Kit.collider(self,Vector3.ZERO,deck)

func _bay(g: F) -> void:
	var z := APOTHEM*POSTS
	var x := POSTS*.5
	var p := Vector3(-x,PLATFORM,z)
	g.column_solid(p,.185,3.0)
	g.band(F.STONE,p,PackedVector2Array([Vector2(.264,0),Vector2(.264,.102),Vector2(.219,.151),Vector2(.242,.171),Vector2(.242,.221),Vector2(.188,.265),Vector2(.154,.265)]),MORTAR,14)
	g.rod(F.LACQUER,p+Vector3.UP*.251,p+Vector3.UP*2.66,.174,.153,Color("883529"),16)
	for h in [.276,.337,2.254]:
		g.rod(F.BRASS,p+Vector3.UP*h,p+Vector3.UP*(h+.029),.177,.177,SEAL,16,true)
	g.box(F.HARDWOOD,Vector3(0,2.655,z),Vector3(POSTS+.035,.317,.202),CHERRY)
	g.box(F.LACQUER,Vector3(0,2.835,z),Vector3(POSTS+.038,.081,.229),F.DARK)
	g.box(F.LACQUER,Vector3(0,2.477,z),Vector3(POSTS+.038,.059,.205),F.DARK)
	for s in [-1.0,1.0]:
		g.box(F.BRASS,Vector3(0,2.535,z+s*.105),Vector3(POSTS,.016,.016),SEAL,Basis.IDENTITY,true)
		g.box(F.BRASS,Vector3(0,2.781,z+s*.105),Vector3(POSTS,.016,.016),SEAL,Basis.IDENTITY,true)
		var a := Vector3((x-.127)*s,2.143,z)
		var b := Vector3((x-.626)*s,2.446,z)
		g.beam(F.HARDWOOD,a,b,.117,.138,CHERRY)
		g.beam(F.HARDWOOD,a+Vector3(0,.12,0),b+Vector3(0,.04,0),.144,.061,CHERRY)
		g.box(F.LACQUER,a,Vector3(.127,.206,.19),F.DARK)
		g.box(F.LACQUER,b,Vector3(.243,.108,.135),F.DARK)
		g.box(F.BRASS,Vector3(.924*s,2.660,z),Vector3(.112,.112,.224),SEAL,Basis(Vector3.BACK,PI*.25),true)
		g.box(F.LACQUER,Vector3(.924*s,2.660,z),Vector3(.068,.068,.234),F.DARK,Basis(Vector3.BACK,PI*.25),true)
	Wood.bracket(g,Vector3(-x,2.871,z),.531)
	Wood.bracket(g,Vector3(0,2.871,z),.455)
	g.box(F.HARDWOOD,Vector3(0,3.353,z+.347),Vector3(3.15,.166,.179),CHERRY)
	g.box(F.HARDWOOD,Vector3(0,3.231,z-.181),Vector3(2.44,.174,.186),CHERRY)
	g.beam(F.HARDWOOD,Vector3(-x,2.8,z),Vector3(0,4.368,0),.172,.209,CHERRY)
	g.beam(F.HARDWOOD,Vector3(-x,2.87,z),Vector3(-1.847,3.572,3.217),.15,.215,CHERRY)
	g.solid(Vector3(0,2.72,z),Vector3(POSTS,.433,.235))

func _height(u: float,t: float) -> float:
	var edge := pow(absf(u),3.15)
	return EAVE + 1.935*(.273*t+.727*t*t)+.313*edge*(1.-t)*(1.-t)

func _on_roof(u: float,t: float) -> Vector3:
	return Vector3(u*RADIUS*.5*(1.0-t),_height(u,t),RADIUS*APOTHEM*(1.0-t))

func _roof(g: F) -> void:
	var roof: Kit = g.parts[F.TILE]
	var lining: Kit = g.parts[F.HARDWOOD]
	var count := 17
	var pitch := RADIUS/count
	var span := 16
	var depth := 11
	for j in depth+1:
		var t := float(j)/depth
		for i in span+1:
			var u := i*2.0/span-1.
			var p := _on_roof(u,t)
			var du := (_on_roof(u+.012,t)-p).normalized()
			var dt := (_on_roof(u,t+.012)-p).normalized()
			var n := du.cross(dt).normalized() if j<depth else Vector3.UP
			var k := roof.verts.size()
			var m := lining.verts.size()
			roof.point(g.at(p),g.frame*n,TILE,Vector2(p.x/pitch,t*13.75))
			lining.point(g.at(p-Vector3.UP*.104),g.frame*-n,CHERRY,Vector2(p.x,p.z))
			if i < span and j < depth:
				roof.indices(k,k+1,k+span+2,k+span+1)
				lining.indices(m,m+span+1,m+span+2,m+1)
	for j in depth:
		var a := _on_roof(1.0,float(j)/depth)
		var b := _on_roof(1.0,float(j+1)/depth)
		g.beam(F.POLYCHROME,a,b,.147,.162,RIDGE)
		g.rod(F.POLYCHROME,a+Vector3.UP*.087,b+Vector3.UP*.087,.059,.059,TILE,7)
		g.beam(F.HARDWOOD,a-Vector3.UP*.149,b-Vector3.UP*.149,.155,.15,CHERRY)
		g.beam(F.HARDWOOD,_on_roof(0.,float(j)/depth)-Vector3.UP*.131,_on_roof(0.,float(j+1)/depth)-Vector3.UP*.131,.084,.105,F.TIMBER)
	for i in count:
		var u := i*2.0/count-1.0
		var a := _on_roof(u,0.)
		var b := _on_roof(u+2.0/count,0.)
		g.beam(F.HARDWOOD,a-Vector3.UP*.123,b-Vector3.UP*.123,.078,.167,CHERRY)
		g.beam(F.POLYCHROME,a-Vector3.UP*.042,b-Vector3.UP*.042,.104,.09,RIDGE)
		g.beam(F.BRASS,a-Vector3.UP*.188,b-Vector3.UP*.188,.087,.014,SEAL,true)
		var cap := (a+b)*.5+Vector3.BACK*.094
		var tail := _on_roof(u+1.0/count,.174)
		tail.x = clampf(cap.x,-.5*RADIUS*.826,.5*RADIUS*.826)
		g.rod(F.POLYCHROME,cap,tail,.077,.079,TILE,8,true)
		g.rod(F.BRASS,cap,cap+Vector3.BACK*.013,.041,.031,Color("986d35"),8,true)
		var gutter := a+Vector3(0,-.02,.085)
		var side := Vector3.RIGHT*.071
		g.detail[F.POLYCHROME].quad(g.at(gutter-side),g.at(gutter-Vector3.UP*.094),g.at(gutter+side),g.at(gutter+Vector3.UP*.019),TILE)
		g.beam(F.HARDWOOD,cap-Vector3(0,.238,.167),tail-Vector3.UP*.183,.073,.112,F.TIMBER,true)
	var corner := _on_roof(1.,0.)
	var tip := corner+Vector3(.081,.268,.143)
	g.rod(F.POLYCHROME,corner,tip,.122,.031,RIDGE,8)
	g.rod(F.BRASS,corner-Vector3.UP*.163,corner-Vector3.UP*.408,.012,.012,SEAL,6,true)
	g.rod(F.BRASS,corner-Vector3.UP*.403,corner-Vector3.UP*.537,.036,.079,SEAL,8,true)
	g.rod(F.BRASS,corner-Vector3.UP*.515,corner-Vector3.UP*.65,.015,.019,F.TIMBER,6,true)

func _bench(g: F) -> void:
	var z := POSTS*APOTHEM-.136
	for s in [-1.0,1.0]:
		g.box(F.STONE,Vector3(s*.672,.343,z),Vector3(.188,.408,.37),MORTAR)
		g.box(F.HARDWOOD,Vector3(0,.55,z+s*.104),Vector3(1.937,.096,.195),CHERRY)
	g.box(F.HARDWOOD,Vector3(0,.444,z),Vector3(1.772,.146,.108),F.TIMBER)
	g.solid(Vector3(0,.372,z),Vector3(1.938,.46,.396))

func _crown(g: F) -> void:
	var top := Vector3(0,EAVE+1.931,0)
	g.band(F.POLYCHROME,top,PackedVector2Array([Vector2(.327,-.116),Vector2(.258,.042),Vector2(.215,.147),Vector2(.147,.152)]),RIDGE,12)
	g.band(F.BRASS,top,PackedVector2Array([Vector2(.214,.146),Vector2(.164,.184),Vector2(.134,.23),Vector2(.21,.318),Vector2(.228,.429),Vector2(.174,.527),Vector2(.105,.579),Vector2(.058,.683),Vector2(.008,.811)]),SEAL,16)
	g.rod(F.HARDWOOD,Vector3.UP*4.17,Vector3.UP*5.42,.203,.153,CHERRY,12)
	g.rod(F.POLYCHROME,Vector3.UP*4.13,Vector3.UP*4.31,.347,.379,F.TEAL,12)
	g.rod(F.BRASS,Vector3.UP*4.08,Vector3.UP*4.148,.135,.216,SEAL,12)
	g.rod(F.POLYCHROME,Vector3.UP*4.073,Vector3.UP*4.08,.116,.116,F.BLUE,12)
	for j in 6:
		var yaw := OPENING+j*SIDE
		g.local(Vector3.ZERO,yaw)
		g.rod(F.BRASS,Vector3(0,4.07,0),Vector3(0,4.07,.104),.016,.009,SEAL,5,true)
		g.box(F.BRASS,Vector3(0,4.123,.262),Vector3(.075,.025,.076),SEAL,Basis(Vector3.UP,PI*.25),true)
	g.local()
	# Follow the rafters instead of using a flat lid that shortens the orbit at the centre.
	for i in 6:
		g.local(Vector3.ZERO,OPENING+i*SIDE)
		var hull := PackedVector3Array()
		for h in [-.186,.027]:
			for uv in [Vector2(-1.,0.),Vector2(0.,0.),Vector2(1.,0.),Vector2(0.,.47)]:
				hull.append(g.at(_on_roof(uv.x,uv.y)+Vector3.UP*h))
			hull.append(Vector3.UP*(4.373+h))
		var shape := ConvexPolygonShape3D.new()
		shape.points = hull
		Kit.collider(self,Vector3.ZERO,shape)
	g.local()
