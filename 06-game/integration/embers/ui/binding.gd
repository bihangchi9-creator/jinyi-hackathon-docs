extends "res://integration/embers/ui/view.gd"
## Cloth boards, rag paper and visible binding for the keeper's notebook.
## The same stock and sewing are used for the plan and the advice leaf.
const BOARD := Color("244149")
const EDGE := Color("b0986e")
const SILK := Color("dfbc84")
const SHEET := Color("f4e8cb")

func _grain(area: Rect2,tint: Color) -> void:
	b.draw_texture_rect(Brush.SILK,area,true,tint)

func _sew(p: Vector2,q: Vector2) -> void:
	b.line(p+Vector2(1,3),q+Vector2(1,3),Color(INK,.54),7.)
	b.line(p,q,Color("705133"),6.)
	b.line(p,q,SILK,3.8)
	var normal := (q-p).normalized().orthogonal()
	b.line(p+normal,q+normal,SHEET,1.)
	var n := maxi(1,int(p.distance_to(q)*.14))
	for i in n:
		var u := p.lerp(q,float(i)/n)
		b.line(u+normal*1.8,u-normal*1.8+(q-p).normalized()*2.,Color(FAINT,.62),1.)

func _hole(p: Vector2) -> void:
	b.draw_circle(p+Vector2(0,2),9.,SHEET,true,-1.,true)
	b.draw_circle(p,8.,INK,true,-1.,true)
	b.draw_circle(p,7.,Color("483723"),false,2.,true)

func _stock(area: Rect2,reverse: bool) -> void:
	var off := -1. if reverse else 1.
	var rect := area
	for i in range(6,0,-1):
		var r := Rect2(area.position+Vector2(off*i*1.95,i*1.9),area.size)
		b.draw_rect(r,EDGE.lerp(SHEET,.55 if i%2 else .15))
		b.line(Vector2(r.position.x,r.end.y),r.end,FAINT,1.)
	rect.size.x=-area.size.x if reverse else area.size.x
	b.draw_texture_rect(Brush.PAPER,rect,false)
	var top := area.position.y
	var span := Vector2(0,area.size.y)
	var edge := Vector2(area.position.x if reverse else area.end.x,top)
	b.grad(edge,edge-Vector2(off*17,0),span,Color(EDGE,.54),Color(EDGE,0))
	for i in 3:
		b.line(edge-Vector2(off*i*2.,0),edge+span-Vector2(off*i*2.,0),Color(FAINT,.27),1.)

func ribbon(x: float,y: float,length_: float) -> void:
	var p := Vector2(x,y)
	var q := p+Vector2(0,length_)
	for j in 2:
		var side := (-1. if j==0 else 1.)*21.
		b.draw_colored_polygon(PackedVector2Array([p,p+Vector2(side,0),q+Vector2(side,0),q-Vector2(0,18)]),Color("832519"))
		b.line(p+Vector2(side*.8,0),q+Vector2(side*.8,-11),Color("ce7040"))
		for i in 5:
			var v := Vector2(side*.15*i,0)
			b.line(p+v,q+v-Vector2(0,21),Color("b0422c"),1.25)
	b.bell(p+Vector2(0,44),36.,SILK)

func open() -> void:
	b.draw_rect(b.full,Color(NIGHT,.82))
	var r := Rect2(89,74,1742,904)
	var v := Vector2(0,r.size.y)
	b.fog(Vector2(960,583),Vector2(1740,880),.93)
	b.draw_rect(Rect2(65,63,1790,967),Color(NIGHT,.65))
	_grain(Rect2(65,50,1790,962),BOARD)
	b.draw_rect(Rect2(71,56,1778,948),Color("bc9c66",.56),false,2.)
	_stock(Rect2(103,73,857,902),true)
	_stock(Rect2(960,73,857,902),false)
	for s in [-1.,1.]:
		var root := Vector2(960,73)
		var a := root+Vector2(24*s,0)
		var edge := root+Vector2(73*s,0)
		b.grad(root,a,v,Color(INK,.76),Color(INK,.24))
		b.grad(a,edge,v,Color(INK,.24),Color(INK,0))
		b.grad(edge,edge+Vector2(61*s,0),v,Color(SHEET,.35),Color(SHEET,0.))
		b.line(a,a+v,Color(INK,.22),1.)
	for j in 7:
		var p := Vector2(943,144+j*126)
		var q := p+Vector2(34,-4 if j%2 else 4)
		_hole(p)
		_hole(q)
		_sew(p,q)
		if j<6:
			_sew(p.lerp(q,.52),Vector2(960,269+j*126))
		if j==0 or j==6:
			_sew(p+Vector2(0,4),q-Vector2(0,4))
	ribbon(1760,51,173)
	if not b.reduce and b.opened<.31:
		var lift := 1.-smoothstep(.0,.31,b.opened)
		for side in [-1.,1.]:
			var edge := Vector2(960.+side*826.*(1.-lift),73.)
			b.grad(edge,edge+Vector2(225*side,0),v,Color(INK,.29*lift),Color(INK,0.))
			b.grad(edge-Vector2(126*side,0),edge,v,Color(SHEET,0.),Color(SHEET,.88*lift))

func sheet(area: Rect2) -> void:
	b.draw_rect(b.full,Color(NIGHT,.75))
	b.draw_rect(Rect2(area.position+Vector2(6,15),area.size).grow(24),Color(NIGHT,.71))
	_grain(area.grow(22),BOARD)
	_stock(area,false)
	var x := area.position.x+39.
	b.line(Vector2(x+20,area.position.y),Vector2(x+20,area.end.y),Color(FAINT,.47))
	var a := Vector2(x,area.position.y+54)
	for i in 6:
		var p := a+Vector2(0,(area.size.y-108.)*i/5.)
		_hole(p)
		_sew(p,p-Vector2(51,7))
		if i>0:
			_sew(p-Vector2(0,(area.size.y-108.)/5.),p)
	ribbon(area.end.x-75.,area.position.y-22.,153.)

func crease(x: float,y: float,length_: float) -> void:
	b.line(Vector2(x,y),Vector2(x+length_,y),Color(FAINT,.45),1.35)
	b.line(Vector2(x,y+2),Vector2(x+length_,y+2),Color(SHEET,.84),1.)

func fold(right_leaf := true) -> void:
	# A passing crease and the cast shadow of the lifted edge. Content
	# is already interactive on the first frame of a page change.
	if b.reduce or b.turn<=0.:
		return
	var u := clampf(1.-b.turn/.36,0.,1.)
	var alpha := sin(u*PI)
	var dir := 1. if right_leaf else -1.
	var edge := Vector2(960.+dir*(1.-smoothstep(.0,1.,u))*853.,73.)
	var span := Vector2(0,902)
	b.grad(edge-Vector2(dir*239.,0),edge,span,Color(INK,0.),Color(INK,alpha*.23))
	b.grad(edge,edge+Vector2(97*dir,0),span,Color(SHEET,.75*alpha),Color(SHEET,0.))

func label_link(id: String,text: String,x: float,y: float,sz := 27,marked := false,w := .0) -> void:
	var length_ := maxf(b.width(text,sz),w)
	var hot := b.hit(id,Rect2(x-length_*.5-13,y-39,length_+26,58),true)
	var color := RED if marked or hot else INK
	b.mid(text,x,y,sz,color)
	if hot or marked:
		b.rule(x-length_*.5-3,y+11,length_+32,Color(RED,.85),2.3)
		b.gem(Vector2(x-length_*.5-4,y+11),3.3,RED,1.44)
