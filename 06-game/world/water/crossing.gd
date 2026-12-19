extends StaticBody3D
## Timber footbridge on paired masonry piers. The centre arch has headroom for wading.
const F = preload("res://world/architecture/fabric.gd")
const WOOD := Color("74402f")
const POST := Color("76352a")
const DARK := Color("442f25")
const LENGTH := 32.0
const HALF := LENGTH*0.5
const SPANS := 16

func deck(x: float) -> float:
	return 1.89+2.25*(1.-pow(x/HALF,2))

func _ready() -> void:
	var g := F.new(self)
	var rng := RandomNumberGenerator.new()
	rng.seed = 941
	for i in SPANS:
		var a := -HALF+i*2.
		var b := a+2.
		var h1 := deck(a)
		var h2 := deck(b)
		var ang := atan2(h2-h1,2.)
		var frame := Basis(Vector3.BACK,ang)
		var mid := Vector3(a+1.,(h1+h2)*.5,0)
		var len := Vector2(2.,h2-h1).length()
		g.solid(mid-frame.y*.151,Vector3(len+.012,.302,2.78),frame)
		for j in 8:
			var pl := mid+frame.x*len*((j+.5)/8.-.5)-frame.y*.068
			g.box(F.HARDWOOD,pl,Vector3(len/8.-.009,.136,2.81),WOOD.lightened(rng.randf_range(.025,.16)),frame)
			for s in [-1.,1.]:
				g.rod(F.BRASS,pl+Vector3(0,.05,s*1.02),pl+Vector3(0,.075,s*1.02),.015,.014,DARK,7,true)
		for s in [-1.,1.]:
			var side := Vector3(0,0,s*1.257)
			g.box(F.HARDWOOD,mid+side-frame.y*.237,Vector3(len+.01,.25,.21),DARK,frame)
			g.box(F.LACQUER,mid+side+Vector3.UP*.804,Vector3(len+.05,.095,.126),POST,frame)
			g.box(F.HARDWOOD,mid+side+Vector3.UP*.289,Vector3(len,.076,.092),WOOD,frame)
			g.solid(mid+side+Vector3.UP*.411,Vector3(len+.015,.883,.114),frame)
			for j in 3:
				g.box(F.HARDWOOD,mid+side+Vector3.UP*.55+frame.x*(j-1)*.48,Vector3(.047,.474,.047),WOOD)
	for i in SPANS+1:
		var x := -HALF+2*i
		var h := deck(x)
		for s in [-1.,1.]:
			var p := Vector3(x,h,s*1.257)
			g.box(F.LACQUER,p+Vector3.UP*.41,Vector3(.148,1.125,.148),POST)
			g.box(F.BRASS,p+Vector3.UP*.9,Vector3(.165,.054,.165),F.GOLD)
			g.band(F.BRASS,p,PackedVector2Array([Vector2(.102,.95),Vector2(.11,.995),Vector2(.06,1.02),Vector2(.035,1.09),Vector2(.003,1.135)]),Color("906638"),10)
		if i%2==0 and i!=8:
			var low := x>-12. and x<12.
			var bottom := 0.23 if low else 0.9
			var pier := h-bottom-.345
			for s in [-1.,1.]:
				var q := Vector3(x,bottom,1.03*s)
				g.block(F.BRICK,q+Vector3.UP*pier*.5,Vector3(.46,pier,.53),Color("7d7c6f"))
				g.box(F.STONE,q+Vector3.UP*(pier-.12),Vector3(.58,.17,.65),F.WHITE)
			g.box(F.HARDWOOD,Vector3(x,h-.29,0),Vector3(.35,.27,2.99),DARK)
	g.flush()
