extends Node3D
## Sets, actors and physical lens. All coordinates are local metres on the
## existing terraced hall, south threshold z=4.5. The original Hall stays put.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Offering = preload("res://integration/embers/offering.gd")
const Figure = preload("res://integration/doorway/figure.gd")
const Weaver = preload("res://integration/embers/weaver.gd")
const Cup = preload("res://integration/embers/grounds/serving.gd")
const Eras = preload("res://world/sky/eras.gd")
const Wrist = preload("res://player/wrist.gd")
const Sample = preload("res://integration/embers/sample.gd")
const Stance = preload("res://integration/embers/stance.gd")
const WorkCoat = preload("res://integration/embers/work_coat.gd")
const Sleeves = preload("res://integration/embers/sleeves.gd")
const Workshop = preload("res://integration/embers/workshop.gd")
const West = preload("res://integration/embers/west.gd")
const Remnants = preload("res://integration/embers/remnants.gd")
const ThreadLine = preload("res://integration/embers/gold_thread.gd")
const Reverse = preload("res://integration/embers/rewind.gd")
const Incident = preload("res://integration/embers/incident.gd")
const Threshold = preload("res://integration/embers/grounds/threshold.gd")
const EastHouse = preload("res://integration/embers/grounds/weaving_house.gd")
const Raking=preload("res://integration/embers/grounds/raking.gd")
const Company=preload("res://integration/embers/grounds/company.gd")
const Echoes=preload("res://integration/embers/grounds/echoes.gd")
var eaves:=preload("res://integration/embers/ui/eaves.gd").new()
var rafter:=preload("res://integration/embers/jiashen/rafter.gd").new()
var shower:=preload("res://integration/embers/grounds/rain.gd").new()
var siege:=preload("res://integration/embers/jiashen/siege.gd").new()
var echoes:=Echoes.new()
var company:=Company.new()
var silk:=Raking.new()
var east := EastHouse.new()
const Carry=preload("res://integration/embers/grounds/carry.gd")
var carrying:=Carry.new()
const Paces=preload("res://integration/embers/grounds/paces.gd")
var paces:=Paces.new()
var court := Threshold.new()
var spool := Reverse.new()
var sunbeam := Incident.new()
var line: ThreadLine
var bodies := {}
var remnants: Remnants
var west: West
const BY_LAMP:=Vector3(3.473,0,1.541)
const START := Vector3(.24,0.,2.81)
const WOMAN := Vector3(-2.59,0.,-.29)
const DAWN := Vector3(-.628,0.,1.316)
const FIRST_WALK := Reverse.DAWN
const WORKER := Vector3(5.06,0.,-2.96)
const LOOM := Vector3(19.6,-3.162,10.53)
const GATE := Vector3(-7.39,0.,-1.29)
const LAMP := Vector3(2.91,1.28,.32)
const SOUTH := Vector3(0,0,10.24)
var m: Node3D
var eras: Eras
var room: Node3D
var offering: Offering
var rites:=preload("res://integration/embers/grounds/rites.gd").new()
var shop: Workshop
var cup:=preload("res://integration/embers/grounds/cup.gd").new()
var tea: Cup
var woman: Weaver
var worker: Figure
var panel: Sample
var stance := Stance.new()
var sleeves := Sleeves.new()
var work_coat := WorkCoat.new()
var beam: Node3D
var chips: Array[MeshInstance3D] = []
var light: OmniLight3D
var arms:=preload("res://integration/embers/grounds/hands.gd").new()
var hand: Wrist
var sleeve: MeshInstance3D
var camera: Camera3D
var landscape_far:float
var base: Node3D
var last_camera := ""
var returning:=false
var scene_time := 0.

func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"morning_shower",Vector4.ZERO)
	RenderingServer.global_shader_parameter_set(&"recollection_time",-1.)

