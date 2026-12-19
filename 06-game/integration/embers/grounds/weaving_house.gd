extends StaticBody3D
## Fictional temporary workroom, east of the dais. It is not part of the
## surveyed reconstruction. All interior furniture stands on one wood sill.
const F=preload("res://world/architecture/fabric.gd")
const K=preload("res://world/architecture/study.gd")
const Wood=preload("res://world/architecture/joinery.gd")
const Roof=preload("res://world/architecture/roofs.gd")
const Fit=preload("res://integration/embers/grounds/furnish.gd")
const CENTRE:=Vector3(21.24,-3.162,12.5)
const Light=preload("res://integration/embers/brocade/daylight.gd")
const Trestle=preload("res://integration/embers/brocade/trestle.gd")
# Preserve the west door and the loom. One deeper bay to the north
# leaves a continuous clear path between the two open doors.
const CORE:=Vector3(.23,0.,-1.26)
const HX:=3.81
const HZ:=4.86
const RACKS:=[Vector4(3.10,1.428,-1.29,-78.),Vector4(2.36,1.422,-4.18,-53.),
	Vector4(2.94,1.614,1.51,-114.),Vector4(-.156,1.907,-5.13,-19.)]
const GOLD:=Color("b78a4b")
const POST:=Color("69402b")
const LACQUER:=Color("4b2d23")
const GREEN:=Color("274744")
const BASE:=Color("202d2c")
const PLANK:=Color("815338")
const DYES:=[Color("bb5642"),Color("c28843"),Color("848956"),Color("467072"),Color("443e50"),Color("dac89d")]
var m:Node3D
var stands:Array[Trestle]=[]
var wall_glow:OmniLight3D
var rays:SpotLight3D
var dust:MultiMeshInstance3D
var shaft:MeshInstance3D
var passage:StaticBody3D

func build(host:Node3D) -> void:
	m=host
	name="EastLoom"
	position=CENTRE
	collision_layer=4
	collision_mask=0
	_roof()
	_frames()
	for i in RACKS.size():
		var stand:=Trestle.new()
		add_child(stand)
		stand.build(Trestle.Robe.TAGS[i],i,RACKS[i])
		stands.append(stand)
	_cases()
	_dyers()
	preload("res://integration/embers/brocade/notions.gd").fit(self)
	_daylight()
	dust=Light.build(self)
	shaft=Light.sunshaft(self)
	_outside()

func _roof() -> void:
	var crown:=K.pivot(self,"HippedRoof",CORE)
	crown.rotation.y=PI*.5
	var g:=F.new(crown)
	Roof.hip(g,3.702,HZ+.835,HX+.835,1.574,2.52)
	for section in [F.TILE,F.BRASS,F.LACQUER]:
		for batch in [g.parts[section],g.detail[section]]:
			var swatch:Color={F.TILE:Color("5c6460"),F.BRASS:Color("957046"),F.LACQUER:Color("644435")}[section]
			for j in batch.colors.size():
				batch.colors[j]=batch.colors[j].lerp(swatch,.87)
	g.flush()

func _window(g:F,p:Vector3,span:float,open:bool,front:bool) -> void:
	g.solid(p+Vector3.UP*1.69,Vector3(span,3.38,.148))
	g.box(F.BRICK,p+Vector3.UP*.278,Vector3(span,.556,.21),Color("6c6964"))
	g.box(F.HARDWOOD,p+Vector3.UP*.734,Vector3(span,.372,.148),POST)
	g.box(F.HARDWOOD,p+Vector3.UP*3.116,Vector3(span,.466,.14),LACQUER)
	if not open:
		g.box(F.PAPER,p+Vector3.UP*1.914,Vector3(span,1.992,.021),Color("c9a87b"))
	for y in [.47,.909,2.88,3.24]:
		g.box(F.HARDWOOD,p+Vector3.UP*y,Vector3(span,.115,.217),POST)
	g.box(F.LACQUER,p+Vector3.UP*.96,Vector3(span,.043,.28),GREEN)
	for i in 5:
		var u:=(i*.25-.5)*span
		g.box(F.HARDWOOD,p+Vector3(u,1.81,0),Vector3(.058,2.751,.148),LACQUER)
	for i in 4:
		var u:=((i+.5)*.25-.5)*span
		var dx:=span*.125
		g.box(F.LACQUER,p+Vector3(u,.703,.084),Vector3(dx*1.64,.227,.037),GREEN)
		for face in [-1.,1.]:
			g.box(F.BRASS,p+Vector3(u,.703,face*.105),Vector3(.072,.072,.014),GOLD,Basis(Vector3.BACK,PI*.25),true)
			for v in [-1.,1.]:
				g.box(F.HARDWOOD,p+Vector3(u+v*dx*.53,1.914,face*.031),Vector3(.023,1.91,.034),POST)
			for h in [1.155,1.408,2.424,2.663]:
				g.box(F.HARDWOOD,p+Vector3(u,h,face*.031),Vector3(dx*2,.028,.036),LACQUER)
			if front:
				g.box(F.HARDWOOD,p+Vector3(u,1.91,face*.032),Vector3(.028,1.87,.037),LACQUER)
			for j in [1.281,2.549]:
				g.box(F.LACQUER,p+Vector3(u,j,face*.044),Vector3(.151,.151,.033),GREEN,Basis(Vector3.BACK,PI*.25))
				g.box(F.BRASS,p+Vector3(u,j,face*.065),Vector3(.042,.042,.012),GOLD,Basis(Vector3.BACK,PI*.25),true)

