extends "res://integration/embers/ui/brush.gd"
## This is the sole 2D canvas, also the sole source of pointer hit regions.
## Physical input and story decisions stay in Case and Inquiry.
const Leaves = preload("res://integration/embers/ui/leaves.gd")
const Field = preload("res://integration/embers/ui/field.gd")
const Front = preload("res://integration/embers/ui/front.gd")
const Speech=preload("res://integration/embers/jiashen/speech.gd")
const VOICES:={"w":"织女","f":"工匠","b":"院中人"}
var leaves:Leaves
var field:Field
var vow:=preload("res://integration/embers/ui/vow.gd").new()
var front:Front
const Compass=preload("res://integration/embers/ui/compass.gd")
var compass:Compass
var returning:RefCounted

func mount(m:Node3D) -> void:
	host=m
	book=m.ledger
	prepare()
	leaves=Leaves.new(self)
	field=Field.new(self)
	front=Front.new(self)
	compass=Compass.new(self)
	returning=m.SceneText.new(self)
	compass.restore_setting()
	changed()

func changed() -> void:
	var next:String=host.state+"/"+host.modal
	if changing==next: return
	changing=next
	opened=0.
	hover=""
	pressed=""
	focused="back"
	warmth.clear()
	nav.clear()
	regions.clear()
	choices.clear()
	if host.album.m: host.album.turn(self)
	if host.modal in ["book","plan","album"]: rustle(&"paper",-15.)
	if host.modal=="plan":
		book.visit("map")
		leaves.range_swap=false
	if host.modal=="book": section=maxi(0,(book.data.notes.size()-1)/10)
	if host.modal=="pause":
		rustle(&"weft",-19.)
		guide=2 if host.state in ["thread","beam"] else (1 if host.state=="rewind" or host.touring else 0)
	if host.modal=="":
		if host.state=="title": focused="continue" if book.saved else "start"
		if host.state=="end": focused="watch"
		if host.state=="brocade": focused=""
	queue_redraw()

func _physics_process(dt:float) -> void:
	if not host: return
	seconds+=dt
	opened+=dt
	switched+=dt
	if host.modal=="":
		field.tick(dt)
		compass.tick(dt)
		if host.exploring() and host.player.velocity.length()>.36: seen_move=true
	for id in [focused,hover]:
		if id!="":
			warmth[id]=minf(1.,float(warmth.get(id,.0))+dt*6.)
	for id in warmth.keys():
		if not selected(id):
			warmth[id]-=dt*7.
			if warmth[id]<=.0:
				warmth.erase(id)
	var fade: bool = not reduce and host.modal in ["book","plan","pause","help","ending","credits","restart"]
	self_modulate.a=.58+.42*smoothstep(.0,.18,opened) if fade else 1.
	if host.modal!="":
		queue_redraw()

func choose(index: int) -> void:
	if index>=0 and index<choices.size():
		run(choices[index])

func run(id: String) -> void:
	if id in ["compass","lesson","recall","mute","quality","assist","large","reduce","fullscreen","guide_next","guide_prev","hint"]:
		rustle(&"shuttle",-20.)
	if id.begins_with("seal_"):
		host.album.select(id)
		return
	if id.begins_with("way:"):
		field.choose(id.get_slice(":",1))
		return
	match id:
		"zoom_plan":
			leaves.range_swap=not leaves.range_swap
			rustle(&"paper",-16.)
		"compass": compass.toggle()
		"credits":
			menu_back=host.modal
			host.overlay("credits")
		"turn": section=wrapi(section+1,0,maxi(1,ceili(book.data.notes.size()/10.)))
		"large": large=not large
		"reduce": reduce=not reduce
		"fullscreen":
			var window := get_window()
			window.mode=Window.MODE_FULLSCREEN if window.mode==Window.MODE_WINDOWED else Window.MODE_WINDOWED
		"guide_next","guide_prev": guide=wrapi(guide+(1 if id=="guide_next" else -1),0,3)
		"back":
			if host.modal=="credits":
				host.overlay(menu_back)
			else:
				host.act(id)
		_: host.act(id)
	queue_redraw()

func navigate(k:int) -> bool:
	if k==KEY_ESCAPE:
		if host.state=="end" and host.modal=="": run("watch")
		else: run("back")
		return true
	if k==KEY_C and host.modal in ["plan","book","album"]:
		run("album")
		return true
	if host.modal=="album":
		if k in [KEY_TAB,KEY_F,KEY_R]:
			run("plan")
			return true
		if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_W,KEY_A,KEY_S,KEY_D]:
			var n:int=host.album.marked
			var step:=1 if k in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S] else -1
			var vertical:=k in [KEY_DOWN,KEY_S,KEY_UP,KEY_W]
			host.album.marked=wrapi(n+4*step,0,12) if vertical else (n-n%4+wrapi(n%4+step,0,4))
			focused=host.album.key(host.album.marked)
			hover=""
			rustle(&"weft",-22.)
			queue_redraw()
			return true
	if host.modal=="plan" and k==KEY_SPACE and not leaves.forced:
		run("zoom_plan")
		return true
	if host.modal in ["plan","book"]:
		if k in [KEY_TAB,KEY_F]:
			run("back")
			return true
		if k==KEY_R:
			run("book" if host.modal=="plan" else "plan")
			return true
		if host.modal=="book" and k in [KEY_A,KEY_D]:
			run("turn")
			return true
	if host.modal=="pause" and k in [KEY_A,KEY_D]:
		run("guide_next" if k==KEY_D else "guide_prev")
		return true
	if k>=KEY_1 and k<=KEY_9:
		choose(k-KEY_1)
		return true
	if k in [KEY_DOWN,KEY_RIGHT,KEY_UP,KEY_LEFT] and not nav.is_empty():
		var dir := 1 if k in [KEY_DOWN,KEY_RIGHT] else -1
		var index := nav.find(hover if hover!="" else focused)
		focused=nav[wrapi((0 if dir<0 and index<0 else index)+dir,0,nav.size())]
		hover=""
		rustle(&"weft",-20.)
		queue_redraw()
		return true
	if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if hover!="" and hover in nav:
			run(hover)
		elif focused!="" and (focused in nav or nav.is_empty()):
			run(focused)
		else:
			choose(0)
		return true
	return false

