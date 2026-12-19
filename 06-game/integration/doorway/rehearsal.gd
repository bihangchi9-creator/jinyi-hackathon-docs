extends RefCounted
## Local V5 integration fallback until Trial is mounted. Drives only the replaceable stage.
const Loom = preload("res://integration/doorway/loom.gd")
const Rack = preload("res://integration/doorway/rack.gd")
const Rig = preload("res://integration/doorway/rigging.gd")
const Figure = preload("res://integration/doorway/figure.gd")
const K = preload("res://world/architecture/study.gd")
const Cup = preload("res://integration/doorway/teacup.gd")
var tea: Cup
const FIRST := [&"opening",&"warning",&"morning",&"weave",&"carry",&"flame",&"hoist",&"cross",&"knock",&"repeat",&"playback",&"switch",&"leave",&"wedge",&"outside",&"again",&"third",&"recross"]
const B := Vector3(-4.83,0,.01)
const C := Vector3(4.45,0,.185)
const IN := Vector3(-.812,0,3.12)
const OUT := Vector3(-1.03,0,6.51)
const SAFE := Vector3(1.05,0,6.51)
var m: Node3D
var loom: Loom
var rack: Rack
var rig: Rig
var a: Figure
var b: Figure
var curtain: Node3D
var strip: Node3D
var carry_wedge: Node3D
var hint := ""
var feedback: CanvasLayer
var result := ""
var life := 0.
var steering := false
var goal := 0.
var work := 0.
var slide := 0.
var hook := 0
var seat := 0.
var grasp := &""
var start := Vector3.ZERO
var pass_line := 0
var path := 0
var walked := 0.
var delay := 0.
var first := false
var second := false
var force := 0.
var escape := 0.
var aim := false
var observed := false
var struck := 0
var movement := Vector2.ZERO
var on_screen := false
var old_hand := false
var old_lift := 0.
var lit := 0.
var sample_age := 0.
var knock_count := 0
var retracing := false

func build(owner: Node3D) -> void:
	m = owner
	rig = m.rig
	feedback = m.feedback
	a = m.weaver
	b = m.carpenter
	loom = Loom.new()
	rack = Rack.new()
	loom.name = "Loom"
	rack.name = "Trestle"
	m.add_child(loom)
	m.add_child(rack)
	loom.transform = m.get_node("Marks/B").transform
	rack.transform = m.get_node("Marks/C").transform
	loom.build()
	rack.build(m)
	tea = Cup.new()
	m.add_child(tea)
	tea.build(m)
	var peg := K.new()
	peg.box(Vector3(0,0,.089),Vector3(.114,.06,.381),Color("ecb36a"))
	for z in [-.081,.246]:
		peg.box(Vector3(0,0,z),Vector3(.122,.073,.024),Rig.IRON)
	carry_wedge = peg.attach(m,"WedgeInHand",K.finish(.19))
	var panel := K.new()
	for i in 36:
		var p := Vector3(-1.263+i*.018,0,sin(i*.4)*.021)
		panel.rod(p,p+Vector3.DOWN*1.81,.012,.012,Color("a84629") if i%8!=0 else Color("e9be6e"),6)
	curtain = panel.attach(m,"Roll",K.finish(.11))
	curtain.position = Vector3(0,3.42,4.61)
	var tail := K.new()
	tail.cord([Vector3(-.81,.029,4.49),Vector3(-.736,.032,5.13),Vector3(-.81,.023,5.44),Vector3(-.93,.026,5.46)],.021,Color("cf3e22"))
	strip = tail.attach(m,"TieOff",K.finish(.19))
	activate(false)
	carry_wedge.hide()

func activate(on: bool) -> void:
	tea.activate(false)
	loom.activate(on)
	rack.activate(on)
	curtain.visible = on and not first
	strip.visible = on and first
	if not on:
		carry_wedge.hide()
		old_hand = false

