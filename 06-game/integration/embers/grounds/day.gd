extends RefCounted
## Event time is in seconds, shared between the inside and the outside.
## The light changes slowly when left alone. Work or conversation can
## carry us into evening. Important moments wait for a witness.
const FIRE:=120.
const CONTACT:=FIRE+preload("res://integration/embers/grounds/windstop.gd").HIT*5.
const END:=136.7
const LAST_BURN:=.86
const NOON:=54.
const WIND:=109.
# She finishes her work before she sets out with the silk at 84.
const LOOM_REST:=81.
# The two walkers stop just short of the first riser.
const LANDING:=6.12
var m:Node3D
var d:RefCounted
var time:=0.
var frozen:=false
var backward:=false
var held:=0.
var key:=""
var shifted:=false
var reversing:=0.
var urge:=false
var wait_scene:=false
var call_age:=.0
var sky_age:=.0
var sheltered:=.0
var glance_left:=.0
var call_number:=0
var loom_greeting:=false
var current_step:=.0
var look_time:=0.
var witnessed:=0.
var answered:=false
var seen_fire:=false
var hushed:=false
var last_chime:=-10.
var lamp_delay:=0.
var camp:=0.
var wind_known:=false
var escape_age:=0.
var rally:=.0
var saved_at:=-1.
var shaded:=false
var stamped:=false
var delay:=0.
var pat:=0.
var caught_edge:=-1.
var press_weight:=0.
var just_closed:=0.
var impact_blocked:=false
var hooded:=false
var safe_swing:=false
var linger:=0.
var greeting:=false
var dawn_line:=false
var failed_vow:=false
var follow_gust:=false
var again_in:=.0
var outside_seen:=.0
var heard_alarm:=false
var air_offset:=.0
var stairway:=false
var south_view:=.0
var heel_rest:=.0
var escaped_on_right:=false
var offered_arm:=false
var called_back:=false
var said_goodbye:=false
var reach_point:=Vector3.ZERO
var reach_time:=-1.
# Unspool the path from the turned heel to the door. This part of the
# memory can be held and walked around even if noon has gone very quiet.
var retrace:=-1.
var returned_step:=-1

func _init(parent:Node3D) -> void:
	m=parent
	d=m.ledger

func begin(resume:bool) -> void:
	time=clampf(d.data.day,.0,END-.01) if resume else .0
	# Fully resolved actions survive a collapse. Replaying a suspended
	# fire starts with the gust, not a beam falling on a fresh spawn.
	if time>=FIRE: time=WIND
	frozen=false
	backward=false
	held=0.
	key=""
	shifted=false
	reversing=0.
	urge=d.data.n==1 and d.data.moved or d.data.n==2 and d.data.woven
	# A save from the previous release may already have advanced past
	# the weaver's departure despite an unfinished loom.
	if at_work(): time=minf(time,LOOM_REST)
	wait_scene=false
	call_age=.0
	sky_age=.0
	sheltered=.0
	glance_left=.0
	call_number=0
	loom_greeting=false
	current_step=.0
	look_time=0.
	witnessed=0.
	seen_fire=false
	answered=false
	hushed=false
	last_chime=-10.
	lamp_delay=0.
	camp=0.
	wind_known=d.known("wind")
	escape_age=5.92 if d.data.crossed else .0
	rally=.0
	saved_at=-1.
	delay=.0
	shaded=false
	stamped=d.data.crossed
	pat=.0
	caught_edge=-1.
	press_weight=.0
	just_closed=1. if d.data.shutter else 0.
	impact_blocked=false
	hooded=false
	safe_swing=false
	linger=0.
	greeting=false
	dawn_line=time>=4.05
	failed_vow=false
	follow_gust=false
	again_in=.0
	outside_seen=.0
	heard_alarm=false
	air_offset=.0
	stairway=false
	south_view=.0
	heel_rest=.0
	offered_arm=false
	called_back=false
	said_goodbye=false
	reach_time=-1.
	retrace=-1.
	returned_step=-1
	if d.data.n==3 and (d.data.pinned or d.data.brazier or d.data.shutter or d.data.crossed or time>=WIND):
		urge=true

