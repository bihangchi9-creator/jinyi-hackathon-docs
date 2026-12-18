extends StaticBody3D
## A sheltered northern shortcut. Its circular reveal is hollow through the full wall depth.
const F = preload("res://world/architecture/fabric.gd")
const Wood = preload("res://world/architecture/joinery.gd")
const BLUE := Color("475557")
const GREEN := Color("58736c")
const LIME := Color("bdb294")
const CHESTNUT := Color("6d352a")
const R := 1.83
const CY := 1.39
const EDGE := 2.33
const SPAN := 3.46
const HALF := 12.78
var washes := F.Kit.new()

func _ready() -> void:
	var g := F.new(self)
	_lens(g)
	_arcade(g)
	_roof(g)
	g.flush()
	var pigment := ShaderMaterial.new()
	pigment.shader = preload("res://world/architecture/landscapes.gdshader")
	pigment.set_shader_parameter("grain",F.Grain)
	var screens := washes.attach(self,"MountainPanels",pigment)
	screens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screens.visibility_range_end = 36.

func _lens(g: F) -> void:
	var start := -asin(CY/R)
	var cap := CY+R
	var reveal := Vector3.BACK*.431
	var plaster := g.parts[F.PLASTER] as F.Kit
	var stone := g.parts[F.STONE] as F.Kit
	for i in 32:
		var a := lerpf(start,PI*.5,i/32.)
		var b := lerpf(start,PI*.5,(i+1)/32.)
		var p := Vector3(R*cos(a),CY+R*sin(a),0)
		var q := Vector3(R*cos(b),CY+R*sin(b),0)
		var outer_p := Vector3(EDGE,p.y,0)
		var outer_q := Vector3(EDGE,q.y,0)
		for side in [-1.,1.]:
			g.local(Vector3.ZERO,0. if side>0. else PI)
			plaster.quad(g.at(p+reveal),g.at(outer_p+reveal),g.at(outer_q+reveal),g.at(q+reveal),LIME)
			plaster.quad(g.at(q-reveal),g.at(outer_q-reveal),g.at(outer_p-reveal),g.at(p-reveal),LIME)
			stone.quad(g.at(p+reveal),g.at(q+reveal),g.at(q-reveal),g.at(p-reveal),BLUE)
			var w := EDGE-minf(p.x,q.x)
			g.solid(Vector3(EDGE-w*.5,(p.y+q.y)*.5,0),Vector3(w,maxf(.012,q.y-p.y),.862))
			var mid := (p+q)*.5
			for face in [-1.,1.]:
				var frame := Basis(Vector3.BACK,(a+b)*.5)
				var center: Vector3 = mid+reveal*face
				g.box(F.STONE,center+frame.x*.092,Vector3(.197,1.058*p.distance_to(q),.14),BLUE.lightened(.045*(i%2)),frame)
				g.box(F.STONE,center+frame.x*.213,Vector3(.052,1.13*p.distance_to(q),.123),F.GREY,frame)
				g.rod(F.BRASS,p+reveal*face*.18+reveal*face,q+reveal*face*1.18,.015,.015,F.GOLD,6,true)
	g.local()
	g.block(F.PLASTER,Vector3(0,(3.67+cap)*.5,0),Vector3(EDGE*2,3.67-cap,.86),LIME)
	g.box(F.BRICK,Vector3(0,3.612,0),Vector3(EDGE*2,.142,1.02),BLUE)
	g.box(F.STONE,Vector3(0,-.025,-.94),Vector3(2.62,.134,3.15),F.GREY)
	g.box(F.STONE,Vector3(0,.029,-1.475),Vector3(2.24,.032,1.9),LIME)
	g.rod(F.STONE,Vector3(-EDGE,3.75,-.59),Vector3(EDGE,3.75,-.59),.084,.084,BLUE)

func _arcade(g: F) -> void:
	var width := SPAN*7.
	for i in 8:
		var x := SPAN*(i-3.5)
		Wood.post(g,Vector3(x,0,3.244),3.35,.142)
		Wood.bracket(g,Vector3(x,3.29,3.31),.505)
		g.box(F.HARDWOOD,Vector3(x,3.191,1.791),Vector3(.151,.242,3.146),CHESTNUT)
		if i==7: break
		var u := x+SPAN*.5
		Wood.transom(g,Vector3(u,3.137,3.258),SPAN,.55)
		if i!=3:
			g.box(F.PLASTER,Vector3(u,1.79,.476),Vector3(SPAN,2.5,.091),LIME)
			g.box(F.BRICK,Vector3(u,.35,.498),Vector3(SPAN,.696,.186),BLUE)
			g.box(F.STONE,Vector3(u,.72,.537),Vector3(SPAN,.105,.213),F.GREY)
			_panel(g,u)
		if i==1 or i==5:
			_bench(g,u)
		for side in [-1.,1.]:
			g.beam(F.HARDWOOD,Vector3(u+side*1.67,2.57,3.22),Vector3(u+side*1.12,2.995,3.22),.148,.124,CHESTNUT)
		if i%2==0:
			Wood.lantern(g,Vector3(u,3.49,3.713),.695)
	g.box(F.HARDWOOD,Vector3(0,3.53,1.83),Vector3(width+.32,.128,3.02),F.DARK)
	g.solid(Vector3(0,3.464,1.952),Vector3(width+.28,.375,3.3))
	g.box(F.PAVING,Vector3(0,-.026,1.93),Vector3(width+.45,.118,3.88),Color("827663"))
	for z in [.81,3.69]:
		g.box(F.STONE,Vector3(0,.019,z),Vector3(width+.45,.042,.154),F.GREY)
	for i in 61:
		g.box(F.HARDWOOD,Vector3(i*.402-width*.5,3.458,2.14),Vector3(.081,.128,3.55),F.TIMBER)