func begin() -> void:
	first = false
	second = false
	retracing = false
	delay = 0.
	escape = 0.
	lit = 0.
	life = 0.
	observed = false
	old_hand = false
	pass_line = 0
	path = 0
	carry_wedge.hide()
	loom.reset()
	rack.reset()
	activate(true)
	curtain.scale.y = 1.
	m.guard.hide()
	m.blocker.collision_layer = 0
	m.eras.cooled = Vector3.INF
	m.eras.intensity = 1.
	m.light.light_energy = 1.24
	m.eras.present(1)
	m.hand.show()
	a.hide()
	b.hide()
	a.bag.visible = false
	slide = 0.
	hook = 0
	seat = 0.
	rig.set_load(0.,0.,Vector3.ZERO)
	rig.steer(0.,0.)
	rig.beam.position.y = 4.88
	rig.beam.rotation.z = 0.
	m.place("A",PI,-.15)
	m._change(&"opening")

func reset_grasp() -> void:
	if grasp==&"shuttle":
		loom.cancel()
	steering = false
	grasp = &""
	work = 0.
	goal = 0.
	m.orbit.steering = false
	m.pulling = false
	m.orbit.lens = 67.

func retry() -> void:
	if m.stage in [&"opening",&"warning"]:
		m.place("A",PI,-.15)
	elif m.stage in [&"outside",&"again"]:
		m.place("D")
	elif m.stage in [&"morning",&"weave",&"carry",&"repeat",&"third"]:
		m.place("A",.74,-.166)
	else:
		m.player.set_spawn(m.to_global(Vector3(.066,0,2.68)))
		m.orbit.set_sight(-2.66,-.38)

func _grab(label: StringName) -> void:
	grasp = label
	start = m.player.global_position
	m.pulling = true
	work = 0.
	life = 0.
	m.sound(&"shuttle" if label==&"shuttle" else &"knock",m.eye.global_position,.24)

func _drop() -> void:
	m.pulling = false
	grasp = &""
	steering = false
	m.orbit.steering = false
	m.orbit.lens = 67.
	m.player.anchored = false
	m.locked = true

func _line(message: String, seconds := 2.8) -> void:
	result = message
	life = seconds

func _point(location: Vector3, text: String, reach: float, degrees := 13., body: Node3D = null) -> bool:
	aim = m._visible_at(location,degrees,reach,body) and m.player.is_on_floor()
	if aim:
		hint = text
	return aim

func _valid(at: Vector3, body: Node3D = null, angle := 27.) -> bool:
	if start.distance_to(m.player.global_position)>.55 or not m._visible_at(at,angle,2.55,body):
		reset_grasp()
		m.interrupt()
		return false
	return true

func _walk(actor: Figure, target: Vector3, dt: float, speed := 1.43) -> bool:
	var d := target-actor.position
	if d.length()<.025:
		return true
	actor.rotation.y = rotate_toward(actor.rotation.y,atan2(d.x,d.z),dt*5.3)
	actor.position = actor.position.move_toward(target,speed*dt)
	movement[0 if actor==a else 1] = speed
	return false

func _face(actor: Figure, yaw: float, dt: float) -> void:
	actor.rotation.y = rotate_toward(actor.rotation.y,yaw,dt*3.6)

func _morning(round_two: bool, final_dawn := false) -> void:
	tea.activate(true)
	tea.reset(round_two)
	sample_age = 0.
	knock_count = 0
	rig.steer(0.,0.)
	rig.beam.position.y = 4.88
	rig.beam.rotation.z = 0.
	slide = 0.
	seat = 0.
	loom.reset()
	a.show()
	b.show()
	a.position = Vector3(-.562,0,2.894)
	a.rotation.y = 1.21
	b.position = C
	b.rotation.y = -.73
	a.bag.visible = round_two
	m.light.light_energy = .84
	m.eras.present(0)
	m.eras.cooled = Vector3.INF
	m.place("A",.822,-.169)
	m._change(&"third" if final_dawn else (&"repeat" if round_two else &"morning"))
	path = 0
	pass_line = 0
	observed = false