func press(source:String) -> void:
	if key!="" or d.data.n==5: return
	key=source
	m.tip=""
	again_in=.0
	follow_gust=false
	held=0.
	shifted=false
	backward=false
	m.cue(&"string",.27)

func release(source:String) -> void:
	if source!=key: return
	key=""
	backward=false
	reversing=0.
	frozen=true if shifted else not frozen
	if frozen:
		if not d.known("rewound"): m.tell("时间停住了。轻点右键继续。",3.44)
		else: m.tip=""
		d.visit("rewound")
	else:
		m.tip=""
		m.cue(&"catch",.24)
	m.checkpoint()

func interrupt() -> void:
	if key!="": frozen=true
	reversing=0.
	backward=false
	key=""
	held=0.

func toward_dusk() -> void:
	urge=true
	frozen=false
	interrupt()
	frozen=false
	lamp_delay=2.83

func at_work() -> bool:
	return (d.data.n==2 and not d.data.woven) or (d.data.n==1 and not d.data.moved)

func beckoning() -> bool:
	if wait_scene: return true
	if d.data.n==1: return call_age>.0 and not seen_fire
	return d.data.n==3 and sky_age>.0 and not stairway

func _pace() -> float:
	if at_work() and time>=LOOM_REST: return .0
	if d.data.n==5:
		return .86 if time<41. else 0.
	if d.data.n==4:
		return .74 if time<88. else 0.
	var goal:=urge and lamp_delay<=0.
	if time<12.: return 1. if not goal else 2.6
	if time<38.: return 1. if not goal else 3.4
	if time<83.: return .72 if not goal else 8.6
	if not goal: return maxf(0.,.023*(107.-time))
	if time<WIND: return 2.88
	if time<FIRE: return 1.35
	return 1.

func tick(dt:float) -> void:
	var prior:=time
	if again_in>.0:
		again_in=maxf(.0,again_in-dt)
		if again_in<=.0 and (d.data.brazier or d.data.shutter) and not impact_blocked:
			repeat_gust()
	if reach_time>=.0:
		reach_time+=dt
		if reach_time>1.07: reach_time=-1.
	if follow_gust:
		backward=true
		reversing=move_toward(reversing,1.,dt*4.)
		time=maxf(FIRE-1.46,time-dt*(4.76+.44*maxf(.0,time-FIRE-1.))*reversing)
		if time<=FIRE-1.46:
			follow_gust=false
			backward=false
			frozen=false
			reversing=.0
			m.cue(&"gather",.39)
	elif key!="":
		held+=dt
		if held>.178:
			shifted=true
			backward=true
			frozen=true
			reversing=move_toward(reversing,1.,dt*4.)
			var speed:=2.28 if time>FIRE-1.2 else (4.4 if time>WIND-2. else 12.15)
			time=maxf(.0,time-speed*dt*reversing)
			if time<=0. and retrace<=.0: reversing=0.
	elif not frozen:
		lamp_delay=maxf(.0,lamp_delay-dt)
		var speed:=_pace()
		if time>=FIRE: speed=fire_speed(dt)
		time=minf(END,time+speed*dt)
	if at_work(): time=minf(LOOM_REST,time)
	current_step=time-prior
	if time!=prior: moment(prior,time)

# Occupying a hand slows the morning but does not stop a conversation,
# the sun or people walking. Never advance a fire event in a close grip.
func carry(dt:float) -> void:
	if frozen or time>=WIND or d.data.n==5: return
	var prior:=time
	time=minf(LOOM_REST if at_work() else WIND,time+dt*minf(.62,_pace()))
	if time>prior: moment(prior,time)

func missed() -> bool:
	return time>=CONTACT and not impact_blocked and not hooded

# The keeper can put the screen down after the spark has passed. The
# player has already acted. Let the next gust try what they just changed.
func late() -> void:
	if d.data.n==3 and not impact_blocked and key=="":
		again_in=.96
		m.tell("晚了一步……",1.)
	else:
		m.tell("按住右键，回到起风前。",3.13)