func build(host: Node3D) -> void:
	m = host
	base = m.orbit
	camera = m.eye
	landscape_far=camera.far
	eras = Eras.new()
	add_child(eras)
	eras.build(m.game.get_node("World"),m.get_node("Marks"))
	# The cut stone is an interaction in the archived three-return version.
	eras.scar.hide()
	eras.hall.rear_screen.hide()
	eras.hall.rear_screen.collision_layer = 0
	room = K.pivot(self,"Recollection")
	offering = Offering.new()
	room.add_child(offering)
	offering.build()
	room.add_child(rites)
	rites.build()
	room.add_child(rafter)
	rafter.build()
	carrying.build(m,offering)
	room.add_child(paces)
	paces.build()
	room.add_child(east)
	east.build(m)
	silk.build(m,east.stands)
	shop = Workshop.new()
	room.add_child(shop)
	shop.build(m,LOOM)
	west = West.new()
	room.add_child(west)
	west.build(m)
	room.add_child(court)
	court.build(m)
	remnants = Remnants.new()
	add_child(remnants)
	remnants.build(m)
	tea = Cup.new()
	room.add_child(tea)
	tea.build(m)
	tea.activate(true)
	cup.setup(self)
	woman = Weaver.new()
	room.add_child(woman)
	woman.build("Weaver",Color("a3241d"),true)
	stance.build(woman)
	woman.bag.hide()
	worker = Figure.new()
	room.add_child(worker)
	worker.build("Carpenter")
	_boundary(woman,"woman",.209)
	_boundary(worker,"man",.217)
	_boundary(remnants.keeper,"self",.203)
	worker.position = WORKER
	worker.rotation.y = -.55
	panel = Sample.new()
	room.add_child(panel)
	panel.build(woman)
	sleeves.build(woman,panel)
	work_coat.bind_worker(worker,sleeves.arms[0].mesh)
	beam=preload("res://integration/embers/jiashen/ridge.gd").new()
	room.add_child(beam)
	beam.name="Ridge"
	beam.make()
	# Thin laths shed long slivers and shorter flakes. Each has a broken
	# edge, never a rectangular block at the end of a perfect saw cut.
	var ember:=K.finish(.12)
	for i in 46:
		var shard:=K.new()
		var length:=.042+.219*pow(absf(sin(i*12.85+.113)),2.4)
		var width:=minf(length*.198,.009+.014*absf(sin(i*5.)))
		var along:=Vector3.RIGHT*length
		var dark:=Color("502d22").darkened(.39*cos(i*41.))
		shard.rod(-.47*along,.28*along,width*.35,width*.72,dark,5)
		for side in [-1.,1.]:
			var at:Vector3=.18*along+Vector3.UP*width*side*.32
			shard.rod(at,along*(.45+.13*side*sin(i))+Vector3.UP*.83*width*side,.35*width,.0006,dark.lightened(.14 if side>0 else .0),4)
		chips.append(shard.attach(room,"Wood",ember))
	light = OmniLight3D.new()
	add_child(light)
	light.position = Vector3(-1.,2.71,1.81)
	light.light_color = Color("ffd9a3")
	light.light_specular = .37
	light.omni_range = 8.9
	light.light_volumetric_fog_energy = .18
	sunbeam.install(self)
	hand = Wrist.new()
	camera.add_child(hand)
	hand.build()
	arms.setup(self)
	preload("res://player/shuran_v11/fit.gd").equip(hand, arms.left, shop.loom.left, remnants.keeper.right)
	sleeve = Wrist.sleeve(camera,Wrist.CLOTH)
	for mesh in hand.find_children("*","MeshInstance3D",true,false)+[sleeve]:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hand.position = Vector3(.245,-.492,-.295)
	line = ThreadLine.new()
	camera.add_child(line)
	company.build(self)
	if not bodies.has(company.courier): _boundary(company.courier,"carrier",.311)
	room.add_child(shower)
	shower.build(self)
	add_child(siege)
	siege.setup(self)
	add_child(echoes)
	echoes.build(m,self)
	camera.add_child(eaves)
	eaves.mount()

func aim(pos: Vector3, target: Vector3, fov: float, shock := 0.) -> void:
	var shake := Vector3(cos(m.clock*75.),sin(m.clock*64.),0)*shock
	base.global_position = to_global(pos+shake)
	base.look_at(to_global(target))
	camera.transform = Transform3D.IDENTITY
	camera.fov = fov
	if last_camera!=m.state:
		base.reset_physics_interpolation()
		last_camera = m.state

func _boundary(actor: Node3D,id: String,r: float) -> void:
	var volume := StaticBody3D.new()
	add_child(volume)
	volume.set_meta("witness",id)
	volume.collision_mask = 0
	volume.collision_layer = 0
	var shape := CapsuleShape3D.new()
	shape.radius = r
	shape.height = 1.58
	K.collider(volume,Vector3.UP*.79,shape)
	bodies[actor] = volume