func _to_b(dt: float) -> void:
	if path==0:
		if _walk(a,Vector3(-3.99,0,2.944),dt):
			path = 1
	elif _walk(a,B,dt):
		_face(a,.91,dt)
		if m.stage==&"weave" and sample_age>0. and sample_age<1.65:
			a.head.rotation.x = .33

func _to_door(dt: float) -> bool:
	if path==0:
		if _walk(a,Vector3(-3.484,0,2.99),dt):
			path = 1
	elif _walk(a,IN,dt):
		_face(a,2.39,dt)
		return true
	return false

func _cross(actor: Figure, dt: float) -> bool:
	if rig.gate.position.y<1.85:
		return false
	var local: Vector3 = m.to_local(m.player.global_position)
	# Stop for the player, then use the free half of the same measured opening.
	if pass_line<2 and absf(local.z-4.53)<1.08 and absf(local.x+.38)<.58:
		delay += dt
		if delay<1.73:
			hint = "让我先过去"
			return false
	var lane := -.53
	if local.x<-.22 and absf(local.z-4.53)<1.23:
		lane = .055
	var dest := OUT if actor==a else Vector3(.971,0,5.328)
	if pass_line==0:
		if _walk(actor,Vector3(lane,0,4.08),dt):
			pass_line = 1
	elif pass_line==1:
		if _walk(actor,Vector3(lane,0,4.989),dt):
			pass_line = 2
	elif _walk(actor,dest,dt):
		_face(actor,PI-.31 if actor==a else -PI+.31,dt)
		var foot := actor.global_position+Vector3.UP*.2
		var floor_hit := actor.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(foot,foot-Vector3.UP*.31,1))
		return not floor_hit.is_empty() and actor.position.z>4.93
	return false

func _hold_shuttle(dt: float, press: bool, down: bool) -> void:
	var spot := loom.to_global(Loom.HEART)
	var front := loom.to_local(m.player.global_position).z>.27
	var near := _point(spot,"按住左键　回梭",1.82,17.,loom.body) and front
	if not front:
		aim = false
		hint = ""
	if near:
		m.orbit.lens = 45.
		if sample_age<1.65 and loom.row==0 and not press and not m.pulling:
			if sample_age==0. or (sample_age<.825 and sample_age+dt>=.825):
				m.sound(&"shuttle",loom.shuttle.global_position,.46)
			sample_age += dt
			loom.example(sample_age/1.65)
			hint = "竖线不断，红梭只走到色界"
	else:
		m.orbit.lens = 67.
		loom.example(0.)
	if press and near and loom.cooldown<=0.:
		sample_age = 2.
		loom.example(0.)
		_grab(&"shuttle")
	if grasp!=&"shuttle" or not _valid(spot,loom.body):
		return
	m.orbit.lens = 39.
	m.player.anchored = true
	hint = "梭尖退到两色交界处，松开"
	if down:
		if not (m.assistance and loom.fits()):
			loom.rewind(dt)
		if loom.fits() and not loom.hint_latched:
			m.sound(&"shuttle",loom.shuttle.global_position,.68)
			loom.hint_latched = true
		if loom.fits():
			hint = "松开"
		m.game.state_changed.emit(&"shuttle",loom.x)
	else:
		_drop()
		var good := loom.release()
		m.game.resolved.emit(&"shuttle",good)
		m.sound(&"string" if good else &"shuttle",spot,.62)
		if not good:
			_line(loom.error,1.38)
		elif loom.row==1:
			m.waypoints.record(&"first_row")
		elif loom.row==2:
			m._change(&"carry")
			path = 0

