extends Node3D
## West bay. The closing leaves and timber are separate Jolt bodies. The
## thread can arrest only the doors. The beam still follows the held input.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Palette = preload("res://world/materials/palette.gd")
const Fire = preload("res://integration/embers/hearth.gd")
const WINDOW := Vector3(-7.46,1.76,-4.112)
const OUTSIDE := Vector3(-7.46,1.72,-4.42)
const EDGE := .42
const PATH := -7.39
const DOOR_Z := -1.29
const START := Vector3(PATH,0,1.)
const END := -2.04
const LINTEL := Color("542619")
const JADE := Color("2c4c4c")
const COPPER := Color("c17b43")
const PAPER := Color("e6bd80")
var gate: AnimatableBody3D
var right_gate: AnimatableBody3D
const SOCKET:=Vector3(PATH+.746,1.184,DOOR_Z+.194)
var beam: AnimatableBody3D
var shell: StaticBody3D
var screen_parts:Array[MeshInstance3D]=[]
var needle: Node3D
var patch: Node3D
var hole: Node3D
const Windstop=preload("res://integration/embers/grounds/windstop.gd")
var shutter:=Windstop.new()
var inner: Node3D
var chip: Node3D
var trace: Node3D
var core: Node3D
var wake: MeshInstance3D
var flakes:=preload("res://integration/embers/grounds/cinders.gd").new()
var tail_point := WINDOW
var glint: OmniLight3D
var glow := ShaderMaterial.new()
var pulp := ShaderMaterial.new()
var trail := ShaderMaterial.new()
var flame: Fire
var pin_time := 0.
var last := ""
var host: Node3D

static func trajectory(t: float) -> Vector3:
	var delta := t-.42
	# One smooth path, sampled by the object, the light and the paper.
	# Air slows the tumbling coal after it lifts off the brazier.
	var v := maxf(0.,-delta/EDGE)
	return WINDOW+Vector3(1.34*delta,-1.65*delta-1.37*delta*delta,2.73*delta)+Vector3(-3.94,-.68,-2.26)*v*v

func _moving(label: String) -> AnimatableBody3D:
	var body := AnimatableBody3D.new()
	body.name = label
	body.sync_to_physics = false
	body.collision_layer = 4
	body.collision_mask = 0
	add_child(body)
	return body

func build(owner_node: Node3D) -> void:
	host = owner_node
	shell = StaticBody3D.new()
	shell.name = "Windbreak"
	shell.collision_layer = 4
	shell.collision_mask = 0
	add_child(shell)
	_divider()
	_mechanism()
	_window()
	_spark()