func _sees(p: Vector3, id := "") -> bool:
	var point := to_global(p)
	if camera.is_position_behind(point) or not camera.is_position_in_frustum(point):
		return false
	var vp := get_viewport().get_visible_rect()
	if not vp.grow(-vp.size.y*.035).has_point(camera.unproject_position(point)):
		return false
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position,point,5)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or hit.position.distance_to(point)<.137 or (not id.is_empty() and hit.collider.get_meta("witness","")==id)

func _lens(s:String,t:float,age:float) -> void:
	if m.exploring():
		if returning:
			var done:=smoothstep(.0,.44,age)
			if done>=1. or m.hud.reduce: returning=false
			else:
				# The body remains in place. Follow its live view on
				# the way out, so turning while stepping away stays responsive.
				var origin:=Transform3D(m.start_basis,to_global(m.start_position))
				if m.touring and not m.orbit.first_person:
					camera.global_transform=origin.interpolate_with(camera.global_transform,done)
					camera.fov=lerpf(m.start_fov,64.,done)
				else:
					base.global_transform=origin.interpolate_with(base.global_transform,done)
					camera.fov=lerpf(m.start_fov,m.orbit.lens,done)
		last_camera=s
		return
	var before:Vector3=m.start_position
	var shift:float=1. if m.hud.reduce or s in ["truth","title","history","siege"] else smoothstep(.0,.52,age)
	var shock:float=m.jolt*.064
	match s:
		"title":
			var drift:float=.0 if m.hud.reduce else sin(.104*m.clock)
			aim(Vector3(7.82+.158*drift,0.2+.028*drift,24.37-.11*drift),Vector3(-27.19+.071*drift,9.57,2.24),61.)
		"history","siege","truth":
			m.sequence.lens(s,age,shock)
		"collapse":
			var near_fire:=1.-smoothstep(5.,11.,before.distance_to(START))
			var end:=before+Vector3(0.,-.425,.17)
			var pos:=before.lerp(end,smoothstep(.71,1.91,age))
			var spot:=Vector3(0.,4.79-2.85*smoothstep(.83,1.825,age),.55+1.08*smoothstep(.1,1.88,age))
			if pos.distance_to(spot)<.44: spot.z-=1.
			aim(pos,spot,69.+4.*near_fire,shock+.015*age)
		"rewind":
			spool.lens(self,m.rebuild)
			return
		"unwind":
			spool.return_lens(self,m.rebuild)
			return
		"sip": cup.lens()
		"lifting":
			carrying.lean(age)
			return
		"setting":
			carrying.setting(age)
			return
		"print":
			var settle:=smoothstep(.0,2.86,age)
			aim(Paces.TURN+Vector3(1.26-.47*settle,2.718-.428*settle,-1.12+.262*settle),Paces.TURN+Vector3(.09,0,.15),62.)
		"book": aim(Remnants.BOOK+Vector3(.084,.791,-.42),Remnants.BOOK+Vector3(.0,-.01,-.018),49.)
		"trace":
			var rise:=smoothstep(.93,2.83,age)
			var gait:=smoothstep(2.,7.73,age)
			var seat:=Paces.TURN+Vector3(-.467,1.344,.566)
			# Let the eye follow up the actual stair. From an eye held on
			# the square the stone balustrade hides him just as he turns.
			var z:float=remnants.keeper.position.z
			var beyond:=maxf(.0,18.49-z)
			var follow_z:=20.974-beyond*smoothstep(.0,3.23,beyond)
			var rise_of_stair:float=clampf((17.33-follow_z)*.5,.0,3.165)
			var track:=Vector3(1.269+.77*rise-.98*smoothstep(1.,3.16,rise_of_stair),-1.49+rise_of_stair,follow_z)
			var face:=remnants.keeper.position+Vector3(.0,1.12+.14*gait,.0)
			var subject:Vector3=(Paces.TURN+Vector3(.04,.033,.057)).lerp(face,rise)
			aim(seat.lerp(track,rise),subject,lerpf(62.,46.,gait))
		"beam": arms.lift_lens()
		"today","end":
			# Same horizon as the last breath of the disappearing hall.
			var origin:=m.to_local(m.player.global_position)+Vector3.UP*1.61
			var walk:=smoothstep(.71,21.36,age) if not m.hud.reduce else .0
			var align:=smoothstep(.0,.49,walk)
			var eye_z:=lerpf(origin.z,6.57,walk)
			var height:=clampf((17.32-eye_z)*.5,.0,3.162)
			var here:=Vector3(lerpf(origin.x,.36,align),origin.y+height+.23*walk,eye_z)
			var bases:=Vector3(-.12,1.37,3.25).lerp(Vector3(2.19,.17,1.08),smoothstep(.28,.99,walk))
			aim(here,bases,67.-10.*walk)
		"restore","letgo":
			var p:Vector3=m.parting+Vector3.UP*1.61
			var a:float=m.rebuild
			var distance:=smoothstep(17.16,25.2,p.z)
			var high:=smoothstep(.063,.982,a)
			var target:=Vector3(.06,1.37+(5.46-distance*.81)*high,3.242-2.98*high)
			aim(p,target,67.+(4.46-distance*9.21)*high)
		"brocade": silk.lens(self)
		"thread":
			var close:=.0 if not m.ledger.data.woven else smoothstep(.31,1.79,shop.loom.return_age if shop.loom.finishing>=.0 else age)
			aim(LOOM+Vector3(-.038,1.415,.54)+Vector3(.054,.174,.201)*close,LOOM+Vector3(.061,.88,.156).lerp(Vector3(.004,.876,.31),close),39.+2.8*close)
	if shift<1.:
		base.global_position=to_global(before).lerp(base.global_position,shift)
		base.global_basis=Basis(m.start_basis.get_rotation_quaternion().slerp(base.global_basis.get_rotation_quaternion(),shift))
		camera.fov=lerpf(m.start_fov,camera.fov,shift)