func _tea(dt: float, press: bool, down: bool) -> bool:
	if grasp==&"" and not tea.caught and _point(tea.point(),"按住左键　回拨茶碗",2.75,10.,tea.table) and press:
		_grab(&"cup")
	if grasp==&"cup":
		if not down:
			_drop()
		elif start.distance_to(m.player.global_position)>.55 or not m._visible_at(tea.point(),41.,2.86,tea.table):
			m.interrupt()
	tea.tick(dt,grasp==&"cup")
	if grasp==&"cup":
		hint = ""
		return true
	return aim

func tick(dt: float, press: bool, down: bool) -> void:
	var age: float = m.age
	var person: Vector3 = m.to_local(m.player.position)
	var s: StringName = m.stage
	movement = Vector2.ZERO
	aim = false
	old_hand = false
	hint = ""
	life = maxf(0.,life-dt)
	m.game.pace = .62 if m.pulling else 1.
	loom.tick(dt,m.clock)
	var cup_input := s in [&"morning",&"weave",&"repeat"] and _tea(dt,press,down)
	if s in [&"morning",&"repeat",&"third"] and knock_count<2 and age>=1.79+knock_count*.42:
		m.sound(&"knock",rack.target.global_position,.74)
		knock_count += 1
	var engaged := false
	var rotating := false
	match s:
		&"opening":
			m.player.anchored = true
			var grip: Vector3 = m.at("Grip_R")+Vector3(.184,.127,.06)
			var on_target := _point(grip,"按住左键　握紧麻绳",1.39,26.)
			if not on_target:
				hint = "看向手里的绳子"
			if press and on_target:
				_grab(&"rope")
			if m.pulling and (not down or not m._visible_at(grip,46.,1.52)):
				_drop()
			work = move_toward(work,1. if m.pulling else 0.,dt*(.43 if m.pulling else .93))
			slide = smoothstep(.23,1.,work)
			if m.pulling:
				hint = "这一回，把人都带出去。"
			if slide>=1.:
				a.position = Vector3(-.54,0,3.72)
				a.rotation.y = .0
				a.show()
				m._change(&"warning")
		&"warning":
			m.player.anchored = true
			_walk(a,OUT,dt,1.92)
			if age>.85 and age<3.:
				feedback.line.text = "……快出来！"
			if _fall(age-2.48):
				_morning(false)
		&"morning":
			feedback.fade.color.a = 1.-smoothstep(.0,.76,age)
			if age<3.5:
				feedback.line.text = "别动，我给你系紧。"
			elif age<7.6:
				feedback.line.text = "昌平 · 定陵祾恩殿　　同一个清晨"
			if age>2.42:
				_to_b(dt)
				if not cup_input:
					hint = "空格　举腕摇铃" if age<4.8 else "跟着她去看织架　　F　循线观察"
			if grasp!=&"cup" and (age>6.7 or person.distance_to(loom.position)<1.89):
				m._change(&"weave")
				_line("这点红，到这儿就该回头了。")
		&"weave":
			_to_b(dt)
			if not cup_input:
				_hold_shuttle(dt,press,down)
			else:
				m.orbit.lens = 67.
		&"carry":
			m.orbit.lens = 67.
			loom.show_robe(smoothstep(0.,.8,age)*(1.-smoothstep(3.,4.,age)))
			curtain.scale.y = maxf(.03,1.-smoothstep(2.,4.,age))
			if age>2.8:
				a.bag.show()
			if age>4. and _to_door(dt):
				if person.distance_to(IN)<3.67 or person.distance_to(m.get_node("Marks/D").position)<1.93:
					m.eras.present(1)
					m.light.light_energy = .57
					m._change(&"flame")
		&"flame":
			_face(a,clampf(atan2(person.x-IN.x,person.z-IN.z),2.31,3.18) if person.x>=IN.x else 3.27,dt)
			var patch := a.bag.to_global(Vector3(0,0,.116))
			var ready := _point(patch,"按住左键　拨开飞灰",2.19,15.) and person.z<4.4
			if press and ready:
				_grab(&"fire")
			if grasp==&"fire" and _valid(patch):
				if not down:
					_drop()
				else:
					work += dt
					m.eras.cooled = a.position
					if work>.51:
						m._change(&"hoist")
						_line("拉住那根绳，我从你身边过去。")
			elif press and not ready:
				_line("找她布包上不动的那一朵火。",1.82)
		&"hoist":
			_hoist(dt,press,down)
		&"cross":
			if _cross(a,dt):
				first = true
				strip.show()
				m._change(&"knock")
				_line("里面还有人！",3.48)
		&"knock":
			_face(a,PI-.31,dt)
			var beat := fmod(age,3.6)
			if beat<dt or (beat>.42 and beat<.42+dt):
				m.sound(&"knock",rack.target.global_position,.96)
			if age>1.53 and m._visible_at(rack.target.global_position,31.,10.,rack.body):
				observed = true
			if observed:
				escape += dt
				if _fall(escape-.85):
					escape = 0.
					_morning(true)
		&"repeat":
			feedback.fade.color.a = 1.-smoothstep(0.,.72,age)
			if age<2.3:
				feedback.line.text = "别动，我给你系紧。"
			elif path<2:
				_to_b(dt)
			if grasp!=&"cup":
				_recall(age,dt,person)
		&"playback":
			old_hand = true
			slide = move_toward(slide,1.,dt*.58)
			rig.steer(-1.,slide)
			if slide>=1. and _cross(a,dt):
				m._change(&"switch")
				_line("那只手只拉住了门。")
		&"switch":
			old_hand = true
			_face(a,PI-.31,dt)
			_switch(dt,press,down)
			engaged = hook==1 and slide>=.995 and not steering
			rotating = grasp==&"rack"
		&"leave":
			old_hand = true
			engaged = true
			_escape(dt*(1.84 if retracing else 1.),person)
		&"wedge":
			old_hand = true
			engaged = true
			_brace(dt*(1.52 if retracing else 1.),person)
		&"outside":
			engaged = true
			_face(a,PI-.37,dt)
			_face(b,-PI+.31,dt)
			if person.distance_to(m.get_node("Marks/A").position)>.84:
				m.guard.show()
				m.blocker.collision_layer = 4
			var at_tail: bool = person.distance_to(m.get_node("Marks/D").position)<1.27
			var glance: bool = m._visible_at(m.at("Grip_R"),21.,5.84)
			if retracing and person.z>4.99 and absf(person.x)<1.51:
				_open_view()
			elif at_tail and press and (glance or m._visible_at(m.at("T"),19.,2.54)):
				_open_view()
			elif at_tail and glance and not retracing:
				lit += dt
				if lit>.67:
					m._change(&"again")
			else:
				lit = 0.
		&"again":
			_third(age)
		&"third":
			_dawn_input(dt,person,press,down)
		&"recross":
			old_hand = true
			slide = move_toward(slide,1.,dt*1.14)
			rig.steer(-1.,slide)
			if slide>=1. and _cross(a,dt*1.68):
				hook = 1
				rig.steer(1.,1.)
				rack.secured = true
				pass_line = 0
				delay = 0.
				path = 0
				m._change(&"leave")
	rack.tick(dt,engaged,rotating)
	if m.stage==&"switch" and engaged and rack.relief>=.999 and rig.seated()==1:
		m.waypoints.record(&"tension")
	rig.set_load(slide,seat,person)
	rig.strand(rig.ring.position+Vector3.DOWN*.17,0.,s in [&"outside",&"again"])
	a.animate(m.clock,dt,movement.x,0.,4.)
	b.animate(m.clock,dt,movement.y,0.,4.)
	if s==&"flame":
		a.reach(Vector3(-.36,1.05+.28*minf(1.,work*2.),.3),.7,4.)
	if s in [&"wedge",&"leave"]:
		_handle_wedge(s,age)
	if life>0.:
		feedback.line.text = result
	if hint.is_empty() and age>_wait_time() and life<=0.:
		hint = clue()
	feedback.guide(hint,aim,not m.pulling and s not in [&"warning",&"again"])