func _divider() -> void:
	var g := F.new(shell)
	for extent in [[-9.49,-8.62],[-6.16,-2.06]]:
		var w: float = extent[1]-extent[0]
		var x: float = extent[0]+w*.5
		g.block(F.HARDWOOD,Vector3(x,2.85,DOOR_Z),Vector3(w,5.70,.153),LINTEL)
		var n := ceili(w/.64)
		for j in n:
			var u: float = extent[0]+(j+.5)*w/n
			g.box(F.LACQUER,Vector3(u,2.19,DOOR_Z+.068),Vector3(w/n-.029,4.36,.053),F.DARK)
			g.box(F.HARDWOOD,Vector3(u,2.61,DOOR_Z-.08),Vector3(w/n-.024,3.71,.041),Color("582718"))
			g.box(F.BRASS,Vector3(u,3.68,DOOR_Z-.11),Vector3(.103,.103,.027),COPPER,Basis(Vector3.BACK,PI*.25))
	g.block(F.HARDWOOD,Vector3(-2.046,2.74,-2.94),Vector3(.19,5.48,3.29),Color("68331e"))
	g.block(F.LACQUER,Vector3(-3.81,2.39,-4.31),Vector3(3.56,4.78,.121),F.DARK)
	for j in 16:
		g.box(F.HARDWOOD,Vector3(-3.81+(j-7.5)*.211,2.19,-4.22),Vector3(.196,4.34,.047),LINTEL)
	for h in [.16,1.12,3.4,4.02]:
		g.box(F.LACQUER,Vector3(-2.046,h,-2.94),Vector3(.214,.132,3.29),F.DARK)
		g.box(F.LACQUER,Vector3(-3.81,h,-4.18),Vector3(3.56,.14,.102),F.RED)
	for sign_x in [-1.,1.]:
		var x: float = PATH+sign_x*1.216
		g.rod(F.HARDWOOD,Vector3(x,.03,DOOR_Z),Vector3(x,4.76,DOOR_Z),.091,.087,LINTEL,16)
		for h in [.13,1.13,2.45,3.28,3.77]:
			g.rod(F.BRASS,Vector3(x,h,DOOR_Z),Vector3(x,h+.052,DOOR_Z),.104,.104,COPPER,18)
	g.box(F.POLYCHROME,Vector3(-5.81,4.54,DOOR_Z),Vector3(7.47,.576,.38),JADE)
	g.box(F.HARDWOOD,Vector3(PATH,3.868,DOOR_Z),Vector3(2.57,1.33,.19),LINTEL)
	for j in 12:
		for y in [3.51,3.94]:
			g.box(F.LACQUER,Vector3(PATH+(j-5.5)*.2,y,DOOR_Z+.115),Vector3(.19,.19,.064),F.RED,Basis(Vector3.BACK,PI*.25))
	for h in [3.19,3.68,4.22]:
		g.box(F.BRASS,Vector3(PATH,h,DOOR_Z),Vector3(2.51,.046,.31),COPPER)
	g.flush()

