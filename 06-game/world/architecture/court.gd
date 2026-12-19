extends StaticBody3D
## All five flights meet the same landing. Keep the three southern apertures aligned.
const Land = preload("res://world/terrain/land.gd")
const F = preload("res://world/architecture/fabric.gd")
const Relief = preload("res://world/architecture/relief.gd")
const COURT_Y := 4.0
const TOP_Y := 7.2
const HEIGHT := TOP_Y-COURT_Y
const RUN := 6.4
const LANDING := Vector3(0, TOP_Y, -43)

var footbeds := StaticBody3D.new()

func _ready() -> void:
	# Whole-body sweeps use one slope. Feet read individual step heights on a separate layer.
	footbeds.name = "Footbeds"
	footbeds.collision_layer = 16
	footbeds.collision_mask = 0
	add_child(footbeds)
	var g := F.new(self)
	_floor(g)
	_forecourt(g)
	for s in [-1.0,1.0]:
		_wall(g,Vector3(18.78*s,COURT_Y,-16),0,16.44)
		_wall(g,Vector3(s*14.89,COURT_Y,-62),PI,25.12)
	_wall(g,Vector3(27,COURT_Y,-39),PI*.5,46.05)
	_wall(g,Vector3(-27,COURT_Y,-22.86),-PI*.5,13.72)
	_wall(g,Vector3(-27,COURT_Y,-49.17),-PI*.5,25.66)
	_podium(g)
	g.local(Vector3(0,COURT_Y,-32))
	_stairs(g,3.60,true)
	for s in [-1.0,1.0]:
		g.local(Vector3(8.33*s,COURT_Y,-32))
		_stairs(g,1.63)
		g.local(Vector3(s*18.,COURT_Y,-23.0))
		_tree_well(g)
		g.local(Vector3(16*s,COURT_Y,-49),PI*.5*s)
		_stairs(g,1.85)
	for p: Vector2 in Land.WELLS:
		g.local(Vector3(p.x,COURT_Y,p.y))
		_tree_well(g)
	g.flush()

func _floor(g: F) -> void:
	g.box(F.PAVING,Vector3(0,3.966,-39),Vector3(53.67,.101,45.84),F.PAVERS)
	g.box(F.PAVING,Vector3(-27.57,3.974,-33),Vector3(2.1,.09,4.14),F.GREY)
	g.box(F.PAVING,Vector3(0,3.982,-15.92),Vector3(5.184,.106,4.11),F.GREY)
	for s in [-1.0,1.0]:
		g.box(F.PAVING,Vector3(s*6.75,3.984,-15.92),Vector3(3.66,.106,4.11),F.GREY)
		var x: float = s*3.68
		g.box(F.STONE,Vector3(x,3.988,-21.48),Vector3(.21,.087,8.077),F.WHITE)
		for i in 6:
			g.box(F.STONE,Vector3(x,4.032,-18.08-i*1.34),Vector3(.21,.003,.023),F.GREY)

func _wall(g: F,p: Vector3,yaw: float,length: float) -> void:
	g.local(p,yaw)
	g.block(F.PLASTER,Vector3(0,1.735,0),Vector3(length,3.88,.86),F.WALL)
	g.box(F.BRICK,Vector3(0,.122,0),Vector3(length+.023,.81,.947),F.GREY)
	g.box(F.STONE,Vector3(0,.545,0),Vector3(length+.036,.117,1.022),F.WHITE)
	g.box(F.BRICK,Vector3(0,3.57,0),Vector3(length+.05,.25,1.03),F.DARK)
	for s in [-1.0,1.0]:
		var slope := Basis(Vector3.RIGHT,.388*s)
		g.box(F.TILE,Vector3(0,3.79,s*.33),Vector3(length+.153,.154,.747),Color("d89837"),slope)
		g.box(F.BRASS,Vector3(0,3.629,s*.67),Vector3(length+.18,.111,.113),Color("c0812f"))
		for i in int(length/.249):
			var x := i*.249-length*.5+.118
			g.detail[F.BRASS].rod(g.at(Vector3(x,3.997,0)),g.at(Vector3(x,3.666,.742*s)),.072,.083,Color("bd802f"),6,false)
	g.rod(F.BRASS,Vector3(-length*.5-.06,4.021,0),Vector3(length*.5+.06,4.021,0),.122,.122,F.GOLD,10)