func _fall(time: float) -> bool:
	var fraction := clampf(time/.88,0.,1.)
	rig.beam.position.y = 4.88-4.07*fraction*fraction
	rig.beam.rotation.z = -.205*fraction
	feedback.fade.color.a = smoothstep(.55,.773,time)
	return time>1.67

func _hoist(dt: float, press: bool, down: bool) -> void:
	var point := m.to_global(Rig.HOME)
	if _point(point,"按住左键　提起铜环",1.93,16.,rig.winch_body) and press:
		_grab(&"hoist")
	if grasp==&"hoist" and _valid(point,rig.winch_body):
		if not down:
			_drop()
			if slide<.90:
				_line("再高些，过了我的肩头。",1.76)
		else:
			hint = "稳住"
	slide = move_toward(slide,1. if m.pulling else 0.,dt*(.583 if m.pulling else .95))
	rig.steer(-1.,slide)
	m.game.state_changed.emit(&"gate",slide)
	if slide>=.91 and rig.gate.position.y>=1.85 and m.pulling:
		slide = 1.
		pass_line = 0
		delay = 0.
		m._change(&"cross")

func _recall(age: float, dt: float, person: Vector3) -> void:
	if age<2.58:
		return
	var examines_frame: bool = m._visible_at(rack.target.global_position,25.,3.4,rack.body)
	var examines_ring: bool = m._visible_at(rig.ring.global_position,22.,2.52,rig.winch_body)
	if examines_frame or examines_ring or m._visible_at(loom.to_global(Loom.HEART),29.,8.,loom.body):
		observed = true
	if not observed:
		return
	if loom.row<2:
		if loom.cooldown<=.0:
			loom.rewind(dt)
			if loom.x<=loom.edge(loom.row):
				loom.release()
				m.sound(&"shuttle",loom.shuttle.global_position,.76)
		old_hand = true
	else:
		if path<2:
			path = 2
		var arrived := false
		if path==2:
			if _walk(a,Vector3(-3.56,0,3.),dt):
				path = 3
		elif _walk(a,IN,dt):
			_face(a,2.39,dt)
			arrived = true
		if arrived and (person.distance_to(rack.position)<2.56 or person.distance_to(rig.ring.position)<2.58 or age>25.):
			m.eras.present(1)
			m.light.light_energy = 1.24
			m._change(&"playback")
			pass_line = 0
			delay = 0.

