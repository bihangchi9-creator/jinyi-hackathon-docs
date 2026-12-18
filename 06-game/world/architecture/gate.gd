extends StaticBody3D
## A genuine vaulted passage, with the two door leaves folded back against the reveals.
const F = preload("res://world/architecture/fabric.gd")
const Roofs = preload("res://world/architecture/roofs.gd")
const Wood = preload("res://world/architecture/joinery.gd")
@export var side_gate := false

func _ready() -> void:
	var g := F.new(self)
	var width := 3.58 if side_gate else 10.67
	var d := 1.27 if side_gate else 1.92
	var top := 4.8 if side_gate else 5.92
	var jamb := 2.16 if side_gate else 2.47
	var r := 2.12 if side_gate else 2.57
	var z0 := Vector3.ZERO
	Roofs.hip(g,top+1.16,width+1.15,d+1.23,1.69 if side_gate else 2.31,width-d+.36)
	g.block(F.LACQUER,Vector3(0,top+.58,0),Vector3(width*2+.36,1.13,d*2+.37),F.DARK)
	if side_gate:
		for s in [-1.0,1.0]:
			_pier(g,s*(width+r)*.5,width-r,d,top)
	else:
		var offset := 6.75
		var radius := 1.819
		for s in [-1.0,1.0]:
			_pier(g,s*(r+offset-radius)*.5,offset-r-radius,d,top)
			_pier(g,s*(width+offset+radius)*.5,width-offset-radius,d,top)
			_passage(g,offset*s,radius,jamb,d,top)
	_passage(g,0,r,jamb,d,top)
	for i in 2:
		g.local(z0,i*PI)
		var n := 2 if side_gate else 6
		var bay := 2.0*width/n
		g.box(F.POLYCHROME,Vector3(0,top+.78,d+.23),Vector3(2*width+.44,.36,.405),F.TEAL)
		for j in n:
			var x := bay*(j-n*.5)
			Wood.transom(g,Vector3(x+bay*.5,top+.08,d+.103),bay,1.04)
			for k in 4:
				Wood.bracket(g,Vector3(x+bay*(k+.5)*.25,top+.43,d+.227),.535)
		for j in ceili(width*10.0):
			g.box(F.LACQUER,Vector3(j*.2-width+.1,top+.746,d+.728),Vector3(.101,.135,.71),F.TIMBER,Basis(Vector3.RIGHT,.16),true)
	g.flush()

func _pier(g: F,x: float,length: float,depth: float,h: float) -> void:
	g.block(F.PLASTER,Vector3(x,h*.5,0),Vector3(length,h,2*depth),F.WALL)
	g.box(F.BRICK,Vector3(x,.548,0),Vector3(length+.023,1.126,2*depth+.042),Color("887e71"))
	g.box(F.STONE,Vector3(x,.063,0),Vector3(length+.036,.126,2*depth+.079),F.GREY)

func _passage(g: F,x: float,r: float,h: float,d: float,top: float) -> void:
	for s in [-1.0,1.0]:
		g.local(Vector3(x,0,0))
		var leaf := r-.135
		var pos := Vector3(s*(r-.099),h*.5+.045,0)
		g.block(F.LACQUER,pos,Vector3(.163,h+.095,leaf),F.RED)
		_leaf(g,s,pos,leaf)
		for fac in [-1.0,1.0]:
			g.box(F.STONE,Vector3(s*(r+.107),.552,d*fac),Vector3(.24,1.118,.105),F.WHITE)
	g.local()
	_arch(g,x,r,h,d,top)

func _arch(g: F,x: float,r: float,h: float,d: float,top: float) -> void:
	var n := 24
	var cen := Vector3(x,h,0)
	for i in n:
		var a := PI*i/n
		var b := PI*(i+1)/n
		var p := cen+Vector3(cos(a),sin(a),0)*r
		var q := cen+Vector3(cos(b),sin(b),0)*r
		var c := Vector3.BACK*d
		g.parts[F.PLASTER].quad(p+c,q+c,q-c,p-c,Color("884131"),Vector2(p.distance_to(q),2*d))
		# The curved reveal and the volume above it deflect the camera.
		var mid := (p+q)*.5
		var rot := Basis(Vector3.BACK,(a+b)*.5-PI*.5)
		g.solid(mid+rot.y*.144,Vector3((p-q).length()+.014,.288,d*2),rot)
		if top > mid.y+.11 and absf(p.x-q.x)>.1:
			g.solid(Vector3(mid.x,(top+mid.y+.114)*.5,0),Vector3(absf(p.x-q.x),top-mid.y-.114,d*2))
		for side in 2:
			var front := c if side == 0 else -c
			var left := p+front if side == 0 else q+front
			var right := q+front if side == 0 else p+front
			g.parts[F.PLASTER].quad(left,Vector3(left.x,top,left.z),Vector3(right.x,top,right.z),right,F.WALL)

func _leaf(g: F,s: float,p: Vector3,w: float) -> void:
	var inward := Vector3.LEFT*s
	for y in [-1.18,-.72,.62,1.18]:
		g.box(F.LACQUER,p+Vector3.UP*y+inward*.085,Vector3(.082,.093,w),F.DARK)
	for sz in [-1.0,1.0]:
		g.box(F.LACQUER,p+Vector3.BACK*sz*(w*.5-.06)+inward*.084,Vector3(.074,2.6,.123),F.DARK)
	for row in 7:
		for col in 7:
			var boss := p+inward*.078+Vector3(0,.346*(row-3),(w-.3)*(col-3)/6.0)
			g.rod(F.BRASS,boss,boss+inward*.051,.047,.033,F.GOLD,7,true)
	var ring := p+inward*.155+Vector3(0,-.2,w*.312)
	g.rod(F.BRASS,ring-inward*.103,ring,.181,.147,F.GOLD,8,true)
	ring += inward*.043-Vector3.UP*.146
	for j in 12:
		var a := TAU*j/12
		var b := TAU*(j+1)/12
		g.rod(F.BRASS,ring+Vector3(0,sin(a),cos(a))*.143,ring+Vector3(0,sin(b),cos(b))*.143,.023,.023,F.GOLD,6,true)