func _carry(s:String) -> float:
	if s=="lifting": return clampf(m.age/.68,0.,1.)
	return 1. if s in ["bearing","setting"] else .0

func _people(s: String, t: float, dt: float, age: float, fold := 0.) -> void:
	# She comes from the curtain to greet us, then walks straight on
	# towards the south door. Never back her away from the tea.
	var greeting:=s=="wake"
	if greeting and m.state in ["rewind","unwind"]: age=.0
	var walking := smoothstep(.41,.86,age)*(1.-smoothstep(2.753,3.28,age)) if greeting else 0.
	var acting:bool=s in ["opening","gesture"]
	woman.visible=true
	worker.visible=true
	panel.active(acting)
	var u := t
	if acting: fold = 1.-smoothstep(.0,.117,u)
	var along:=smoothstep(.49,3.28,age)
	woman.position=WOMAN.lerp(DAWN,along) if greeting else WOMAN
	if greeting:
		woman.position.x+=.16*sin(PI*along)
		woman.position.z-=.168*sin(PI*along)
	woman.rotation.y = lerp_angle(atan2(DAWN.x-WOMAN.x,DAWN.z-WOMAN.z),.41,smoothstep(2.72,3.42,age)) if greeting else .1
	var seconds: float = u*5.35 if acting else (age if s=="wake" else m.clock)
	# Re-sample the same path in either direction. Do not integrate stride
	# while the player is holding the clock still or scrubbing backwards.
	woman.stride = clampf(age-.46,0.,2.83)*5.24
	woman.body.rotation.z = 0.
	woman.head.rotation.z = 0.
	woman.animate(seconds,0.,1.04*walking,0.,4.)
	worker.animate(seconds,dt,0.,0.,4.)
	if worker.visible:
		work_coat.pose()
	worker.position = WORKER
	worker.rotation.y = -.55
	if acting:
		panel.present(u,fold,m.ledger.data.n<2 and not m.ledger.data.woven)
		var walk := sin(PI*smoothstep(.234,.717,u))
		stance.solve(.32+TAU*1.24*smoothstep(.234,.717,u),walk,panel.lowering,.82*walk+.18*panel.lowering)
	else:
		woman.head.rotation.y = 0.
		stance.solve(woman.stride,walking,0.,sin(woman.stride)*walking)
	if woman.visible:
		woman.attend(s,seconds,acting,fold,camera.global_position)
		sleeves.pose(acting,sin(woman.stride)*walking,seconds,panel.lowering if acting else 0.,fold)