func _switch(dt: float, press: bool, down: bool) -> void:
	var at_rack := _point(rack.target.global_position,"按住左键　回拨斜架",2.04,17.,rack.body)
	if at_rack and press:
		_grab(&"rack")
	if grasp==&"rack":
		if not _valid(rack.target.global_position,rack.body):
			return
		if rack.free_of_slot() and hook==1 and rig.seated()==1:
			rack.secured = true
			pass_line = 0
			delay = 0.
			path = 0
			m._change(&"leave")
		elif not down:
			_drop()
			_line("这头还压着，看看门边另一根绳。" if hook==0 else "木肩还没退出凹槽。",2.45)
		elif rack.slope>=.24 and hook==0:
			hint = "侧索还是松的，沿绳往回看"
		return
	if grasp==&"" and not at_rack and _point(rig.ring.global_position,"按住左键　收回金手",1.93,17.,rig.winch_body):
		var approach: Vector3 = m.to_local(m.eye.global_position)
		if approach.z>3.15:
			hint = "退到绳架前，让两个挂钩都露出来"
			aim = false
		elif press:
			_grab(&"switch")
			m.player.anchored = true
			goal = 0.
	if grasp==&"switch":
		var center: Vector3 = m.to_global(Vector3(.83,1.19,3.76))
		if not _valid(center,rig.winch_body,40.):
			return
		# The bottom of the slot and both hooks must remain visible together.
		m.orbit.lens = 63.
		work = move_toward(work,1.,dt*1.23)
		slide = 1.-work
		if work<1.:
			rig.steer(-1. if hook==0 else 1.,slide)
		else:
			old_hand = false
			steering = true
			m.orbit.steering = true
			var offset: Vector3 = m.eye.global_position.direction_to(center)
			m.orbit.pitch = lerpf(m.orbit.pitch,asin(offset.y),1.-exp(-dt*10.))
			m.orbit.yaw = lerp_angle(m.orbit.yaw,atan2(-offset.x,-offset.z),1.-exp(-dt*10.))
			var axis := Input.get_axis("move_left","move_right")+Input.get_axis("look_left","look_right")
			goal = clampf(goal+axis*dt*1.85,-1.,1.)
			rig.steer(goal,absf(goal))
			hint = "左右移环　　扣住绳结后松开" if rig.seated()<0 else ("单结　松手" if rig.seated()==0 else "双结　松手")
		if not down:
			var choice := rig.seated() if steering else -1
			_drop()
			if choice<0:
				_line("铜环滑回了原处。")
			else:
				hook = choice
				if hook==0:
					m.waypoints.record(&"switch")
				m.sound(&"catch",rig.ring.global_position,.71)
				m.game.state_changed.emit(&"hook",hook)
	else:
		slide = move_toward(slide,1.,dt*.78)
		rig.steer(-1. if hook==0 else 1.,slide)