func inside(p:Vector3) -> float:
	var q:=p-CENTRE-CORE
	return maxf(absf(q.x)-HX,absf(q.z)-HZ)

func _frames() -> void:
	var g:=F.new(self)
	g.local(CORE)
	g.block(F.BRICK,Vector3(0,-.102,0),Vector3(7.86,.137,9.96),F.GREY)
	g.solid(Vector3(0,-.042,0),Vector3(7.86,.084,9.96))
	var boards:=K.new()
	for j in 34:
		var d:=9.96/34.
		var z:=(j-16.5)*d
		var shade:=PLANK.darkened(.089*sin(j*37.)+.143)
		var seam:=.27+1.83*sin(j*3.92)
		boards.box(Vector3((seam-3.93)*.5,-.022,z),Vector3(3.928+seam,.045,d-.003),shade)
		boards.box(Vector3((seam+3.93)*.5,-.022,z),Vector3(3.928-seam,.045,d-.003),shade.darkened(.048))
		if j%2==0:
			for x in [-3.669,seam-.061,seam+.061,3.669]: g.rod(F.BRASS,Vector3(x,-.007,z),Vector3(x,.003,z),.009,.009,Color("3d3026"),6,true)
	var finish:=ShaderMaterial.new()
	finish.shader=preload("res://integration/embers/brocade/elm.gdshader")
	finish.set_shader_parameter("wood",F.Grain)
	boards.attach(self,"HandPlanedBoards",finish).position=CORE
	for i in 4:
		g.local(CORE,PI*.5*i)
		var wide:=i%2==0
		var span:=2.*HX/3. if wide else HZ*.5
		var z:=HZ if wide else HX
		var bays:=3 if wide else 4
		var entrance:=i in [0,3]
		var door:=1 if wide else 2
		for j in bays:
			var x:=(j-.5*bays)*span
			Wood.post(g,Vector3(x,0,z),3.48,.137)
			var centre:=x+span*.5
			if j!=door or not entrance:
				_window(g,Vector3(centre,0,z),span,i==1 or (i==0 and j==2) or (i==3 and j==3) or (i==2 and j==1),entrance)
			else:
				for k in [-1.,1.]:
					var at:=Vector3(centre+(span*.5-.168)*k,1.47,z+.19)
					g.block(F.HARDWOOD,at,Vector3(.092,2.89,.702),POST)
					for h in [-1.22,.0,1.241]:
						g.box(F.BRASS,at+Vector3.UP*h,Vector3(.118,.05,.694),GOLD)
			Wood.transom(g,Vector3(centre,3.162,z),span,.641)
			Wood.bracket(g,Vector3(x,3.333,z+.026),.507)
			for n in 9:
				var u:=x+(n+.5)*span/9.
				g.beam(F.HARDWOOD,Vector3(u,3.646,z+.823),Vector3(u,3.858,z-.624),.113,.115,POST)
				g.box(F.POLYCHROME,Vector3(u,3.645,z+.832),Vector3(.108,.118,.033),F.AZURE)
		g.box(F.LACQUER,Vector3(0,3.501,z+.34),Vector3(bays*span+.85,.164,.166),LACQUER)
	g.local(CORE)
	g.box(F.HARDWOOD,Vector3(0,3.791,0),Vector3(7.93,.127,9.972),PLANK)
	for i in 9:
		g.box(F.HARDWOOD,Vector3(0,3.585,(i-4)*1.215),Vector3(7.75,.342,.18),LACQUER)
	for i in 17:
		g.box(F.HARDWOOD,Vector3((i-8)*.477,3.67,0),Vector3(.065,.113,9.792),POST)
	g.flush()
	Fit.plaque(self,Vector3(.23,3.106,3.783),0.,"東織房",1.409,.495)
	Fit.plaque(self,Vector3(-3.77,3.106,-.045),-PI*.5,"東織房",1.364,.483)

