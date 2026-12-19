extends RefCounted
## The final rewind is a held pose, not an automatic cut. The sweep follows
## the roof only until the player takes manual control of the camera.
var m: Node3D
var origin_pitch := 0.
var last_turn := 0
var previous := 0.
var return_view := false
var recalled := false
var full_time := 0.
var next_beat := 0.
const HOME := Vector3(.31,.074,3.66)

func _init(stage: Node3D) -> void:
	m = stage

func reset() -> void:
	recalled = false
	full_time = 0.
	next_beat = 0.
	previous = 0.
	return_view = false
	m.relic.position = HOME
	m.relic.rotation = Vector3(0,PI*.27,0)

func _recall(show: bool, amount: float) -> void:
	var r: RefCounted = m.prologue
	if show and not recalled:
		m.weaver.position = Vector3(-.39,0,3.25)
		m.weaver.rotation.y = .66
		m.weaver.bag.hide()
		m.carpenter.position = r.C
		m.carpenter.rotation.y = -.77
		r.loom.row = 2
		r.loom.update_model()
		r.loom.projection.hide()
		r.rack.reset()
		m.sound(&"string",m.at("B"),.69)
	recalled = show
	m.weaver.visible = show
	m.carpenter.visible = show
	r.loom.visible = show
	r.rack.visible = show
	m.relic.visible = show or m.stage==&"ashes"
	if show:
		var u := smoothstep(.57,.97,amount)
		m.weaver.reach(Vector3(-.107,1.233,.425),.59,4.)
		m.weaver.head.rotation.x = .57
		var wrist: Vector3 = m.weaver.right.to_global(Vector3(-.004,.02,-.125))
		m.relic.position = HOME.lerp(m.to_local(wrist),u)
		m.relic.rotation = Vector3(0,.85,.0).lerp(Vector3(.177,1.31,.793),u)
		m.weaver.scale = Vector3.ONE*(.91*smoothstep(.44,.58,amount)+.001)
	else:
		m.relic.position = HOME
		m.relic.rotation = Vector3(0,PI*.27,0)
		m.weaver.scale = Vector3.ONE*.91

func ashes(dt: float, press: bool, rewind: bool) -> void:
	var eye: Node3D = m.orbit
	m.feedback.fade.color.a = 1.-smoothstep(.0,.81,m.age)
	var focus: bool = m._visible_at(m.relic.global_position,14.,5.4)
	if press and focus and m.age>.83:
		m.pulling = true
		origin_pitch = eye.pitch
		last_turn = eye.turn_id
		return_view = true
	if m.pulling and not rewind:
		m.pulling = false
		if m.rise>=1.:
			m._change(&"pass")
			return
	m.player.anchored = m.pulling
	var value := move_toward(float(m.rise),1. if m.pulling else 0.,dt*(.3125 if m.pulling else .86))
	m.rise = value
	m.eras.reveal(value,false)
	_recall(value>.44,value)
	var wider := smoothstep(.0,.62,value)*(1.-smoothstep(.71,1.,value))
	eye.lens = 67.+wider*23.-smoothstep(.89,1.,value)*12.
	if last_turn!=eye.turn_id:
		return_view = false
	if return_view and value!=previous:
		var roof := smoothstep(.0,.68,value)*(1.-smoothstep(.716,1.,value))
		var look := lerpf(origin_pitch,-.105,smoothstep(.68,1.,value))
		eye.pitch = lerpf(look,.57,roof)
	if value>.26 and previous<=.26:
		m.sound(&"knock",m.at("C"),.69)
	if value>.47 and previous<=.47:
		m.sound(&"knock",m.at("C"),.53)
	if value>=1. and previous<1.:
		full_time = 0.
		next_beat = 2.72
		m.sound(&"shuttle",m.eye.global_position,.61)
	if value>=1.:
		full_time += dt
		if full_time>next_beat:
			next_beat += 4.6
			m.sound(&"shuttle",m.at("B"),.47)
		if full_time<3.:
			m.feedback.line.text = "别动，我给你系紧。"
	previous = value
	var hint := ""
	if m.pulling:
		if value>=1. and full_time>1.:
			hint = "松开　往前走"
	elif focus:
		hint = "按住左键　回拨"
	elif m.age>7.:
		hint = m._clue()
	m.feedback.guide(hint,focus,not m.pulling)

func passage(dt: float) -> void:
	m.player.anchored = true
	m.feedback.guide("",false,false)
	var u := smoothstep(.17,5.,m.age)
	m.rise = 1.-smoothstep(.33,3.06,m.age)
	m.eras.seasons(u)
	m.eras.reveal(m.rise,false)
	_recall(m.rise>.51,m.rise)
	m.orbit.lens = 55.+smoothstep(.0,.5,u)*16.-smoothstep(.62,1.,u)*4.
	if m.orbit.turn_id==last_turn:
		m.orbit.pitch = lerpf(m.orbit.pitch,-.22+sin(PI*u)*.29,dt*2.7)
	m.feedback.fade.color.a = smoothstep(4.53,5.13,m.age)*.82
	if m.age>=5.17:
		m._today()