func move_ring(dx: float) -> void:
	if steering:
		goal = clampf(goal+dx*.005,-1.,1.)

func _escape(dt: float, _person: Vector3) -> void:
	if m.age>.32:
		rack.peg.hide()
		carry_wedge.show()
	if rack.flipped<1.:
		return
	if path==0:
		if _walk(b,Vector3(3.87,0,2.9),dt):
			path = 1
	elif path==1:
		if _walk(b,Vector3(-.15,0,2.95),dt):
			path = 2
	elif _cross(b,dt):
		seat = 0.
		struck = 0
		m._change(&"wedge")

func _handle_wedge(s: StringName, age: float) -> void:
	var rest := Vector3(-.227,1.082,.33)
	var tip: Vector3 = b.position+b.basis*(rest+Vector3(.0,-.013,.109))
	var align := 0.
	if s==&"leave":
		var origin: Vector3 = m.to_local(rack.peg.global_position)
		var transfer := smoothstep(.32,.86,age)
		var grasp := b.to_local(rack.peg.global_position)+Vector3(0,.021,-.104)
		b.reach(b.right.position.lerp(grasp,smoothstep(.0,.32,age)).lerp(rest,transfer),.2,4.)
		tip = origin.lerp(tip,transfer)
	else:
		align = smoothstep(.089,Rig.WEDGE_START,seat)
		var raised: Vector3 = Rig.WEDGE+Vector3.BACK*.25
		tip = tip.lerp(raised,align)
		if seat>=Rig.WEDGE_START:
			tip = rig.wedge.position
		var tap := maxf(0.,1.-absf(seat-.63)*16.)+maxf(0.,1.-absf(seat-.856)*15.)
		var point := b.to_local(m.to_global(tip+Vector3(0,-.076,.215+.073*(1.-tap))))
		var lowering := smoothstep(.89,1.,seat)
		b.reach(rest.lerp(point,align*(1.-lowering)),.32,4.)
		b.head.rotation.x = -.59*align*(1.-lowering)
	carry_wedge.position = tip
	carry_wedge.basis = (Basis(b.quaternion)*Basis(Vector3.UP,PI)).slerp(Basis.IDENTITY,align)