func _cases() -> void:
	var g:=F.new(self)
	var spools:=K.new()
	var store:=Vector3(.0,0,-2.79)
	g.local(store,PI)
	# Wound weft bobbins and bolts, kept clear of both entrances.
	g.solid(Vector3(3.083,.922,1.127),Vector3(.705,1.844,3.831))
	for k in 4:
		var z:=-.706+k*1.187
		for x in [2.822,3.329]:
			g.box(F.HARDWOOD,Vector3(x,1.071,z),Vector3(.062,2.142,.069),POST)
			g.box(F.BRASS,Vector3(x,1.936,z),Vector3(.073,.066,.082),GOLD)
	for j in 5:
		var y:=.16+.462*j
		g.box(F.HARDWOOD,Vector3(3.077,y,1.076),Vector3(.721,.059,3.723),LACQUER)
		g.box(F.LACQUER,Vector3(2.711,y,1.076),Vector3(.016,.034,3.703),POST)
		if j==4: continue
		for i in 12:
			var z:=-.529+i*.2969
			var tint:Color=DYES[(i*5+j*3)%6]
			if (i+j)%7==0: continue
			if j==2:
				var a:=Vector3(2.97,y+.041,z)
				spools.rod(a,a+Vector3.UP*.285,.035,.035,F.TIMBER,9)
				for h in [.018,.236]:
					spools.rod(a+Vector3.UP*h,a+Vector3.UP*(h+.025),.11,.108,GOLD,16)
				for k in 8:
					var v:=.043+k*.0241
					spools.rod(a+Vector3.UP*v,a+Vector3.UP*(v+.025),.092,.096,tint.darkened(float(k%3)*.069),16)
			else:
				var a:=Vector3(2.693-.033*cos(i),y+.151,z)
				spools.rod(a,a+Vector3.RIGHT*.65,.115,.113,tint,19)
				for v in [.054,.48]:
					spools.rod(a+Vector3.RIGHT*v,a+Vector3.RIGHT*(v+.018),.118,.118,F.PALE,17)
				spools.rod(a-Vector3.RIGHT*.016,a+Vector3.RIGHT*.01,.036,.036,F.TIMBER,12)
				for r in [.057,.076,.104]:
					spools.ring(a-Vector3.RIGHT*.004,r,.003,tint.darkened(.31),Basis(Vector3.UP,PI*.5),17)
	g.flush()
	var coils:=spools.attach(self,"DyedSilk",K.finish(.025,.12))
	coils.rotation.y=PI
	coils.position=store
	K.shadow(self,Vector3(-3.047,.007,-3.83),Vector2(1.185,4.13))
	var skeins:=K.new()
	for n in 8:
		var x:=-3.33+.183*n
		var p:=Vector3(x,2.656,-5.964)
		skeins.rod(p,p+Vector3.BACK*.21,.021,.015,GOLD)
		for j in 7:
			var q:=p+Vector3(0,0,.093+.013*j)
			var v:=.71+.221*sin(n*2.)+.017*cos(j)
			var c:Color=DYES[(n+j/5)%6]
			skeins.cord([q+Vector3(-.035,.015,0),q+Vector3(.035,.015,.01),q+Vector3(.051,-.193,.01),q+Vector3(.058,-v,.03),q+Vector3(0,-v-.076,.053),q+Vector3(-.051,-v,.039),q+Vector3(-.062,-v*.54,.014),q+Vector3(-.035,.015,0)],.009,c,6)
	skeins.attach(self,"Skeins",K.finish(.025))