func _mechanism() -> void:
	gate = _moving("WestLeaf")
	right_gate = _moving("EastLeaf")
	var g:F
	for s in [-1.,1.]:
		var leaf:=gate if s<0. else right_gate
		g=F.new(leaf)
		var x: float = s*.585
		g.box(F.HARDWOOD,Vector3(x,.553,0),Vector3(1.15,1.106,.133),F.DARK)
		g.box(F.HARDWOOD,Vector3(x,2.997,0),Vector3(1.15,.282,.133),F.DARK)
		for n in [-1.,1.]:
			g.box(F.HARDWOOD,Vector3(x+n*.518,2.,0),Vector3(.111,2.19,.122),F.DARK)
		for side in [-1.,1.]:
			var z: float = side*.076
			g.box(F.PAPER,Vector3(x,2.558,z),Vector3(.918,.605,.028),PAPER)
			for j in 6:
				var u := x+(j-2.5)*.184
				g.box(F.HARDWOOD,Vector3(u,1.99,z*1.44),Vector3(.028,1.823,.033),LINTEL)
			for j in 9:
				g.box(F.HARDWOOD,Vector3(x,1.99+(j-4)*.217,z*1.44),Vector3(.931,.029,.033),LINTEL)
			for h in [.17,1.03,2.99]:
				g.box(F.LACQUER,Vector3(x,h,z),Vector3(1.157,.124,.156),F.RED)
				g.box(F.BRASS,Vector3(x,h+.022,z*2.04),Vector3(1.124,.012,.012),F.GOLD)
			g.box(F.LACQUER,Vector3(x,.603,z),Vector3(.883,.634,.047),LINTEL)
			g.box(F.BRASS,Vector3(x,.613,z*1.4),Vector3(.206,.206,.032),COPPER,Basis(Vector3.BACK,PI*.25))
		g.solid(Vector3(x,1.58,0),Vector3(1.165,3.16,.161))
		g.flush()
		var metal := K.new()
		metal.ring(Vector3(.123*s,1.045,.192),.085,.013,F.GOLD)
		metal.oval(Vector3(.123*s,1.13,.176),Vector3(.037,.051,.03),F.GOLD)
		metal.attach(leaf,"Pull",K.finish(.14,.7))
	var rails:=F.new(self)
	for side in [-1.,1.]:
		var post:=Vector3(PATH+side*1.261,1.293,DOOR_Z+.233)
		rails.box(F.LACQUER,post,Vector3(.139,2.583,.184),Color("712b1a"))
		for h in [.22,1.17,2.407]:
			rails.box(F.BRASS,Vector3(post.x,h,post.z),Vector3(.173,.077,.215),Color("7b572d"))
		rails.box(F.BRASS,Vector3(post.x,1.97,post.z+.14),Vector3(.189,.113,.412),Color("85633a"))
	rails.box(F.LACQUER,SOCKET+Vector3(.31,0.,0.),Vector3(.617,.156,.137),Color("5e2c1d"))
	rails.box(F.BRASS,SOCKET+Vector3(.101,0.,.058),Vector3(.27,.147,.045),Color("78462d"))
	rails.flush()
	beam = _moving("FallenBeam")
	g = F.new(beam)
	g.block(F.HARDWOOD,Vector3.ZERO,Vector3(2.82,.48,.431),Color("512615"))
	for x in [-1.13,-.68,.68,1.13]:
		g.box(F.BRASS,Vector3(x,0,0),Vector3(.085,.495,.449),Color("55412f"))
		g.rod(F.BRASS,Vector3(x,0,.216),Vector3(x,0,.242),.034,.032,F.GOLD)
	g.flush()
	var holds:=K.new()
	for x in [-.263,.263]:
		holds.rod(Vector3(x-.119,-.156,.263),Vector3(x+.119,-.156,.263),.024,.024,COPPER,14)
		holds.rod(Vector3(x-.058,-.156,.263),Vector3(x+.058,-.156,.263),.026,.026,Color("463021"),14)
		for sign_x in [-1.,1.]:
			var xx:float=x+.119*sign_x
			holds.rod(Vector3(xx,-.156,.212),Vector3(xx,-.156,.263),.031,.023,COPPER,10)
			holds.oval(Vector3(xx,-.156,.263),Vector3(.025,.027,.027),COPPER)
	holds.attach(beam,"LiftingBars",K.finish(.054,.43))
	needle = K.pivot(self,"Needle")
	var pin := K.new()
	pin.rod(Vector3(-.208,.12,.051),Vector3(.207,-.119,0),.014,.003,F.GOLD,14)
	pin.ring(Vector3(-.224,.129,.053),.029,.006,F.GOLD)
	pin.cord([Vector3(-.23,.129,.056),Vector3(-.25,.097,.064),Vector3(-.22,-.061,.11),Vector3(-.33,-.206,.142)],.008,Color("e84a19"))
	pin.attach(needle,"Gilt",K.finish(.89,.63))
	var eye := K.new()
	eye.ring(Vector3(0,0,0),.096,.014,COPPER)
	eye.ring(Vector3(0,0,.005),.066,.004,F.GOLD)
	eye.attach(self,"NeedleEye",K.finish(.43,.42)).position = SOCKET+Vector3(0.,0.,.12)