func _collapse(s: String, age: float) -> void:
	var falling:=s in ["kill","truth"]
	var a:=smoothstep(.02,1.68,age-(17.87 if s=="truth" else 0.)) if falling else .0
	var remembered:bool=s=="truth" and age>13.11 or m.state=="unwind" and m.coming==5
	var origin:=Vector3(-1.33,5.17,1.16) if remembered else Vector3(.0,5.712,.736)
	if m.state=="unwind" and remembered:
		origin=origin.lerp(Vector3(.0,5.712,.736),smoothstep(.23,.61,m.rebuild))
	var warn:=smoothstep(7.56,14.8,scene_time)
	beam.position=origin+Vector3(.27*sin(4.72*a),-4.31*a*a-.206*warn,1.59*a)
	beam.rotation=Vector3(.169*a,.12*a-.056,.266*(1.-a) if remembered else -.035*warn-.18*sin(a*3.41))
	var burn_at:=3.64 if m.state in ["history","opening","rewind","collapse","truth"] else 8.74
	if rafter.visible: burn_at=2.85
	if m.state=="unwind" and remembered:
		beam.rotation.z=lerpf(beam.rotation.z,-.035*warn,smoothstep(.23,.61,m.rebuild))
	beam.light(scene_time,smoothstep(burn_at,burn_at+4.87,scene_time))
	for i in chips.size():
		var p := chips[i]
		p.visible = falling and a>.09
		if p.visible:
			var u := clampf((a*2.6-float(i%13)*.064)/1.73,0.,1.)
			p.position = Vector3(3.13*sin(i*49.)+u*(.51*sin(i*2.)+.173*sin(i+u*4.)),5.732+.234*cos(i)-6.22*u*u,.76+1.34*cos(i*37.)+u*.37)
			if p.position.y<.035: p.visible=false
			p.rotation = Vector3(i+u*4.,u*6.,i+u*2.)