func _podium(g: F) -> void:
	g.local(LANDING)
	g.solid(Vector3(0,-HEIGHT*.5,0),Vector3(32,HEIGHT,22))
	g.box(F.BRICK,Vector3(0,-1.6,0),Vector3(31.72,3.19,21.72),F.GREY)
	for band in [Vector3(-2.93,.51,.032),Vector3(-2.59,.173,.081),Vector3(-.672,.29,.126),Vector3(-.424,.19,.018)]:
		g.box(F.STONE,Vector3(0,band.x,0),Vector3(32-band.z,band.y,22-band.z),F.WHITE)
	g.box(F.PAVING,Vector3(0,-.154,0),Vector3(32,.316,22),Color("968f80"))
	g.box(F.PAVING,Vector3(0,-.057,0),Vector3(18.99,.155,9.002),Color("594739"))
	for s in [-1.0,1.0]:
		_rail(g,Vector3(s*3.814,0,10.7),Vector3(s*6.52,0,10.7))
		_rail(g,Vector3(s*10.143,0,10.7),Vector3(s*15.67,0,10.7))
	_rail(g,Vector3(-15.67,0,-10.7),Vector3(15.67,0,-10.7))
	for s in [-1.0,1.0]:
		_rail(g,Vector3(15.67*s,0,10.61),Vector3(15.67*s,0,-3.97))
		_rail(g,Vector3(15.67*s,0,-8.03),Vector3(15.67*s,0,-10.61))

func _stairs(g: F,half_width: float,carved := false) -> void:
	for i in 16:
		var h := HEIGHT*(i+1)/16.0
		var z := RUN-.4*i-.20
		var width := half_width-1.08 if carved else half_width*2
		var centers := [-half_width+width*.5,half_width-width*.5] if carved else [0.]
		for cx in centers:
			F.Kit.solid(footbeds,g.at(Vector3(cx,h-.041,z)),Vector3(width,.082,.402),g.frame)
			var tint := F.WHITE.darkened(.044*(i%3))
			g.box(F.STONE,Vector3(cx,h*.5,z),Vector3(width,h,.4),tint)
			g.box(F.STONE,Vector3(cx,h-.044,z+.173),Vector3(width+.01,.09,.092),tint.lightened(.05))
			for x in range(-1,2):
				var u := (x+.5*(i%2))*1.44
				if absf(u)<width*.5-.05:
					g.box(F.STONE,Vector3(cx+u,h-.091,z),Vector3(.014,.184,.414),F.GREY,Basis.IDENTITY,true)
	# One continuous ramp gives a capsule smooth foot contact on both landings.
	var slope := Basis(Vector3.RIGHT,atan(HEIGHT/RUN))
	var c := Vector3(0,HEIGHT*.5-.008,RUN*.5)
	var length := Vector2(HEIGHT,RUN).length()
	g.solid(c-slope.y*.225,Vector3(half_width*2,.45,length),slope)
	if carved:
		Relief.new().carve(g,c+Vector3.UP*.025,slope)
	for s in [-1.0,1.0]:
		var x: float = s*(half_width+.184)
		var a := Vector3(x,HEIGHT+.09,0.0)
		var b := Vector3(x,.09,RUN)
		g.beam(F.STONE,a,b,.39,.32,F.WHITE)
		_rail(g,a,b)
		for j in 16:
			g.box(F.BRICK,Vector3(x,(j+1)*.1,RUN-.2-j*.4),Vector3(.331,(j+1)*.2,.4),F.GREY)
		g.solid(Vector3(x,1.502,3.2),Vector3(.374,1.825,7.07),slope)
		g.solid(Vector3(x,.79,1.24),Vector3(.325,1.58,2.48))

func _rail(g: F,a: Vector3,b: Vector3) -> void:
	var n := ceili(a.distance_to(b)/1.865)
	g.beam(F.STONE,a+Vector3.UP*.174,b+Vector3.UP*.174,.241,.253,F.GREY)
	g.beam(F.STONE,a+Vector3.UP*.753,b+Vector3.UP*.753,.162,.149,F.WHITE)
	g.beam(F.STONE,a+Vector3.UP*.381,b+Vector3.UP*.381,.168,.171,F.WHITE)
	for j in n:
		var u := a.lerp(b,(j+.5)/n)
		g.box(F.STONE,u+Vector3.UP*.531,Vector3(.136,.286,.136),F.WHITE)
		g.box(F.STONE,u+Vector3.UP*.613,Vector3(.213,.10,.213),F.WHITE)
	g.beam(F.STONE,a+Vector3.UP*.838,b+Vector3.UP*.838,.114,.061,F.WHITE)
	if is_equal_approx(a.y,b.y):
		g.solid((a+b)*.5+Vector3.UP*.44,abs(b-a)+Vector3(.202,.88,.202))
	for i in n+1:
		var p := a.lerp(b,float(i)/n)
		g.box(F.STONE,p+Vector3.UP*.50,Vector3(.213,.998,.213),F.WHITE)
		g.box(F.STONE,p+Vector3.UP*.942,Vector3(.282,.12,.282),F.GREY)
		g.band(F.STONE,p,PackedVector2Array([Vector2(.117,.99),Vector2(.094,1.058),Vector2(.168,1.15),Vector2(.119,1.24),Vector2(.0,1.327)]),F.WHITE,9)