func _window() -> void:
	var before:=shell.get_child_count()
	var g := F.new(shell)
	# The outer screen is removed from the real rear wall. The bay is
	# recessed by 39 cm, with a sill wide enough to catch the ash.
	var wall := Vector3(-7.60,0,-4.49)
	g.block(F.LACQUER,wall+Vector3.UP*3.87,Vector3(3.06,1.42,.24),F.RED)
	g.block(F.HARDWOOD,wall+Vector3.UP*.196,Vector3(3.10,.392,.26),LINTEL)
	for h in [.363,3.14,3.93,4.31]:
		g.box(F.LACQUER,wall+Vector3.UP*h,Vector3(3.21,.122,.36),F.DARK)
		g.box(F.BRASS,wall+Vector3(0,h+.036,-.186),Vector3(3.20,.012,.014),COPPER)
	for i in 9:
		g.box(F.POLYCHROME,wall+Vector3((i-4)*.331,3.551,-.14),Vector3(.305,.57,.047),JADE)
		g.box(F.BRASS,wall+Vector3((i-4)*.331,3.551,-.17),Vector3(.137,.137,.018),COPPER,Basis(Vector3.BACK,PI*.25))
	for h in [.30,3.205]:
		g.box(F.HARDWOOD,Vector3(-7.595,h,-4.352),Vector3(3.08,.184,.682),LINTEL)
	for side in [-1.,1.]:
		var u: float = side
		g.block(F.LACQUER,Vector3(-7.58+1.49*u,1.75,-4.34),Vector3(.192,2.98,.62),F.RED)
		var rib := WINDOW+Vector3(1.378*u,0,-.074)
		g.box(F.HARDWOOD,rib,Vector3(.122,2.82,.216),LINTEL)
		for i in 4:
			var pitch := (.306+.31*i)*u
			g.box(F.LACQUER,WINDOW+Vector3(pitch,0,-.041),Vector3(.046,2.72,.065),F.DARK)
			g.box(F.LACQUER,WINDOW+Vector3(0,pitch,-.044),Vector3(2.78,.045,.067),F.DARK)
			for j in [-1.,1.]:
				g.box(F.BRASS,WINDOW+Vector3(pitch,j*1.236,-.09),Vector3(.063,.063,.024),COPPER,Basis(Vector3.BACK,PI*.25))
		g.box(F.HARDWOOD,WINDOW+Vector3(u*1.424,0,.011),Vector3(.144,2.92,.186),LINTEL)
		g.box(F.HARDWOOD,WINDOW+Vector3(0,1.352*u,.014),Vector3(2.92,.137,.186),LINTEL)
		for i in 4:
			var x := (.306+.31*i)*u
			g.box(F.HARDWOOD,WINDOW+Vector3(x,0,.047),Vector3(.038,2.661,.064),LINTEL)
			g.box(F.HARDWOOD,WINDOW+Vector3(0,x,.043),Vector3(2.784,.046,.054),LINTEL)
			for j in 6:
				if j==0 and i==0:
					continue
				var y := (j-2.5)*.424
				g.box(F.HARDWOOD,WINDOW+Vector3(x,y,.075),Vector3(.072,.072,.029),F.RED,Basis(Vector3.BACK,PI*.25))
	g.box(F.LACQUER,WINDOW+Vector3(0,-1.533,.0),Vector3(2.91,.38,.146),F.DARK)
	g.solid(WINDOW-Vector3.UP*.12,Vector3(2.91,3.22,.086))
	g.flush()
	for i in range(before,shell.get_child_count()):
		var child:=shell.get_child(i)
		if child is MeshInstance3D and not String(child.name).begins_with("Paper"): screen_parts.append(child)
	# Both versions are the same surface. Use the real paper for a backlit
	# impression, leaving depth intact for the wood and the copper shutter.
	var paper := K.new()
	paper.quad(Vector3(-1.422,-1.355,0),Vector3(1.422,-1.355,0),
		Vector3(1.422,1.355,0),Vector3(-1.422,1.355,0),Color.WHITE)
	pulp.shader = preload("res://integration/embers/transmission.gdshader")
	pulp.set_shader_parameter("pulp",Palette.noise_texture())
	patch = paper.attach(self,"WindowPaper",pulp)
	patch.position = WINDOW+Vector3.BACK*.021
	hole = patch.duplicate() as MeshInstance3D
	hole.name = "CharredPaper"
	add_child(hole)
	hole.hide()
	add_child(shutter)
	shutter.position=WINDOW
	shutter.assemble()
	var fabric := K.new()
	for i in 33:
		var p := Vector3(.025*i-.41,0,.047*cos(i*.57))
		var q := Vector3(.025*(i+1)-.41,0,.047*cos((i+1)*.57))
		fabric.quad(p,q,q+Vector3.UP*3.39,p+Vector3.UP*3.39,Color("98261a").lightened(.027*sin(i*.54)))
		for h in [.095,.13,2.97]:
			fabric.rod(p+Vector3.UP*h,q+Vector3.UP*h,.007,.007,COPPER,6)
	inner = fabric.attach(self,"InnerDrape",K.finish(.12))
	inner.position = Vector3(WINDOW.x+.858,.05,WINDOW.z+.56)
	flame = Fire.new()
	add_child(flame)
	flame.position = inner.position+Vector3(-.25,0,.134)
	flame.build(2.54,1.21,2.94)
	var wreckage := K.new()
	wreckage.box(Vector3.ZERO,Vector3(.325,.047,.193),Color("2b1812"),Basis(Vector3.UP,.31))
	for i in 12:
		var p := Vector3(.031*i-.172,.022,.04*cos(i))
		wreckage.rod(p,p+Vector3(.051,.01,.015),.011,.003,Color("f47230") if i%3 else Color("962715"),6)
	chip = wreckage.attach(self,"Husk",K.finish(.78))
	chip.position = trajectory(1.)
	chip.position.y = .057
	K.shadow(chip,Vector3(0,-.033,0),Vector2(.584,.412))