func _at_cursor() -> String:
	for i in range(regions.size()-1,-1,-1):
		if regions[i][0].has_point(cursor):
			return regions[i][1]
	return ""

func pointer(ev:InputEvent) -> void:
	cursor=(ev.position-origin)/zoom
	var id:=_at_cursor()
	if id!=hover and id!="" and id in nav: rustle(&"weft",-20.)
	hover=id
	if id!="" and id in nav: focused=id
	if ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT and id!="": run(id)
	queue_redraw()

func _words() -> void:
	if host.line=="": return
	var text:String=host.line
	# Resolve against the text, even when speech is muted. Never identify
	# the returning man for the player before the step on the stone.
	if text.begins_with("「"):
		var voice:Array=Speech.TAKES.get(Speech.label(text),[])
		if not voice.is_empty() and voice[1] in VOICES:
			text=VOICES[voice[1]]+"　"+text.trim_prefix("「").trim_suffix("」")
	var alpha:=1. if reduce else smoothstep(.0,.23,host.line_time)
	subtitle(text,938.,alpha)

func _time_curve(amount:float) -> void:
	var centre:=Vector2(960,993)
	var range_angle:=1.51
	var r:=95.
	centre.y-=r
	draw_arc(centre,r,range_angle-.74,range_angle+.86,40,Color(NIGHT,.44),5.,true)
	draw_arc(centre,r,range_angle-.74,range_angle+.86,40,Color(PEARL,.39),1.5,true)
	var at:=range_angle-.74+1.60*clampf(amount,.0,1.)
	draw_arc(centre,r,range_angle-.74,at,40,GLOW,2.,true)
	draw_circle(centre+Vector2.from_angle(at)*r,3.6,GLOW)

func _world() -> void:
	var age:float=host.age
	_words()
	if host.state in host.EPILOGUE: return
	returning.countdown()
	vow.draw(self)
	if host.state in ["day","after"]:
		field.explore()
		return
	if host.state=="brocade":
		field.brocade()
		return
	if host.tip!="" and host.state not in ["collapse","truth","letgo","siege","unwind"]:
		field.note(host.tip)
		return
	match host.state:
		"opening":
			if host.tutorial and not seen_move and age>1.2 and age<5.2:
				speak("走动，鼠标环顾","WASD",-1.,1002.,false,smoothstep(.95,1.21,age)*(1.-smoothstep(4.9,5.2,age)))
		"rewind":
			if host.rebuild<1.:
				if host.grip!="": _time_curve(host.rebuild)
				elif age>.45: speak("按住，回到清晨","右键 或 Q")
		"bearing":
			if age<5.8 or fmod(age,16.)<3.2 or not host.studio.carrying.support.visible:
				speak(field.landing(),"E")
		"thread":
			if not book.data.woven:
				if host.inquiry.hot: speak("松手回梭","E",-1.,1002.,true)
				elif host.grip=="": speak("按住送梭，碰到金线再松手","E")
				elif host.tutorial and host.age>.42: speak("红纬碰到金线就松手","E",-1.,1002.,true)
			elif host.inquiry.loom_back<=.0 and age<3.6: speak("起身","Esc")
		"beam":
			if host.grip=="": speak("按住抬梁","E")
		"restore":
			if host.grip=="" and host.part.pending<=0. and age>1.48:
				speak("再按住，松手回到今日" if host.part.whole else "按住，留住这一刻","右键 或 Q")

func _draw() -> void:
	if not host: return
	layout()
	compass.draw()
	if host.fade>0.: draw_rect(full,Color(NIGHT,host.fade))
	if host.state=="rewind" and host.rebuild>.795:
		draw_rect(full,Color(0.,0.,0.,smoothstep(.795,.956,host.rebuild)*(1.-smoothstep(returning.span-.47,returning.span,host.linger-.25) if host.rebuild>=1. else 1.)))
	elif host.state=="unwind" and host.modal!="":
		draw_rect(full,Color.BLACK)
	match host.modal:
		"credits": front.credits()
		"restart": front.restart()
		"pause": front.pause()
		"plan": leaves.plan(field.goal(),field.route_hint())
		"book": leaves.journal()
		"album": host.album.page(self)
		"":
			if host.state=="title": front.cover()
			elif host.state=="end": front.ending()
			elif host.state=="today": host.coda.draw(self,host.age)
			elif host.state=="history": returning.introduction(host.age)
			elif host.state=="unwind": returning.turn(host.age)
			elif host.state=="rewind" and host.rebuild>=1. and host.linger>.25: returning.turn(host.linger-.25)
			elif not host.minimal: _world()
			else:
				_words()
				if field.record_help>0. and host.tip!="": field.note(host.tip)
	if host.modal=="":
		host.stitches.draw(self)
		host.album.reward(self)
	if book.write_failed:
		subtitle("这次记忆尚未写入磁盘。请检查可用空间。",185.,1.,28)