func repeat_gust() -> void:
	again_in=.0
	interrupt()
	frozen=false
	follow_gust=true
	urge=true
	m.tip=""
	m.cue(&"gather",.55)
	m.say("早一点，再早一点。",2.43)

func after_lamp() -> void:
	m.cue(&"lamp",.45)
	if d.data.n==1:
		m.say("放稳了。这下，帷子总不会烧起来了。",4.7)
		toward_dusk()
	elif d.data.n==5: m.say("掌心还热着。",2.8)
	else: m.say("这一回，换个地方。",2.31)

func after_loom() -> void:
	m.studio.silk.catchlight=5.7
	if d.data.n==2:
		toward_dusk()
		lamp_delay=6.
	m.checkpoint()

func listen() -> void:
	if d.data.n==3 and time<FIRE and not urge:
		toward_dusk()
		lamp_delay=.88
		m.say("起风了。窗纸在响。",3.2)
	if time>FIRE+2.1 and not wind_known:
		m.tell("按住右键，退回起风的时候。松手停住，轻点继续。",5.)

func outside_draught() -> void:
	# The player can arrive long before the gust. Pulling the smoking
	# grille or touching the windward shutter is direct contact too.
	if wind_known: return
	wind_known=true
	d.remember("wind","西北廊的风掀起了红穗，一路吹向窗纸。")

func hear_wind() -> void:
	if wind_known: return
	wind_known=true
	d.remember("wind","炭笼和西北窗之间，风正好沿着廊檐灌进来。" if hooded else "西北窗外，风把炭笼里一颗火星吹向了窗格。")
	m.cue(&"bell",.36)
	m.say("看看叶子……不挡住，炭火就会落到那扇窗上。" if hooded else "风从廊下转过来……火星是从外头来的。",3.34)

func shutter(closed:bool) -> void:
	d.data.shutter=closed
	m.sound(&"hinge",m.to_global(m.studio.West.WINDOW),.75)
	if time<CONTACT:
		m.say("把挡板落下，试试能不能拦住火星。" if closed else "风又从窗缝里灌进来了。",3.16)
	elif closed:
		if impact_blocked: m.say("板上的焦痕，还在外面。")
		else: late()
	else: m.say("木板抬起来了。",2.1)
	if d.data.n==3 and time<FIRE: listen()
	m.checkpoint()

func rescue() -> void:
	d.data.crossed=true
	frozen=false
	escaped_on_right=m.to_local(m.player.global_position).x<m.studio.GATE.x
	escape_age=.0
	saved_at=time
	d.remember("beam","织针卡住了滑槽。梁下，终于能过人了。")
	m.say("「梁稳了！我这就出来！」",2.812)
	m.cue(&"beam_short",.57)
	if d.data.n==3 and time<FIRE and not urge: toward_dusk()
	m.checkpoint()

func hold_edge() -> void:
	interrupt()
	frozen=false
	seen_fire=true
	caught_edge=time
	pat=1.
	press_weight=.0
	m.sound(&"silk_long",m.studio.woman.global_position,.77)
	d.visit("pat")