func _dyers() -> void:
	var g:=F.new(self)
	g.block(F.HARDWOOD,Vector3(-2.33,.715,2.802),Vector3(1.835,.102,.711),POST)
	g.solid(Vector3(-2.33,.366,2.802),Vector3(1.808,.724,.706))
	var details:=K.new()
	for s in [-1.,1.]:
		for j in [-1.,1.]:
			g.box(F.HARDWOOD,Vector3(-2.33+s*.783,.337,2.802+j*.28),Vector3(.092,.674,.087),POST)
		g.box(F.HARDWOOD,Vector3(-2.33,.208,2.802+s*.28),Vector3(1.686,.074,.066),LACQUER)
	for j in 3:
		var p:=Vector3(-2.967+.489*j,.766,2.918-.046*sin(j*5.))
		var col:Color=[Color("37483f"),Color("985631"),Color("689b94")][j]
		var scale_:float=[.97,1.098,.847][j]
		var radius:float=[.964,.922,1.125][j]
		details.loft([Vector3(.084,0,.084),Vector3(.141,.034,.141),Vector3(.169,.121,.169),Vector3(.127,.219,.127),Vector3(.106,.245,.106),Vector3(.113,.268,.113),Vector3(.088,.268,.088),Vector3(.09,.195,.09)],p,col,Basis.IDENTITY.scaled(Vector3(radius,scale_,radius)),.003,33)
		details.ring(p+Vector3.UP*.265*scale_,.111*radius,.009,Color("bfa579"),Basis(Vector3.RIGHT,PI*.5))
		details.rod(p+Vector3.UP*.132*scale_,p+Vector3.UP*.218*scale_,.109*radius,.092*radius,DYES[j],24)
		var u:=p+Vector3(.044,.245,.0)
		var handle:=u+Vector3(.099+.039*j,.137+.084*j,-.041*j)
		details.rod(p+Vector3(.024,.208*scale_,0),handle,.012,.008,F.TIMBER,11)
		details.oval(handle,Vector3(.013,.017,.013),Color("b78245"))
		for h in [0.,.009]:
			details.ring(p+Vector3.UP*(.106+h)*scale_,(.164+.33*h)*radius,.0031,Color("dcc791"),Basis(Vector3.RIGHT,PI*.5),26)
		K.shadow(self,p+Vector3.UP*.002,Vector2(.449,.387))
	g.flush()
	details.attach(self,"Glazes",K.finish(.011,.22))
	K.shadow(self,Vector3(-2.33,.008,2.802),Vector2(2.374,1.08))
	# A pole of drying silk on the south front frames the doorway.
	g=F.new(self)
	g.rod(F.HARDWOOD,Vector3(-3.39,2.742,4.026),Vector3(-1.565,2.742,4.026),.032,.032,POST)
	for x in [-3.28,-1.674]:
		g.rod(F.HARDWOOD,Vector3(x,2.742,3.58),Vector3(x,2.742,4.07),.037,.037,LACQUER)
	g.flush()
	for i in 3:
		Fit.sash(self,Vector3(-3.12+.601*i,2.743,4.03),Vector2(.547,1.491+.276*sin(8.*i)),[Color("b15a34"),Color("baa06d"),Fit.BLUE][i],0.,.82)

func _daylight() -> void:
	wall_glow=OmniLight3D.new()
	wall_glow.name="Bounce"
	add_child(wall_glow)
	wall_glow.position=Vector3(.18,2.52,-1.89)
	wall_glow.light_color=Color("ffe1bb")
	wall_glow.light_energy=.517
	wall_glow.omni_range=6.41
	wall_glow.light_specular=.171
	wall_glow.light_volumetric_fog_energy=.21
	rays=SpotLight3D.new()
	rays.name="EastWindow"
	add_child(rays)
	rays.position=Light.WINDOW-Light.SUNRISE*.305
	rays.look_at(to_global(Light.WINDOW-Light.SUNRISE*4.))
	rays.light_projector=Light.transom()
	rays.spot_range=10.17
	rays.spot_angle=23.7
	rays.spot_attenuation=.83
	rays.spot_angle_attenuation=.92
	rays.light_color=Color("ffdda9")
	rays.light_energy=2.54
	rays.light_volumetric_fog_energy=.118
	rays.shadow_enabled=true
	rays.shadow_bias=.01
	rays.shadow_normal_bias=.316
	rays.shadow_blur=.93

func _outside() -> void:
	passage=StaticBody3D.new()
	passage.name="ClothMarkers"
	passage.collision_mask=0
	add_child(passage)
	Fit.poles(passage,Vector3(-4.66,0,4.66),5.574,-.45,Fit.BLUE,true)
	Fit.poles(passage,Vector3(2.31,0,4.774),4.871,.112,Fit.BLUE,true)

func update(enabled:bool) -> void:
	visible=enabled
	collision_layer=4 if enabled else 0
	for rack in stands: rack.collision_layer=4 if enabled else 0
	passage.collision_layer=4 if enabled else 0
	if not enabled: return
	var place:=inside(m.to_local(m.eye.global_position))
	var near:=1.-smoothstep(3.2,12.,place)
	var sun:float=(1.-smoothstep(48.,102.,m.day.time))*(1.-m.studio.shower.overcast)
	var full:bool=not m.game.economy and near>.0 and sun>.0
	dust.visible=full
	shaft.visible=full
	if full: shaft.material_override.set_shader_parameter("warmth",near*sun)
	rays.visible=full
	rays.light_energy=25.6*near*sun