func _hands(s: String, dt: float) -> void:
	line.hide()
	arms.respond(s)
	# A gesture on the walking rig is handed back to the same body once
	# the visitor puts down a prop or leaves a close view.
	if m.touring and m.player.visual.has_method("set_reach"):
		var gesture:=.0
		if s=="day" and not m.orbit.first_person and m.day.reach_time>=.0:
			gesture=sin(PI*clampf(m.day.reach_time/.84,.0,1.))
		m.player.visual.set_reach(m.day.reach_point,gesture)
		if s=="day" and m.day.reach_time>=.0:
			m.day.reach_time+=dt
			if m.day.reach_time>.86: m.day.reach_time=-1.
	var ash := smoothstep(.28,8.,scene_time)*.62 if s!="letgo" else .0
	if s=="truth": ash=.9*smoothstep(.04,1.1,m.age)
	hand.form.pigment.set_shader_parameter("ash",ash*.63)
	arms.left.form.pigment.set_shader_parameter("ash",ash*.63)
	if m.grove.active:
		arms.cling()
		return
	if s=="day" and (m.player.swimming or m.player.swing>=0.):
		arms.outdoor()
		return
	if s=="beam": return
	if s=="sip":
		cup.hands()
		return
	if s=="truth" and m.age>=13.11:
		# A shallow breath, then the keeper covers his face as the joint gives way.
		hand.show()
		sleeve.show()
		var u:=smoothstep(17.93,19.26,m.age)
		var reach:=sin(PI*u)
		var rising:=smoothstep(13.3,15.42,m.age)
		hand.position=Vector3(.197,-.42,-.319).lerp(Vector3(.108,-.061,-.373),rising)+Vector3(-.027*reach,.032*reach-.062*u,-.024*reach)
		hand.rotation=Vector3(1.233-.307*u-.65*(1.-rising),.348+.089*reach,.318-.164*u)
		hand.pose(1.,.016+.471*smoothstep(.43,.87,u),maxf(.0,m.age-17.81))
		hand.remember(0,false,0.)
		for echo in hand.echoes: echo.hide()
		var tremor:float=sin(m.age*24.)*sin(u*PI)
		hand.shine.set_shader_parameter("glow",.021+reach*.073)
		hand.bell.basis=hand.basis.inverse()*Basis.from_euler(Vector3(-.44-.07*reach,.047,.041+.24*tremor))
		hand.form.bend(0,.131+.32*u,.137,.911,1.163,.661)
		hand.form.bend(3,.185+.29*u,-.041,1.127,1.292,.873)
		Wrist.Tailor.fasten(sleeve,Vector3(.287,-.416,-.087),hand)
		return
	var carry := _carry(s)
	var reaching:bool = carry>0. and (s!="setting" or m.age<1.04)
	hand.form.palm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if s=="thread" or reaching else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if reaching:
		arms.vessel(carry,s=="setting")
		return
	hand.visible = s in ["day","opening","collapse","beam","restore","after","letgo","rewind","unwind"] or s=="thread" and shop.loom.occupied_hands
	if m.touring and s=="day" and not m.orbit.first_person:
		hand.visible=false
	sleeve.visible = hand.visible
	if not hand.visible:
		return
	var amount := minf(1.,m.held*4.7)
	# The guard rests below the field of view. A reach starts with a
	# specific action and returns here without a permanent pointing hand.
	var target := Vector3(.245,-.492,-.295)
	var rot := Vector3(.135,.26,.12)
	var grip := .17
	if s in ["opening","collapse"]:
		amount=smoothstep(7.04,8.7,m.age) if s=="opening" else (1.-smoothstep(.0,.93,m.age))* (1. if m.coming==1 else smoothstep(.0,.32,m.age))
		target=target.lerp(Vector3(.145,-.097,-.451),amount)
		rot=Vector3(.135+.53*amount,.27,.12)
		grip=.17-.073*amount
	if s=="day" and (m.day.frozen or m.day.key!=""):
		amount=m.day.reversing
		target=Vector3(.205,-.221,-.421).lerp(Vector3(.158,-.121,-.453),amount)
		rot=Vector3(.64,.44,.12)
		grip=.163+.268*amount
	if s=="restore":
		amount=m.part.grip_motion
		target=Vector3(.208,-.237,-.41).lerp(Vector3(.173,-.119,-.425),amount)
		rot=Vector3(.74,.214,.094)
		# The bell and the opening fingers share the same completion edge.
		var loosen:=smoothstep(.0,.54,m.part.reached)
		target+=Vector3(-.009,.016,-.012)*loosen
		rot.z-=.082*loosen
		grip=.37+.45*amount-.282*loosen
	if s=="letgo":
		var loosen:=smoothstep(.0,.54,m.part.reached)
		amount=1.-smoothstep(.36,3.13,m.age)
		target=(Vector3(.173,-.119,-.425)+Vector3(-.009,.016,-.012)*loosen).lerp(Vector3(.241,-.495,-.306),1.-amount)
		rot=Vector3(.74,.214,.094-.082*loosen*amount)
		grip=.1+(.72-.282*loosen)*(1.-smoothstep(.0,.69,m.age))
	if s in ["rewind","unwind"]:
		amount = absf(m.reverse_speed)
		target = Vector3(.192,-.191,-.427).lerp(Vector3(.14,-.096,-.459),amount)
		rot = Vector3(.612,.366,.19-.21*amount)
		grip = .16+.326*amount
	if s=="day" and (m.day.reach_time>=0. or m.day.pat>.8):
		var u:=smoothstep(.0,.24,m.day.reach_time)*(1.-smoothstep(.33,.76,m.day.reach_time))
		var push:float=sin(PI*clampf((1.-m.day.pat)*5.06,.0,1.))
		amount=maxf(push,u)
		var reach:=Vector3(.137+.026*push,-.098-.026*push,-.525)
		if u>.0:
			var offset:=camera.to_local(m.day.reach_point)
			var aim:=offset.normalized()
			reach.x=clampf(.091+aim.x*.42,-.046,.27)
			reach.y=clampf(-.081+aim.y*.404,-.237,.061)
			reach.z=-clampf(offset.length()-.125,.341,.539)
			amount*=smoothstep(.25,.74,-aim.z)
		target=target.lerp(reach,amount)
		rot=rot.lerp(Vector3(.238,.276,-.154),amount)
		grip=.17+.083*u-.107*push
	if s=="thread":
		shop.loom.grip(hand,sleeve,m.age)
		return
	if s in ["day","after","opening"] and target.y<-.48:
		if m.age<.05 and hand.position.length()>.55:
			hand.position=target
		if hand.position.y<-.453:
			hand.position=target
			hand.hide()
			sleeve.hide()
			return
	hand.position = hand.position.lerp(target,1.-exp(-dt*17.))
	var rotation_target := Quaternion.from_euler(rot)
	hand.quaternion = hand.quaternion.slerp(rotation_target,1.-exp(-dt*20.))
	if s in ["rewind","unwind"] and hand.position.distance_squared_to(target)<.0000000004 and absf(hand.quaternion.dot(rotation_target))>.9999999:
		# Do not let sub-pixel interpolation noise move the cuff or sleeve
		# once the hand has settled at rest or at full tension.
		hand.transform = Transform3D(Basis(rotation_target),target)
	hand.pose(amount,grip,5.)
	hand.remember(0 if s=="after" else mini(2,m.ledger.chapter()),false,0.)
	Wrist.Tailor.fasten(sleeve,Vector3(.342,-.364,-.116),hand)
	if s=="day" and m.day.pat>.8 and m.day.press_weight>.0 and panel.visible:
		var pull:float=sin(PI*clampf((1.-m.day.pat)*5.06,.0,1.))
		line.wind(hand.joints[1].global_position,panel.to_global(panel.selvedge),8.*(1.-m.day.pat),pull*.47,pull*.78,.49)

