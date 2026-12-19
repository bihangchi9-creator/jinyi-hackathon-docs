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
	_reveal(g,x,r,h,d)

# Relief of the brick vault. Model successive courses so the morning
# light reaches the inner arris from the open side of the gate.
func _reveal(g:F,x:float,r:float,h:float,d:float) -> void:
	const COUNT:=24
	const CAPPING:=Color("854236")
	const RED_WASH:=Color("aa5441")
	var centre:=Vector3(x,h,0.)
	var surface:RefCounted=g.parts[F.PLASTER]
	for face in 2:
		g.local(centre,face*PI)
		for side:float in [-1.,1.]:
			var foot:=Vector3(side*(r+.152),.0,d)
			# The plinth continues in stone up to the impost. The
			# outside lip stands proud of the plaster, clear of the leaf.
			g.box(F.STONE,foot+Vector3(0.,1.119-h,.018),Vector3(.347,.095,.151),F.WHITE)
			g.box(F.PLASTER,foot+Vector3(0.,(1.17-h)*.5,.029),Vector3(.301,h-1.17,.066),RED_WASH)
			for j in 6:
				var height:=(h-1.17)/6.
				var pos:=foot+Vector3(-side*.016,-height*(j+.5),.061)
				g.box(F.PLASTER,pos,Vector3(.24,height-.008,.056),CAPPING.lightened(.021+.013*sin(j*4.15)))
			g.box(F.PLASTER,foot+Vector3(.026*side,-.041,.015),Vector3(.357,.069,.198),CAPPING)
			g.box(F.PLASTER,foot+Vector3(.021*side,.0,.017),Vector3(.372,.031,.214),RED_WASH)
		for i in COUNT:
			var a:=PI*i/COUNT+.0012
			var b:=PI*(i+1)/COUNT-.0012
			var radius_a:=Vector3(cos(a),sin(a),0.)
			var radius_b:=Vector3(cos(b),sin(b),0.)
			var face_z:=.087+.005*sin(i*3.137+1.11)
			var brick:=CAPPING.lightened(.037+.021*sin(i*63.06))
			var profile:=PackedVector2Array([Vector2(.0,-.04),Vector2(.0,.061),
				Vector2(.026,face_z),Vector2(.24,face_z),Vector2(.257,.062),
				Vector2(.257,.045),Vector2(.302,.045),Vector2(.317,-.005)])
			for j in profile.size()-1:
				var l:=profile[j]
				var k:=profile[j+1]
				var u:=radius_a*(r+l.x)+Vector3.BACK*(d+l.y)
				var v:=radius_a*(r+k.x)+Vector3.BACK*(d+k.y)
				var w:=radius_b*(r+k.x)+Vector3.BACK*(d+k.y)
				var t:=radius_b*(r+l.x)+Vector3.BACK*(d+l.y)
				var tint:=brick if j<5 else RED_WASH
				surface.quad(g.at(u),g.at(v),g.at(w),g.at(t),tint,Vector2(u.distance_to(v),u.distance_to(t)))
	g.local()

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