func _spark() -> void:
	trace = K.pivot(self,"FirebrandPath")
	glow.shader = preload("res://integration/embers/spark.gdshader")
	var spark := K.new()
	spark.loft([Vector3(.005,-.068,.003),Vector3(.021,-.031,.009),
		Vector3(.026,-.012,.014),Vector3(.032,.015,.016),Vector3(.014,.037,.012),
		Vector3(.002,.049,.002)],Vector3.ZERO,Color.WHITE,Basis.IDENTITY,.19,9)
	core = spark.attach(trace,"Firebrand",glow)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glint = OmniLight3D.new()
	glint.omni_range = .644
	glint.light_color = Color("ff9742")
	glint.light_specular = .4
	glint.light_volumetric_fog_energy = .0
	core.add_child(glint)
	trail.shader = preload("res://integration/embers/wake.gdshader")
	var streak := QuadMesh.new()
	streak.subdivide_width = 33
	streak.material = trail
	wake = MeshInstance3D.new()
	wake.name = "CoolingWake"
	wake.mesh = streak
	wake.position = WINDOW
	wake.extra_cull_margin = 7.
	wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trace.add_child(wake)
	trace.add_child(flakes)
	flakes.assemble()

func witness() -> Vector3:
	var point := core.position
	if point.z<WINDOW.z:
		point.z = WINDOW.z+.021
	return point

func _screen_time(u: float, at_plate: bool) -> void:
	var point := trajectory(u)
	var delta := u-.42
	var strength := (1.-smoothstep(.0,.042,delta))*(.70+.30*smoothstep(.0,.42,u))
	var track := true
	var projected := point-WINDOW
	# A sliding plate stops the firebrand outside. Only a diffuse edge can
	# be seen through the neighbouring sheet, never an interior wake.
	if at_plate:
		strength *= 1.-smoothstep(.315,Windstop.HIT,u)
	pulp.set_shader_parameter("source_m",projected)
	pulp.set_shader_parameter("tangent_xy",Vector2(1.34,-1.65-2.74*delta).normalized())
	pulp.set_shader_parameter("penetration",delta)
	pulp.set_shader_parameter("transmission",strength*(1. if track else .62))
	pulp.set_shader_parameter("contrast",1. if track else .0)
	core.position = point
	core.visible = u<.976 and (not at_plate or u<Windstop.HIT)
	wake.visible = core.visible and u>.005
	if not core.visible:
		return
	var velocity := (trajectory(u+.001)-trajectory(u-.001)).normalized()
	core.basis = Basis(Quaternion(Vector3.UP,velocity))*Basis(Vector3.UP,u*42.)
	glow.set_shader_parameter("moment",u)
	glint.light_energy = (.68+.12*sin(u*77.))*(1.-smoothstep(.88,1.,u)*.68)
	var past := maxf(0.,u-lerpf(.018,.051,smoothstep(.05,.52,u)))
	tail_point = trajectory(past)
	var midpoint := trajectory((u+past)*.5)
	trail.set_shader_parameter("moment",u)
	trail.set_shader_parameter("head",projected)
	trail.set_shader_parameter("handle",2.*midpoint-.5*(tail_point+point)-WINDOW)
	trail.set_shader_parameter("root",tail_point-WINDOW)