func _panel(g: F,u: float) -> void:
	var mid := Vector3(u,1.86,.593)
	var x := Vector3.RIGHT*.603
	var y := Vector3.UP*.603
	var canvas := mid-Vector3.BACK*.04
	washes.quad(canvas-x-y,canvas+x-y,canvas+x+y,canvas-x+y,Color(.5+u/22.,0,0))
	for sign_x in [-1.,1.]:
		g.box(F.HARDWOOD,mid+Vector3.RIGHT*1.60*sign_x,Vector3(.092,2.12,.089),CHESTNUT)
		g.box(F.HARDWOOD,mid+Vector3.UP*1.028*sign_x,Vector3(3.25,.081,.085),CHESTNUT)
		for j in 3:
			var p := mid+Vector3(sign_x*(.65+j*.445),0,.018)
			g.box(F.HARDWOOD,p,Vector3(.035,2.0,.06),CHESTNUT)
			for k in [-1.,1.]:
				g.box(F.HARDWOOD,p+Vector3(-.184*sign_x,k*.61,.015),Vector3(.357,.044,.047),F.TIMBER)
				g.box(F.HARDWOOD,p+Vector3(-.17*sign_x,k*.82,.018),Vector3(.036,.404,.048),F.TIMBER)
		g.box(F.HARDWOOD,mid+Vector3(0,.917*sign_x,.025),Vector3(1.23,.044,.055),CHESTNUT)
	for i in 12:
		var a := TAU*i/12.
		var b := a+TAU/12.
		var spoke_a := Vector3(cos(a),sin(a),0)
		var spoke_b := Vector3(cos(b),sin(b),0)
		g.beam(F.HARDWOOD,mid+.61*spoke_a,mid+.61*spoke_b,.079,.065,CHESTNUT)
		g.rod(F.HARDWOOD,mid+.61*spoke_a-Vector3.BACK*.039,mid+.61*spoke_a+Vector3.BACK*.042,.035,.035,CHESTNUT,10,true)
		g.rod(F.BRASS,mid+.61*spoke_a+Vector3.BACK*.041,mid+.61*spoke_a+Vector3.BACK*.057,.013,.016,F.GOLD,8,true)
	for sign_x in [-1.,1.]:
		for sign_y in [-1.,1.]:
			g.beam(F.HARDWOOD,mid+Vector3(.3*sign_x,.527*sign_y,0),mid+Vector3(.3*sign_x,.91*sign_y,0),.05,.038,F.TIMBER)

func _bench(g: F,x: float) -> void:
	g.block(F.HARDWOOD,Vector3(x,.53,3.15),Vector3(3.19,.108,.61),F.TIMBER)
	g.solid(Vector3(x,.25,3.15),Vector3(3.17,.5,.48))
	for dx in [-1.25,.0,1.25]:
		g.box(F.HARDWOOD,Vector3(x+dx,.261,3.13),Vector3(.118,.51,.49),CHESTNUT)
		g.beam(F.HARDWOOD,Vector3(x+dx,.56,3.357),Vector3(x+dx,1.04,3.51),.086,.09,F.TIMBER)
	g.rod(F.HARDWOOD,Vector3(x-1.65,1.045,3.51),Vector3(x+1.65,1.045,3.51),.069,.069,F.TIMBER)
	g.solid(Vector3(x,.84,3.49),Vector3(3.24,.49,.103))

func _roof(g: F) -> void:
	g.local(Vector3(0,0,1.66))
	const NUMBER := 104
	for side in [-1.,1.]:
		g.local(Vector3(0,0,1.66),PI if side<0. else .0)
		for j in 7:
			var v := j/7.
			var u := (j+1)/7.
			var a := Vector3(-HALF,3.653+.476*v+.519*v*v,2.58*(1.-v))
			var b := Vector3(-HALF,3.653+.476*u+.519*u*u,2.58*(1.-u))
			var across := Vector3.RIGHT*(2.*HALF)
			var uv := Vector2(NUMBER, 1.0)
			g.parts[F.TILE].quad(g.at(a),g.at(a+across),g.at(b+across),g.at(b),GREEN,uv)
			var trim := Vector3.DOWN*.106
			g.parts[F.HARDWOOD].quad(g.at(b+trim),g.at(b+across+trim),g.at(a+across+trim),g.at(a+trim),F.DARK)
			for s in [Vector3.ZERO,across]:
				g.beam(F.BRICK,a+s,b+s,.174,.243,BLUE)
		g.box(F.HARDWOOD,Vector3(0,3.543,2.502),Vector3(HALF*2,.19,.167),CHESTNUT)
		for j in NUMBER:
			var x := (2.*j/NUMBER-1.)*HALF
			g.rod(F.TILE,Vector3(x,3.635,2.61),Vector3(x,3.738,2.259),.068,.071,GREEN,8,true)
			g.rod(F.END_TILE,Vector3(x,3.604,2.608),Vector3(x,3.604,2.644),.089,.089,BLUE,10,true)
	g.local()
	g.rod(F.BRICK,Vector3(-HALF,4.668,1.66),Vector3(HALF,4.668,1.66),.165,.165,BLUE)