func _brace(dt: float, person: Vector3) -> void:
	_face(b,PI,dt)
	if Vector2(person.x-1.12,person.z-4.83).length()<.68 and seat<1.:
		hint = "让开半步，给木楔留个位置"
		return
	if seat<1.:
		seat = move_toward(seat,1.,dt*.405)
		var step := smoothstep(0.,.22,seat)
		b.position = Vector3(.971,.159*step,lerpf(5.328,4.953,step))
		carry_wedge.visible = seat<Rig.WEDGE_START
		if seat>=.63 and struck==0:
			m.sound(&"knock",m.at("W"),.87)
			m.game.state_changed.emit(&"hammer",1.)
			struck = 1
		if seat>=.856 and struck==1:
			m.sound(&"stake",m.at("W"),.83)
			m.game.state_changed.emit(&"hammer",.68)
			struck = 2
		if seat>=1.:
			m.sound(&"catch",m.at("W"),.68)
		return
	if not (rig.bearing and rig.gate.position.y>=2.19 and rack.secured and pass_line==2 and struck==2):
		return
	if b.position.y>.0:
		b.position = b.position.move_toward(Vector3(.971,0.,5.328),dt*1.31)
		return
	if _walk(b,SAFE,dt):
		second = true
		m._change(&"outside")
		lit = 0.
		_line("快出来！",1.9)

func _third(age: float) -> void:
	if age<1.88:
		_fall(age-.37)
		return
	m.guard.hide()
	m.blocker.collision_layer = 0
	retracing = true
	rack.reset()
	_morning(true,true)
	hook = 0
	loom.row = 2
	loom.update_model()
	struck = 0
	lit = 0.
	m.knot_light = 1.

func _dawn_input(dt: float, person: Vector3, press: bool, down: bool) -> void:
	feedback.fade.color.a = 1.-smoothstep(0.,.59,m.age)
	if m.age<2.23:
		feedback.line.text = "别动，我给你系紧。"
	tea.tick(dt,false)
	var looking: bool = m.orbit.pitch<-.49 and m.tied==2 and not m.raising
	if looking:
		aim = true
		hint = "按住左键　回看腕结"
		if press:
			_grab(&"knots")
	if grasp==&"knots":
		if not looking or not down:
			_drop()
			work = 0.
		else:
			work = move_toward(work,1.,dt/.6)
			m.knot_light = 1.-.7*work
			hint = ""
	var walking_out: bool = person.z>3.79 or (person.z>3.41 and m.player.velocity.z>.23 and m.age>.85)
	if not walking_out and not (work>=1. and grasp==&"knots"):
		return
	pass_line = 0
	delay = 0.
	m.light.light_energy = 1.24
	m.eras.present(1)
	m._change(&"recross")

func _open_view() -> void:
	if not (second and rig.bearing and rack.secured and pass_line==2 and struck==2):
		return
	activate(false)
	m.guard.show()
	m.blocker.collision_layer = 4
	m._change(&"retract")

func _wait_time() -> float:
	return 3. if m.stage in [&"weave",&"knock",&"outside",&"switch"] else 6.

func clue() -> String:
	match m.stage:
		&"opening": return "对准手里的绳子，按住左键"
		&"morning": return "跟着她去看织架。空格可以摇铃"
		&"weave": return "绕过柱子，找到红线织架。F　循线观察"
		&"carry": return "跟她走到门边"
		&"flame": return "靠近织女，找出布包上那朵不动的火"
		&"hoist": return "门里木架下方有个铜环，低头拉住它"
		&"knock": return "敲击声在柱子后面。F　循线观察"
		&"repeat": return "看看织架，上一回的两梭还在" if loom.row<2 else "去东边找敲木头的人"
		&"switch": return "金手只拉住一根绳，试着改挂双结" if hook==0 else "沿绷紧的绳，回到斜架旁"
		&"leave": return "跟他走到门外"
		&"outside": return "站在两人身后的绳尾旁，回头看门里"
		&"third": return "低头看看腕上的两枚金结，或直接走向门外"
		&"recross": return "看门边的两个人"
	return ""