func moment(prior:float,now:float) -> void:
	var s:Node3D=m.studio
	var n:int=d.data.n
	if now<prior:
		wait_scene=false
		if now<CONTACT:
			impact_blocked=false
			rally=.0
		if now<FIRE: hooded=false
		if now<FIRE+5.35: failed_vow=false
		if now<FIRE+5.9:
			call_age=.0
			call_number=0
			glance_left=.0
			seen_fire=false
			look_time=0.
			witnessed=0.
			pat=0.
		if now<FIRE+7.4:
			sky_age=.0
			sheltered=.0
			outside_seen=.0
			heard_alarm=false
			stairway=false
			south_view=.0
		if now<FIRE+11.7: answered=false
		if now<FIRE+13.536 and prior>=FIRE+13.536 and not d.data.moved: m.sound(&"gather",s.offering.shards.global_position,.4)
		return
	if prior<.44 and now>=.44 and not greeting and m.state=="day":
		greeting=true
		m.say("「大人，又要落雨了。」",2.43)
		m.sound(&"silk",s.woman.global_position,.44)
	if prior<2.47 and now>=2.47: m.sound(&"tea",s.tea.global_position,.59)
	# Do not talk over the person the player just addressed. A thought
	# about the lamp makes no sense once it is already in their hands.
	if not dawn_line and now>=4.05 and m.state=="day" and m.cast.rest<=.0 and m.line=="":
		dawn_line=true
		if n==2 and d.data.woven and now<16.:
			m.say("又是这个清晨……她带着我织的红线。",4.52)
		elif now<16. and not (n==1 and d.data.moved or n==5 and d.known("warm")):
			dawn_thought(n,s)
	if prior<40. and now>=40. and n<4:
		m.sound(&"knock",s.worker.global_position,.64)
	if prior<93. and now>=93. and n<4:
		m.sound(&"hinge",m.to_global(Vector3(-9.,2.,-2.)),.52)
		if n==1 and d.data.moved: m.say("天都快黑了。应该没事了吧。",3.53)
		elif n==2 and d.data.woven: m.say("她带着那块布，往殿里去了。",3.6)
	if prior<WIND and now>=WIND:
		m.sound(&"beam_short",s.west.global_position,.69)
		if n==2: m.say("「起风了！帮我看看西边的帷子。」",3.9)
		if n==3 and not wind_known: m.tell("西北窗外，炭火要被风吹散了。",4.6)
	if prior<FIRE and now>=FIRE:
		hooded=d.data.brazier
		m.sound(&"ember",m.to_global(s.Threshold.BRAZIER+Vector3.UP),.82)
	if prior<CONTACT and now>=CONTACT:
		impact_blocked=d.data.shutter or hooded
		if impact_blocked and not hooded:
			m.sound(&"latch",m.to_global(s.West.WINDOW),.78)
			m.say("火星被拦下了。那扇窗保住了。",3.3)
			d.remember("shield","挡板上留下了焦痕，背后的窗纸还好好的。")
		elif hooded:
			m.say("火星在笼里灭了。",2.81)
			d.remember("covered","风把一片叶子吹向西窗。这一次，炭火留在了笼里。")
	if impact_blocked and n==3 and not wind_known:
		outside_draught()
	if prior<FIRE+2.1 and now>=FIRE+2.1 and not impact_blocked:
		m.sound(&"paper",m.to_global(s.West.WINDOW),.78)
	if prior<FIRE+4.22 and now>=FIRE+4.22 and impact_blocked and n<3:
		m.sound(&"beam_short",s.rafter.to_global(s.rafter.ORIGIN),.91)
	if prior<FIRE+5.35 and now>=FIRE+5.35:
		m.sound(&"ember" if not impact_blocked else &"beam",m.to_global(s.Offering.DRAPE+Vector3.UP),.87)
		if n<=2 and not see_drape():
			m.say("「快来人！走水啦！」",2.65)
			_alarm()
		if n==3:
			if not d.data.crossed:
				m.say("「门卡住了！我在西间！」",4.7)
				m.sound(&"knock",m.to_global(s.GATE+Vector3.UP),.93)
	if n==1 and now>=FIRE+5.35 and not failed_vow and (see_drape() or call_age>=7.):
		failed_vow=true
		m.say("灯还在我放的地方……怎么又着了？" if not impact_blocked else "西帷保住了，屋顶却还在烧！",4.12)
		if not seen_fire: _alarm()
	if prior<FIRE+8.33 and now>=FIRE+8.33 and n==1:
		m.say("「是她！她手里有火！」",4.79)
	if prior<FIRE+11.97 and now>=FIRE+11.97 and n==2 and not answered:
		answered=true
		m.sound(&"silk_long",s.woman.global_position,.93)
		d.remember("rescue_cloth","是我亲手接的那道红线。她把它压在火上。")
		m.say("是我织的那一梭……她在扑火！",5.27)
	if prior<FIRE+13.536 and now>=FIRE+13.536 and not d.data.moved:
		m.sound(&"porcelain",s.offering.shards.global_position,.78)
	if prior<FIRE+14.3 and now>=FIRE+14.3:
		if n==2 and not impact_blocked:
			m.say("「当心！窗那边还有火星！」",3.66)
			m.sound(&"ember",m.to_global(s.West.WINDOW),.82)
	if n==2 and impact_blocked and prior<FIRE+14.3 and now>=FIRE+14.3:
		m.say("「当心，梁上又掉火了！」",3.52)
		m.sound(&"beam_short",s.beam.global_position,.79)
	if n==3 and not heard_alarm and now>=FIRE+8.4 and prior<now and m.cast.rest<.09:
		heard_alarm=true
		m.say("「大人，南边！快看南边！」",3.3)
		m.sound(&"beam_short",m.to_global(Vector3(-3.,1.,11.)),.92)
	if n==3 and prior<FIRE+14.6 and now>=FIRE+14.6:
		m.say("窗纸还好好的……那边，怎么也烧起来了？",4.62)
	if now>=END and prior<END:
		if n==3:
			m.enter("siege")
			return
		d.remember("first_fire","供桌已经空了。傍晚，火还是来了。")
		m.coming=mini(4,n+1)
		m.enter("collapse")