func apply(s:String,seconds:float,active:bool,dt:float) -> void:
	shell.collision_layer=4 if active else 0
	gate.collision_layer=4 if active else 0
	right_gate.collision_layer=gate.collision_layer
	beam.collision_layer=0
	if not active: return
	var d:Dictionary=host.ledger.data
	var was:=pin_time
	pin_time=minf(1.27,pin_time+dt) if d.pinned else 0.
	var y:=smoothstep(.49,1.22,pin_time) if d.pinned else 0.
	if d.crossed: y=1.
	if was<.504 and pin_time>=.504 and s=="beam":
		host.sound(&"latch",to_global(SOCKET),.74)
		host.sound(&"hinge",to_global(SOCKET),.55)
		host.jolt=.091
	var x:=1.223*y
	gate.position=Vector3(PATH-x,0.,DOOR_Z-.19*y)
	right_gate.position=Vector3(PATH+x,0.,DOOR_Z-.19*y)
	needle.visible=d.pinned
	var put:=smoothstep(.22,.613,pin_time)
	needle.position=SOCKET+Vector3(.0,.0,.143)+Vector3(-.342,-.202,.264)*(1.-put)
	needle.rotation=Vector3(-.35*(1.-put),-.34*(1.-put),.17*(1.-put))
	beam.visible=d.n==3 or d.pinned or seconds>3.
	if beam.visible:
		var lift:float=smoothstep(.0,1.,host.lift)
		var jerk:float=sin(host.lift*PI)*.022*sin(host.held*21.)
		var rest:float=(1.-smoothstep(.0,.29,host.day.escape_age))*.065 if d.crossed else .0
		beam.position=Vector3(PATH,.492+1.793*lift+rest+jerk,DOOR_Z+.46)
		beam.rotation=Vector3(.021,.0,(1.-lift)*-.062+jerk*.72)
		beam.collision_layer=4
	var stopped:bool=host.day.impact_blocked and seconds>=Windstop.HIT*5.
	var cold:bool=host.day.hooded
	var u:=clampf(seconds*.2,.0,1.)
	trace.visible=seconds>=0. and not cold
	patch.visible=seconds<2.1 or stopped or cold
	hole.visible=not patch.visible
	chip.visible=seconds>=4.9 and hole.visible
	host.day.just_closed=move_toward(host.day.just_closed,float(d.shutter),dt*2.8)
	shutter.play(host.day.just_closed,seconds,stopped and not cold)
	pulp.set_shader_parameter("shutter",host.day.just_closed)
	inner.visible=true
	var heat:=smoothstep(3.38,3.76,seconds) if not stopped and not cold else .0
	flame.sample(seconds,heat,3.38,host.day.air_offset)
	if trace.visible:
		flakes.sample(self,seconds,Windstop.HIT*5. if stopped else 4.78)
		_screen_time(minf(Windstop.HIT+.001,u) if stopped else u,stopped or u<Windstop.HIT and d.shutter)
	else:
		pulp.set_shader_parameter("transmission",0.)
		pulp.set_shader_parameter("penetration",-1.)
	if last!=s:
		gate.reset_physics_interpolation()
		right_gate.reset_physics_interpolation()
		beam.reset_physics_interpolation()
		last=s