func update(dt:float) -> void:
	var s:String=m.state
	var age:float=m.age
	var d:Dictionary=m.ledger.data
	var winding:bool=s in ["rewind","unwind"]
	var past:bool=winding or s in ["history","opening"] or s=="collapse" and m.coming==1
	var future:bool=s in ["today","end","after"]
	var fade:bool=s=="letgo"
	var constructing:=s=="restore" or fade
	var hours:float=m.day.time
	scene_time=hours-120.
	if past:
		match s:
			"rewind","unwind":
				spool.seek(m.rebuild)
				scene_time=spool.time
			"history": scene_time=Incident.OPEN_AT-(m.SceneText.INTRO-age)*.224
			"opening": scene_time=Incident.OPEN_AT+age*Incident.URGENCY
			"collapse": scene_time=age+Incident.END_AT
		hours=120.+scene_time
	elif s=="collapse":
		scene_time=Incident.END_AT+age
	elif s=="siege":
		scene_time=Incident.END_AT+maxf(.0,age-10.27)
	elif s=="trace":
		hours+=age*.74
		scene_time=hours-120.
	elif s=="truth":
		scene_time=10.12+minf(5.78,age*.86)+maxf(.0,age-9.)*.84
		hours=120.+scene_time
	var physical:=Incident.fraction(scene_time)
	var burning:=smoothstep(6.22,14.6,scene_time)
	if past:
		burning=smoothstep(3.25,6.01,scene_time)
		if winding:
			hours=120.*(1.-smoothstep(.57,.908,m.rebuild))
	if s=="truth": burning=1.
	if future or s in ["title","restore","letgo"]: burning=.0
	if d.n==3 and not past and s!="title":
		burning=smoothstep(9.3,16.2,scene_time)*.86 if m.day.impact_blocked else .25*smoothstep(5.89,7.05,scene_time)
	var stopped:bool=(not past or s=="unwind") and d.n!=4 and (m.day.impact_blocked or m.day.hooded)
	var era:=3 if future else (2 if fade else (1 if burning>.58 else 0))
	if eras.era!=era:
		eras.present(era)
		if era==3: eras.sky.exposure-=.08
	var closeup:bool=s in m.NEAR and s!="restore"
	eras.sky.close_view(camera.near if closeup else 0.)
	# Both fabric lenses settle against solids. The broad approach and
	# return still see the whole valley through the two workshop doors.
	var fabric_view:bool=s in ["brocade","thread"] and age>.62 and not m.game.economy
	var far_limit:=14. if fabric_view else landscape_far
	if camera.far!=far_limit: camera.far=far_limit
	var event_clock:=hours if not past else scene_time+3.38
	if s=="restore" or d.n==5 and s=="day": event_clock=m.day_age
	RenderingServer.global_shader_parameter_set(&"recollection_time",event_clock if not future and s!="title" else -1.)
	eras.cooled=Offering.DRAPE if stopped or m.day.press_weight>.13 else Vector3.INF
	eras.target=burning*.88
	eras.intensity=eras.target
	var smoke:=maxf(burning,smoothstep(.0,7.31,scene_time)*.49)
	sunbeam.light(self,smoke,not future and s!="title" and not fade,m.day.frozen or winding,hours,dt)
	siege.show_at(s,scene_time,dt)
	if s=="restore": m.part.record(eras)
	elif fade: m.part.light(eras,clampf(age/7.26,0.,1.))
	elif future: eras.sky.set_process(true)
	elif s=="title": eras.sky.set_process(false)
	eras.tick(dt,scene_time if not fade else age)
	eras.reveal(m.rebuild if constructing else (0. if future else 1.),not constructing and not future)
	room.visible=not future and (not constructing or m.rebuild>.284) and s!="title"
	shower.tick(s,dt)
	light.visible=room.visible
	offering.desk.collision_layer=4 if room.visible else 0
	offering.wall.collision_layer=4 if room.visible else 0
	rites.sample(room.visible,burning)
	tea.activate(room.visible)
	shop.apply(s,physical,room.visible,m.grip!="")
	west.apply(s,scene_time,room.visible,dt)
	court.update(s,dt,room.visible)
	east.update(room.visible)
	if room.visible: silk.tick(dt)
	remnants.apply(s,dt)
	paces.update(s if not m.touring else "")
	echoes.tick(s=="after",dt)
	if room.visible:
		var fire:=Incident.pressed_at(physical,true)
		if not past: fire*=1.-.93*m.day.press_weight
		rafter.sample(scene_time,stopped and d.n in [1,2],fire,m.day.air_offset)
		if stopped: fire=0.
		var removed:bool=d.moved and (not past or s=="unwind" and m.rebuild<.738)
		if offering.flame.cast: offering.flame.cast.shadow_enabled=not eras.sky.economy
		var assist:float=m.day.press_weight if s=="day" else .0
		offering.wind(scene_time,event_clock+m.day.air_offset,not stopped,past or d.n==1 and not d.woven)
		offering.silk.set_shader_parameter("compressed",assist)
		offering.sample(physical,fire,scene_time>.0,removed,scene_time,Incident.LENGTH*Incident.FIRST_FLAME,m.day.air_offset)
		if removed and carrying.anchor.is_finite(): carrying.placed()
		carrying.update(dt)
		if winding:
			if s=="unwind" and d.n==3 and m.rebuild<FIRST_WALK:
				company.sample(hours,scene_time,dt)
			elif m.rebuild>=FIRST_WALK:
				_people("wake",.0,0.,3.38+scene_time)
				company._worker(scene_time,scene_time)
			else:
				_people("opening",physical,0.,spool.actor_time)
				company._worker(scene_time,scene_time)
			company.passerby(hours,scene_time)
			_collapse("kill" if spool.fall_time>0. else "",spool.fall_time)
		else:
			company.sample(hours,scene_time,dt)
			if s=="siege" and age>10.27: _collapse("kill",age-10.27)
			else: _collapse("kill" if s=="collapse" else s,age)
		tea.model()
		if s!="sip": cup.rest()
		if s in ["restore","letgo"]:
			company.parting(s=="letgo")
		elif s=="truth":
			company.courier.hide()
			if not company.memory_pair():
				worker.hide()
				woman.hide()
				panel.active(false)
		panel.draw_edge(assist)
		company.sister_skin.weaver(self)
		var glance_time:float=event_clock+company.long_day if s!="restore" and not fade else m.clock
		company.sister_skin.speak(m.cast,glance_time,burning)
		company.elder_skin.speak(m.cast,glance_time,burning)
	m.player.people.clear()
	for actor in bodies:
		var body:StaticBody3D=bodies[actor]
		body.global_position=actor.global_position
		var present:bool=m.exploring() and actor.is_visible_in_tree() and room.visible
		body.collision_layer=4 if present else 0
		if present:
			var at:Vector3=actor.global_position
			var separation:=.73 if actor==woman else (.716 if actor==company.courier else .675)
			m.player.people.append(Vector4(at.x,at.y,at.z,separation))
			if actor==company.courier:
				var pail:Vector3=company.courier.bucket.global_position
				m.player.people.append(Vector4(pail.x,at.y,pail.z,.551))
	_lens(s,.0,age)
	eaves.drift(self,s=="title")
	_hands(s,dt)
