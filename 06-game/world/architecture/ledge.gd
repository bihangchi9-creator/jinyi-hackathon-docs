extends StaticBody3D
## A small timber prospect beyond the southern bay. Local Y = 0 is the walking surface.
const F = preload("res://world/architecture/fabric.gd")
const Land = preload("res://world/terrain/land.gd")
const PAINT := Color("77362b")
const WOOD := Color("704534")
const BRASS := Color("aa8450")

func _ready() -> void:
	var g := F.new(self)
	var rng := RandomNumberGenerator.new()
	rng.seed = 48540
	# The narrow neck sits flush with the plinth and widens where the slope drops.
	for i in 24:
		var z := 2.7+.28*(i+.5)
		var span := 2.12 if i<10 else 5.04
		g.box(F.HARDWOOD,Vector3(0,-.067,z),Vector3(span,.134,.274),WOOD.lightened(rng.randf_range(.05,.21)))
		for s in [-1.,1.]:
			var x: float = (span*.5-.21)*s
			g.rod(F.BRASS,Vector3(x,-.004,z),Vector3(x,.003,z),.013,.013,F.DARK,7,true)
	g.solid(Vector3(0,-.128,4.1),Vector3(2.11,.256,2.8))
	g.solid(Vector3(0,-.128,7.46),Vector3(5.04,.256,3.92))
	for s in [-1.,1.]:
		var x: float = .941*s
		var edge: float = 2.41*s
		g.box(F.HARDWOOD,Vector3(x,-.244,6.05),Vector3(.193,.25,6.74),F.DARK)
		g.box(F.HARDWOOD,Vector3(edge,-.244,7.46),Vector3(.193,.25,3.92),F.DARK)
		_fence(g,Vector3(x,0,2.83),Vector3(x,0,5.60),2)
		_fence(g,Vector3(x,0,5.60),Vector3(edge,0,5.60),1)
		_fence(g,Vector3(edge,0,5.60),Vector3(edge,0,9.30),2)
		for z in [5.705,8.974]:
			var a := Vector3(s*2.05,-.34,z)
			var p := to_global(a)
			var h := maxf(.56,p.y-Land.floor_height(p.x,p.z)+.5)
			g.rod(F.HARDWOOD,a-Vector3.UP*h,a,.173,.165,F.DARK,12)
			g.column_solid(a-Vector3.UP*h,.158,h)
			g.beam(F.HARDWOOD,a-Vector3.UP*minf(h,.93),a-Vector3(s*.93,0,0),.127,.139,WOOD)
			g.rod(F.STONE,a-Vector3.UP*h,a-Vector3.UP*(h-.72),.29,.25,F.GREY,8)
			if s>0:
				g.box(F.HARDWOOD,Vector3(0,-.413,z),Vector3(5.23,.209,.192),F.DARK)
	_fence(g,Vector3(2.41,0,9.30),Vector3(-2.41,0,9.30),3,false)
	g.flush()

func _fence(g: F,a: Vector3,b: Vector3,n: int,cap: bool=true) -> void:
	var v := b-a
	var steps := n+1 if cap else n
	for i in range(0 if a.z==2.83 else 1,steps):
		var p := a+v*i/n
		g.box(F.LACQUER,p+Vector3.UP*.415,Vector3(.158,1.087,.158),PAINT)
		g.box(F.BRASS,p+Vector3.UP*.886,Vector3(.173,.039,.173),BRASS)
		g.box(F.HARDWOOD,p+Vector3.UP*.956,Vector3(.198,.077,.198),F.DARK)
		g.band(F.BRASS,p,PackedVector2Array([Vector2(.101,.99),Vector2(.073,1.04),Vector2(.038,1.059),Vector2(0,1.11)]),BRASS,10)
	for h in [.262,.733,.79]:
		g.beam(F.LACQUER,a+Vector3.UP*h,b+Vector3.UP*h,.094 if h<.75 else .146,.087,PAINT)
	for i in n:
		var p := a+v*(i+.5)/n+Vector3.UP*.49
		var sideways := v.normalized()
		for sign_x in [-1.,1.]:
			g.box(F.HARDWOOD,p+sideways*sign_x*.36,Vector3(.053,.46,.053),WOOD)
			for sign_y in [-1.,1.]:
				g.beam(F.HARDWOOD,p+sideways*.223*sign_x,p+Vector3.UP*.223*sign_y,.035,.045,WOOD)
	g.solid((a+b)*.5+Vector3.UP*.412,abs(v)+Vector3(.103,.822,.103))