func dawn_thought(n:int,s:Node3D) -> void:
	match n:
		1:
			m.say("刚才那声瓷响……要是先把供灯移开呢？",5.3)
			m.sound(&"lamp",s.offering.lamp.global_position,.51)
		2: m.say("又是失火那天的清晨……她手里那团红光，是什么？",5.5)
		3:
			if d.data.shutter or d.data.brazier:
				m.say("窗能保住。可西间还有人。",4.13)
			else:
				m.say("窗纸先亮了。得赶在起风前，去西廊外面。",4.95)
		4: m.say("两个人都出去了。那又是谁，走了回来？",5.6)
		5: m.say("嗯。今天，我陪你走一段。",3.77)

func survey(dt:float) -> void:
	var p:Vector3=m.to_local(m.player.global_position)
	var beyond:bool=p.z<-4.28 and p.z>-10.67 and p.x<-3.77 and p.x>-14.4 and p.y>-.5
	var at_fire:bool=time>=FIRE+1.246 and time<=FIRE+3.52
	if beyond and time<FIRE and d.data.n==3 and (p.x>-11.2 or m.focus=="brazier"): listen()
	if beyond and not wind_known:
		if at_fire and ((not hooded and m.studio._sees(m.studio.west.core.position)) or m.studio._sees(m.studio.West.OUTSIDE) or m.focus=="brazier"):
			linger+=dt
			if linger>1.02: hear_wind()
		elif time>FIRE+2.1 and (m.focus=="wind" or m.focus=="brazier" and hooded):
			linger+=dt
			if linger>1.2: hear_wind()
		else: linger=0.

func _alarm() -> void:
	var s:Node3D=m.studio
	var source:Vector3=s.rafter.to_global(s.rafter.ORIGIN) if impact_blocked else m.to_global(s.Offering.DRAPE+Vector3.UP*2.)
	m.sound(&"beam_short",source,1.)
	m.sound(&"tenon",m.to_global(Vector3(-2.6,5.2,3.12)),.63)

func see_drape() -> bool:
	var s:Node3D=m.studio
	var p:Vector3=m.to_local(m.player.global_position)
	if p.distance_to(s.WOMAN)>13.8: return false
	# A glance at the moving fabric or the person holding it counts,
	# even when the bottom edge or the old standing point is obscured.
	if d.data.n==2 and time>FIRE+8.7 and s.panel.visible:
		if s._sees(s.panel.emblem_point(),"woman") or s._sees(s.panel.other,"woman") or s._sees(s.panel.dominant,"woman"): return true
		return s._sees(s.woman.position+Vector3.UP*.76,"woman") or s._sees(s.woman.position+Vector3.UP*1.24,"woman")
	return s._sees(s.woman.position+Vector3.UP*1.24,"woman") or s._sees(s.Offering.DRAPE+Vector3(.05,1.19,.28)) or s._sees(s.Offering.DRAPE+Vector3(.58,2.19,.34))