func _tree_well(g: F) -> void:
	g.band(F.STONE,Vector3.ZERO,PackedVector2Array([Vector2(1.66,.004),Vector2(1.66,.047),
		Vector2(0.,.047)]),Color("503e2c"),24)
	for i in 16:
		var turn := TAU*i/16.
		var p := Vector3(sin(turn),0.,cos(turn))
		var basis := Basis(Vector3.UP,turn)
		g.box(F.STONE,p*1.683+Vector3.UP*.042,Vector3(.659,.082,.196),F.GREY,basis)
		g.box(F.STONE,p*1.683+Vector3.UP*.083,Vector3(.652,.029,.158),F.WHITE,basis)
		g.box(F.STONE,p*1.551+Vector3.UP*.049,Vector3(.602,.029,.077),F.GREY,basis)

func _forecourt(g: F) -> void:
	# The three flights share the measured grade of the underlying walkable terrain.
	g.local()
	g.box(F.PAVING,Vector3(0,3.406,-9.),Vector3(21.37,.169,6.026),Color("837769"))
	g.solid(Vector3(0,3.401,-9.),Vector3(21.37,.166,6.026))
	for side in [-1.,1.]:
		g.box(F.STONE,Vector3(side*2.226,3.479,-9.),Vector3(.242,.054,6.01),F.WHITE)
		g.box(F.STONE,Vector3(side*10.53,3.46,-9.),Vector3(.30,.097,6.05),F.GREY)
		_gate_plinth(g, side*3.74, 2.49)
		_gate_plinth(g, side*9.60, 2.16)
		for i in 4:
			var z := -6.75-i*1.5
			g.box(F.STONE,Vector3(side*2.226,3.499,z),Vector3(.246,.018,.016),F.GREY)
	for i in range(-1,2):
		var x := i*6.75
		var width := 4.53 if i==0 else 3.07
		for j in 4:
			var h := (j+1)*.135
			var z := -12.25-j*.5
			F.Kit.solid(footbeds,Vector3(x,3.454+h,z),Vector3(width,.082,.502))
			g.box(F.STONE,Vector3(x,3.392+h,z),Vector3(width,.204,.525),F.WHITE.darkened(.021*j))
			g.box(F.STONE,Vector3(x,3.475+h,z+.237),Vector3(width+.036,.058,.091),Color("bcaf97"))
		for side in [-1.,1.]:
			var p := Vector3(x+side*(width*.5+.133),3.526,-11.85)
			var q := Vector3(p.x,4.079,-14.036)
			g.beam(F.STONE,p,q,.245,.132,F.GREY)
			g.beam(F.STONE,p+Vector3.UP*.061,q+Vector3.UP*.061,.246,.051,F.WHITE)

func _gate_plinth(g: F, center: float, width: float) -> void:
	# Sloped paving sheds water between the stair cheeks. Its crown follows
	# the same 0.54 m rise over 2 m as the physical ground below.
	var pitch := Basis(Vector3.RIGHT, atan(.27))
	g.box(F.PAVING, Vector3(center,3.695,-13.), Vector3(width,.132,2.093), F.PAVERS, pitch)
	g.box(F.BRICK, Vector3(center,3.80,-13.75), Vector3(width,.425,.78), Color("72675b"))
	g.solid(Vector3(center,3.812,-13.73), Vector3(width,.445,.82))
	var unit := width/3.
	for i in 3:
		var x := center + (i-1)*unit
		g.box(F.STONE, Vector3(x,4.0,-13.733), Vector3(unit-.008,.119,.862), F.GREY.lightened(i*.044))
		g.box(F.STONE, Vector3(x,3.938,-13.363), Vector3(unit-.006,.064,.167), Color("756951"))