func _south(dt:float,t:float) -> float:
	if t<6.25: return .64
	# Only unfinished physical actions can hold this part of the fire.
	if not impact_blocked or not d.data.crossed or escape_age<4.26:
		wait_scene=true
		return .0
	if t<9.: return .53 if t>7.82 else .87
	var eye:Vector3=m.to_local(m.eye.global_position)
	var south:=eye.z>6.83 or absf(eye.x)>12.31 and eye.z>1.4
	var seen:=false
	for source in [Vector3(-8.,5.26,25.4),Vector3(8.42,5.12,25.4),Vector3(2.,11.,31.),Vector3(19.,10.,23.),Vector3(-26.,10.,20.),Vector3(1.,19.,36.)]:
		if m.studio._sees(source):
			seen=true
			break
	if seen: outside_seen+=dt
	if south: south_view+=dt
	sky_age+=dt
	stairway=stairway or outside_seen>=1.38 or outside_seen>.46 and south_view>2.01
	# Leave time to find the landing. A guard who stays by the rescued
	# window hears the whole court catch fire and sees it light the paper.
	if not stairway and t>=12.4:
		var before:=sheltered
		sheltered+=dt
		if before<2.1 and sheltered>=2.1:
			m.sound(&"tenon",m.to_global(Vector3(-2.,4.4,7.2)),.94)
			m.say("「这边！跟我走！」",2.54)
		if before<8.8 and sheltered>=8.8:
			m.sound(&"beam",m.to_global(Vector3(.0,5.1,12.)),.99)
			m.say("「大人，南边！快看南边！」",3.4)
		if sheltered<12.6: return .112
	return .39 if t>12.63 else .53

func _west(dt:float,t:float) -> float:
	var first:bool=d.data.n==1
	var looking:=see_drape()
	if looking:
		look_time+=dt
		if look_time>.29: seen_fire=true
		if t>=8.82:
			witnessed+=dt
			glance_left=1.45
	else: glance_left=maxf(.0,glance_left-dt)
	if not seen_fire and t>6.24:
		call_age+=dt
		if first:
			# The empty table and the alarm are evidence even outside.
			# Slow the moment, never require the player to frame a curtain.
			return .079 if call_age<13.6 else .416
		# Keep the rescue available to a late arrival. Wind, alarm,
		# smoke and her reaching hand continue until the first sighting.
		return _call_back()
	if first: return .94 if t<11.82 else LAST_BURN
	# A brief glance or taking the other edge is enough. Do not repeatedly
	# re-lock a spectator because a sleeve moved past their field of view.
	if t>10.84 and witnessed<.66 and glance_left<=.0 and caught_edge<.0:
		call_age+=dt
		return _call_back()
	return .86 if t<11.82 else LAST_BURN

func _call_back() -> float:
	wait_scene=true
	if call_age>float(call_number)*16.:
		call_number+=1
		if call_number>1:
			_alarm()
			if m.line=="" and m.cast.rest<=0.:
				m.say("「压低一点，别让火攀上梁！」" if call_number%2==0 else "「快来人！走水啦！」",3.21)
	return .0

# Only the last running span, never a search or rescue window. The
# prediction uses the same speed as the physical incident, not wall time.
func until_fall() -> float:
	if d.data.n not in [1,2] or time<FIRE+11.82 or wait_scene or frozen or backward or key!="": return -1.
	return maxf(.0,END-time)/LAST_BURN

func fire_speed(dt:float) -> float:
	var t:=time-FIRE
	wait_scene=false
	if t<3.57: return .498 if d.data.n==3 or m.west_lens() else 1.08
	if t<5.93: return .898
	return _south(dt,t) if d.data.n==3 else _west(dt,t)

func _from_the_door() -> void:
	# Short, local exchanges, never conditions for the next morning.
	if m.cast.rest>.14 or frozen: return
	var w:Node3D=m.studio.woman
	var near:float=w.global_position.distance_to(m.eye.global_position)
	if not offered_arm and rally>2.06 and rally<3.32 and near<9.6:
		offered_arm=true
		m.say("「小心脚下，扶着我！」",2.06)
	if not called_back and heard_alarm and rally>5.45 and rally<7.31 and near<11.6:
		called_back=true
		m.say("「大人，您也快走！」",2.88)

func _tomorrow() -> void:
	if m.cast.rest>.0 or m.line!="": return
	if said_goodbye:
		said_goodbye=false
		m.say("好。明儿见。",2.93)
		return
	if d.known("promise") or not d.known("warm"): return
	var woman:Node3D=m.studio.woman
	var face:Vector3=woman.position+Vector3.UP*1.442
	if face.distance_squared_to(m.to_local(m.eye.global_position))>13.: return
	if not m.studio._sees(face,"woman"): return
	said_goodbye=true
	d.remember("promise","她像往常那样，说明天还要给我沏茶。")
	m.say("「明儿个，我还给您沏茶。」",3.09)

func observe(dt:float) -> void:
	if not frozen and key=="":
		# The story can wait for a late arrival while wind and light stay alive.
		# A player's own freeze stops both clocks. Keep the physical hit,
		# cloth contact and shutter on incident time.
		if wait_scene and time>FIRE: air_offset+=dt
		elif time<FIRE: air_offset=.0
		if d.data.n==2 and not d.data.woven and not loom_greeting and m.studio.company.tending and m.line=="" and m.cast.rest<=0.:
			if m.player.global_position.distance_squared_to(m.studio.woman.global_position)<18.:
				loom_greeting=true
				m.say("「大人，搭把手。帮我把这道红线织完。」",3.62)
				m.sound(&"shuttle",m.studio.woman.global_position,.49)
	if d.data.crossed and backward:
		# We keep the needle in place. Only the people retrace their steps.
		var span:=minf(maxf(.0,-current_step),dt*reversing*2.28)
		escape_age=maxf(.0,escape_age-span)
		rally=maxf(.0,rally-span)
	elif d.data.crossed and not frozen and key=="":
		escape_age=minf(6.12,escape_age+dt)
		if escape_age>3.575 and impact_blocked and time>FIRE+4.58:
			if rally<=.42 and rally+dt>.42:
				m.sound(&"silk_long",m.studio.woman.global_position,.71)
			# Stay together at the head of the steps until the player
			# catches up. They never outrun the active part of the story.
			var limit:=11.86 if stairway else LANDING
			rally=minf(limit,rally+dt)
			_from_the_door()
		if escape_age>3.06 and not stamped:
			stamped=true
			m.sound(&"step",m.studio.worker.global_position,.54)
			m.say("「出来了！我能走了！」",2.8)
	if caught_edge>=.0:
		var phase:=time-caught_edge
		if phase<-.03: caught_edge=-1.
		var before:=pat
		pat=clampf(1.-phase*.383,.0,1.) if caught_edge>=.0 else .0
		if before>.927 and pat<=.927:
			m.sound(&"quench",m.to_global(m.studio.Offering.DRAPE),.81)
		press_weight=smoothstep(.012,.09,1.-pat)*smoothstep(.0,.68,pat)
	if d.data.n<4 and not backward: survey(dt)
	elif d.data.n==5: _tomorrow()
	if d.data.n==4 and m.state=="day" and not frozen and key=="" and not backward:
		var foot:Vector3=m.to_local(m.player.global_position)
		# Both the centre of the stair and the outer row of prints meet the
		# turn. A visitor arriving by either side aisle can walk across it.
		if foot.z>17.18 and foot.z<21.68 and foot.y< -2.86 and foot.x> -1.74 and foot.x<5.06:
			m.inquiry.footprints(false)
