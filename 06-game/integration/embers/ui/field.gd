extends "res://integration/embers/ui/view.gd"
## At most one distant lead and one close interaction. The latter always
## comes from Inquiry.best (real distance, view direction and occlusion).
const VERB:={"woman":"与织女说话","man":"与工匠说话","tea":"碰一碰茶碗","south":"推开南门","lamp":"端起供灯","loom":"坐到织机前","gate":"看一看门闩","steps":"看看脚印","book":"翻看值守簿","block":"摸一摸榫头","drape":"帮她压住火","brazier":"看炭笼里的火","farewell":"回望大殿"}
var idle := 0.
var chosen := ""
var arrived := false
var still := 0.
var followed := 0.
var last_pos := Vector3.INF
var last_sight:=Vector3.ZERO
var prev_activity := ""
var near_turn := false
var mark := Vector3.ZERO
var current:=""
var label:=""
var dwell:=.0
var opacity:=.0
var reminder:=.0
var last_advice:=""
var stop_time:=.0
var previous_state:=""
var studied:=false
var quick_help:=false
var asked:=false
var again:=.0
var stalled:=.0
var last_progress:=.0
var reminders:=0
var farewell_heard:=false
var was_frozen:=false
var first_turn:=false
var glance_age:=-1.
var record_help:=.0
const SOUTH_SKY:=Vector3(0.,6.4,26.7)

func reset() -> void:
	again=.0
	stalled=.0
	last_progress=.0
	reminders=0
	farewell_heard=false
	was_frozen=false
	dwell=.0
	arrived=false
	prev_activity=""
	chosen=""
	followed=.0
	site=""
	help_tip=""
	reminder=.0
	last_advice=""
	idle=.0
	still=.0
	stop_time=.0
	current=""
	label=""
	opacity=.0

func note(text:String) -> void:
	var a:=1. if b.reduce else smoothstep(.0,.29,m.lifetime)
	b.subtitle(text,1009.,a,27)

func _focus(dt:float) -> void:
	var picked:String=m.focus if m.state in ["day","protect","today","after"] else ""
	if was_frozen!=m.day.frozen:
		was_frozen=m.day.frozen
		dwell=.0
		still=.0
	if picked!=current:
		current=picked
		dwell=.0
		if picked!="": opacity=.0
	dwell+=dt
	var ready:bool=picked!="" and m.tip=="" and not m.day.backward and (m.state!="day" or m.day_age>1.72)
	if ready and picked=="lamp" and d.data.moved and chosen!="lamp" and m.state=="day" and d.data.n==1:
		# The just-set lamp is now a landmark. A fresh approach still
		# offers a second pickup, without drowning out the call for help.
		ready=m.age>4.5 and not m.day.beckoning()
	if ready and picked=="tea":
		ready=m.eye.is_position_in_frustum(m.to_global(m.inquiry.spots[picked]))
		# The cup sits under the opening sightline. It is still usable,
		# but let a deliberate glance, step or map choice invite a sip.
		if d.data.n==1 and not d.data.moved and chosen!="tea":
			ready=ready and (m.orbit.pitch<-.343 or m.to_local(m.player.global_position).distance_squared_to(m.studio.START)>.205)
	# A still gaze may just be enjoying the scene. A new approach,
	# looking away and back, or asking for help recalls the key.
	if ready and dwell>6.8 and still>4.4 and not m.day.frozen:
		ready=picked==site and (dwell<9.2 or picked in ["guard","drape","gate"])
	if ready: label=sentence()
	if b.reduce: opacity=1. if ready else 0.
	else: opacity=move_toward(opacity,1. if ready and dwell>.09 else .0,dt*7.2)


func choose(k:String) -> void:
	chosen=k if m.inquiry.can_track(k) else ""
	site=goal()
	help_tip=""
	reminder=.0
	m.route.step(site,.35)
	arrived=false
	followed=17.
	idle=0.
	m.overlay("")
	m.tip=""
	m.line=""

func route_hint() -> String:
	if site=="" or m.state=="day" and m.day.frozen: return next_step()
	if site=="farewell" and m.inquiry.on_square() and m.focus!="farewell": return "转身，望向大殿"
	if site=="wind" and d.data.n==3 and not m.day.wind_known and not m.day.missed() and (d.data.shutter or d.data.brazier) and m.focus in ["wind","brazier"]:
		return "站在窗外，看风怎样吹动红穗"
	if site==m.focus and sentence()!="": return "E　"+sentence()
	if site.begins_with("seal_"): return m.album.hint(site)
	if site=="wind" and m.focus=="brazier" and not d.data.brazier: return "E　合上铜网，看看风会把火星带到哪里"
	if site=="wind" and m.inquiry.at_window(): return "从西间出门，沿西廊绕到窗外"
	if site=="drape" and m.day.see_drape():
		if m.day.time<125.34: return "就在这里，留意她手里的红纬" if d.data.woven else "就在这里，看看傍晚的西帷"
		if m.day.caught_edge>=.0: return "看她手里的布，火退下去了"
		return "朝西帷走近些，留意她的手"

	var p:Vector3=m.to_local(m.player.global_position)
	var target:Vector3=m.inquiry.spots[site]
	if site=="vista" and p.z<=6.7:
		if p.z< -4.4: return "沿西廊往南，绕到殿前石阶"
		if p.x< -9.5: return "沿廊往南走，抬头看南门"
		if p.z< -.74 and p.x< -3.7: return "从刚抬起的梁下出去，穿过南门"
		return "跟着两人出南门，抬头看远处的火光"
	if site=="drape" and m.studio.east.inside(p)<.5: return "从织房西门出去，沿青幡回殿看西帷"
	if site=="vista" and p.z>6.7 and p.z<24.:
		var horizon:Vector3=m.eye.to_local(m.to_global(SOUTH_SKY))
		var angle:=atan2(horizon.x,-horizon.z)
		if absf(angle)>2.06: return "转过身，望向南边门楼上空"
		if absf(angle)>.71: return ("往左" if angle<.0 else "往右")+"看，南边的天空映红了"
		return "看南面屋檐上方，浓烟越过了院墙"
	if site=="farewell":
		if p.z<-.9 and p.x<-.8: return "沿西廊往南，下正阶，到广场回望大殿"
		if p.x>15. and p.z>4.: return "走出织房，往西到广场，回望大殿"
		if p.z<5.: return "从南门出去，下正阶，在广场回望大殿"
		if p.z>25. or absf(p.x)>6.: return "到正阶脚下的广场，站在中间回望大殿"
		return "走下正阶，在广场上转身看大殿"
	var facing:Vector3=m.eye.to_local(m.to_global(target))
	var turn:=atan2(facing.x,-facing.z)
	if site=="drape" and absf(p.x)<9.5 and p.z>4.5 and p.z<12.:
		if absf(turn)>1.73: return "回头进殿，去看西边的帷子"
		return "穿过南门，看向殿内西边的帷子"
	if Vector2(p.x-target.x,p.z-target.z).length()<4.72 and absf(turn)>1.05:
		var name_:String=m.inquiry.NAMES[site]
		return name_+"就在身后，转身看看" if absf(turn)>2.35 else ("向左转，靠近" if turn<0. else "向右转，靠近")+name_
	if m.inquiry.nearby.has(site):
		if m.route.dest==site and m.route.length>5.36 and m.route.next.distance_to(target)>1.26 and m.inquiry.nearby[site].begins_with("视线被"):
			var detour:Vector3=m.eye.to_local(m.to_global(m.route.next))
			if absf(detour.x)>.37: return "前面有遮挡，往"+("左" if detour.x<0. else "右")+"绕到"+m.inquiry.NAMES[site]+"前"
		return m.inquiry.nearby[site]
	if m.route.abroad:
		return "从北门回院" if m.route.ways.gate==m.route.ways.NORTH else ("穿西边的小门回院" if m.route.ways.gate==m.route.ways.WEST else "过三券门，沿石阶回殿")
	if site=="loom" or site in m.inquiry.GARMENTS:
		if m.studio.east.inside(p)<.35: return "织机在西门旁" if site=="loom" else "沿织机旁的过道，靠近衣架"
		if p.y<-2.7: return "循青幡，到东织房里"
		if p.z<-4.: return "沿北廊往东，下东侧石阶"
		if p.z>4.5: return "青幡在东，沿左手石阶下去"
	if site=="lamp":
		if m.studio.east.inside(p)<.3: return "从织房西门出去，沿石阶上台回殿"
		if p.y<-1. and p.z>8.: return "上石阶，穿南门，供桌就在殿内东侧"
	if site=="steps":
		if p.y<-2.84 and p.z>15.: return "走近正阶下折回的鞋印，不用按键" if d.data.n==4 else "正阶脚下，找一行折回的鞋印"
		if p.z>8.: return "下正阶，仔细看看脚下"
	if site=="book" and p.z<4.66: return "南门内东边，有一本值守簿"
	if site=="wind":
		if p.z<-4.4 and p.y>-.2: return "沿北廊找有赤穗的窗格"
		if p.x<-9.41 and p.y>-.2: return "沿西廊往北，走过炭笼再右转"
	if site in ["gate","woman","drape","window"]:
		if p.y<-1. and p.z>8.: return "循石阶上台，穿南门进殿"
		if p.z<-4.45:
			var exit_side:bool=m.route.next.x<-9.5
			return ("绕西侧门进殿" if exit_side else "从北面回殿")+"，去"+("西间" if site in ["gate","window"] else "西帷")
		if absf(p.x)>9.63: return "沿廊折回殿内，往西间走"
		if site in ["gate","drape"] and p.z<4.52:
			var where:="西帷" if site=="drape" else "西间的门"
			if absf(turn)>2.28: return "转过身，去"+where+"旁"
			if absf(turn)>.57: return ("向左转，靠近" if turn<.0 else "向右转，靠近")+where
			if not m.eye.is_position_in_frustum(m.to_global(target)):
				return ("抬头看" if facing.y>.0 else "低头看")+where
			return "绕过殿柱，靠近"+where
		if site=="gate": return "殿内西侧，靠近卡住的门"
	return next_step()
var site := ""
var marker_ok := false
var help_tip := ""


func goal() -> String:
	if chosen!="" and m.inquiry.can_track(chosen): return chosen
	return _story_goal()

func _story_goal() -> String:
	if m.state!="day" or m.touring: return ""
	match d.data.n:
		1: return "lamp" if not d.data.moved else "drape"
		2: return "loom" if not d.data.woven else "drape"
		3:
			if not m.day.impact_blocked and not (d.data.shutter or d.data.brazier) or m.day.missed(): return "wind"
			if not d.data.crossed: return "gate"
			return "vista" if not m.day.stairway else ""
		4: return "steps"
	return ""

func next_step() -> String:
	if m.touring and m.state=="day" and site=="":
		if m.player.swimming: return "朝岸边游，踩到浅滩就能站起来。"
		return "C 在集章册里选一枚标路，Tab 查看方位图。"
	if m.state=="bearing": return "找一块平地，按 E 放稳供灯"
	if m.state=="after": return "靠近旧址，听一听从前的声音"
	if m.day.frozen: return "时间停住了。轻点右键或 Q 继续"
	match site:
		"lamp": return "供灯在殿内东侧，走近按 E 端起"
		"wind":
			if m.day.missed():
				if d.data.shutter or d.data.brazier: return "按住右键倒回起风前，或在挡板或铜网前再按 E"
				return "先放下窗前挡板，或把炭笼罩上"
			if m.day.time>122.: return "去西北窗外，看看挡板与炭笼之间的风"
			if m.focus=="wind" and not d.data.shutter: return "落下挡板，看看风会把火星带到哪儿"
			return "从殿外绕到西北窗下，看看风往哪吹"
		"drape":
			if m.day.time>128.7 and d.data.n==2 and m.to_local(m.player.global_position).distance_to(m.studio.WOMAN)<5.: return "往下看，她手里拿着什么？"
			if d.data.n==2 and d.data.woven: return "回到西帷，看她把那道红纬带去了哪儿"
			return "回到殿内，看看西边垂下的帷子"
		"loom": return "跟着织女，沿青幡走到东织房"
		"self":
			return "沿正阶回殿，看看门里那个人"
		"steps": return "走下正阶，找那行折回的脚印"
		"book": return "南门内右边，翻开值守簿"
		"vista":
			if m.day.south_view>1.4: return "抬头看向南边，门楼上方的天色变了"
			return "跟着工匠出南门，看看院墙那边"
		"gate": return "回到殿里，帮工匠抬起西间的门梁"
		"robe": return "到东织房看一眼衣样"
		"tea": return "南门内，西边柱旁的茶盘上"
		"farewell": return "在正阶前回望大殿"
	if d.data.n==5: return "想走时，到广场上再看一眼大殿"
	return "四处走走，听听附近的声音"

func landing() -> String:
	var place:MeshInstance3D=m.studio.carrying.support
	if not place.visible: return "退开一点，到平地再放"
	if not m.eye.is_position_in_frustum(place.global_position): return "低头看落点，放稳供灯"
	return "放在金圈里"

func help() -> void:
	dwell=.0
	again=12.
	record_help=5.4
	match m.state:
		"history","opening": m.tell("我是守陵人。鼠标环顾，WASD 走动。")
		"collapse":
			if m.coming==1: m.tell("听到铃响，按住右键或 Q，回到清晨。")
		"brocade":
			var frame:Node3D=m.studio.silk.rack
			if m.studio.silk.close_up: m.tell("拖动移光，右键看全幅，Esc 离开。",4.4)
			elif frame.robe.style==3: m.tell("拖动移光，右键细看，Esc 离开。",4.4)
			else: m.tell("拖动移光，右键细看。点木架左边的木牌翻面，Esc 离开。",5.4)
		"thread":
			if d.data.woven: m.tell("按 Esc 起身。")
			elif m.inquiry.hot: m.tell("碰到金线了，松手回梭。")
			else: m.tell("按住 E，红线碰到金线时松手。Esc 可随时起身。",4.6)
		"rewind": m.tell("按住右键或 Q，回到天亮。")
		"restore": m.tell(m.part.guidance(),3.6)
		"beam": m.tell("按住 E 抬起横梁，工匠就能出来。")
		"bearing": m.tell("E　"+landing())
		"print","book","sip": m.tell("按 Esc 回去。")
		"after": m.tell("靠近旧址，听听从前的声音。按回车收起记忆。")
		"day","today","protect":
			# H recovers the story path, even when an optional map pin was left behind.
			if m.touring and not m.inquiry.can_track(chosen):
				chosen=""
			elif m.state=="day" and d.data.n==5 and not m.touring:
				farewell_heard=true
				if chosen!=m.focus or chosen=="": chosen="farewell"
			elif m.day.beckoning() or arrived and not chosen.begins_with("seal_") or not m.inquiry.can_track(chosen):
				chosen=""
			m.route.step(goal(),.35)
			site=goal()
			followed=17.
			idle=.0
			reminder=.0
			help_tip=route_hint()
			m.tell(help_tip,5.11)

func tick(dt:float) -> void:
	if m.modal!="": return
	record_help=maxf(.0,record_help-dt)
	if previous_state!=m.state:
		glance_age=-1.
		last_advice=""
		reminder=.0
		still=.0
		if m.state=="brocade":
			quick_help=m.studio.silk.tutorial and not studied
			studied=true
		previous_state=m.state
	if m.state=="brocade" and m.studio.silk.moved_light and not m.studio.silk.visited_flip and not first_turn:
		if glance_age<.0: glance_age=.0
		if m.studio.silk.zoom<.06 and m.line=="": glance_age+=dt
		if glance_age>=4.5: first_turn=true
	_focus(dt)
	if m.state not in ["day","after"]:
		idle=.0
		return
	# Turning to face the selected object is not the interaction. Keep the
	# chosen lead through the turn and clear it on use or departure.
	if chosen!="":
		if not m.inquiry.can_track(chosen) or m.day.beckoning() and followed<=0. and chosen!=_story_goal():
			chosen=""
		elif chosen==m.focus:
			arrived=true
			followed=0.
		elif arrived and m.player.global_position.distance_to(m.to_global(m.inquiry.spots[chosen]))>5.6:
			chosen=""
	else: arrived=false
	var key := goal()
	if key!="" and key==m.focus: followed=.0
	if help_tip!="" and (m.tip!=help_tip or site!=key or m.focus==site and not help_tip.begins_with("E　") and not m.day.frozen or help_tip.begins_with("E　") and m.focus!=site):
		if m.tip==help_tip: m.tip=""
		help_tip=""
	var activity:=key+"#"+str(m.day.beckoning())+"#"+str(d.data.views.size())+"#"+str(d.chapter())
	if activity!=prev_activity:
		idle=0.
		reminder=.0
		last_advice=""
		again=.0
		stalled=.0
		reminders=0
		prev_activity=activity
	if b.opened<.08 or site!=key or b.switched<.05: still=0.
	if m.player.global_position.distance_squared_to(last_pos)>.49 or last_sight.dot(m.eye.global_basis.z)<.952:
		last_pos=m.player.global_position
		last_sight=m.eye.global_basis.z
		still=0.
	site=key
	still+=dt
	idle+=dt
	followed=maxf(0.,followed-dt)
	m.route.step(key,dt)
	# Don't spend five seconds asking for a turn after it has been made.
	# Keep only the remaining time on this request, never extend it.
	if help_tip!="" and m.tip==help_tip and not m.day.backward:
		var guidance:=route_hint()
		if guidance!=help_tip:
			help_tip=guidance
			m.tip=guidance
	_advice(dt)
	marker_ok=false
	near_turn=false
	if site=="" or m.focus==site or m.line!="" or followed<=0. and reminder<=.0:
		return
	var real:Vector3=m.inquiry.spots[site]
	mark=real
	if m.route.dest==site and m.route.trail.size()>2 and m.route.length>3.1:
		mark=m.route.next
		near_turn=mark.distance_to(real)>1.26
	if site=="vista" and m.to_local(m.eye.global_position).z>6.7:
		mark=SOUTH_SKY
		near_turn=false
	var point: Vector3=m.to_global(mark)
	if not m.eye.is_position_in_frustum(point):
		return
	var ray := PhysicsRayQueryParameters3D.create(m.eye.global_position,point,5)
	var hit: Dictionary = m.player.get_world_3d().direct_space_state.intersect_ray(ray)
	marker_ok=hit.is_empty() or hit.collider.get_meta("witness","")==site or hit.position.distance_to(point)<.26

# Elapsed time without a useful sighting, independent of how many times
# the gaze crosses a distractor. A partial sighting must never silence help.
func _advice(dt:float) -> void:
	reminder=maxf(.0,reminder-dt)
	again=maxf(.0,again-dt)
	var daylight:bool=m.state=="day"
	var frozen:bool=daylight and m.day.frozen and not m.day.backward
	stop_time=stop_time+dt if frozen else .0
	var waiting:bool=daylight and m.day.beckoning() and not frozen
	var progress:float=m.day.outside_seen if site=="vista" else m.day.look_time+m.day.witnessed
	if not waiting or not is_equal_approx(progress,last_progress):
		stalled=.0
		if waiting: reminder=.0
	else: stalled+=dt
	last_progress=progress
	if m.day.backward or m.grove.active or m.reading or m.tip!="" or m.line!="" or not m.assist or m.state=="after":
		reminder=.0
		return
	if daylight and d.data.n==5:
		if not farewell_heard and m.tutorial and m.day_age>41. and still>8. and opacity<.05 and chosen=="":
			farewell_heard=true
			last_advice="临走前，想在广场上再看一眼大殿。"
			reminder=3.93
			m.sound(&"bell",m.to_global(m.inquiry.spots.farewell),.3)
		return
	var distracted:bool=dwell>6.8 and still>4.4 and site!="" and site!=m.focus
	if m.focus!="" and not distracted and stop_time<9. and stalled<5.:
		reminder=.0
		return
	if not asked and m.tutorial and d.data.n==1 and m.day_age>10.51 and not d.known("map") and not frozen and not waiting:
		asked=true
		last_advice="迷路时按 H 问路，Tab 看地图。"
		reminder=3.41
		return
	if (site=="" and not frozen) or reminder>.0 or again>.0 or followed>0. and stalled<8.: return
	if not frozen and site=="drape" and m.day.see_drape() and stalled<5.: return
	if not frozen and site=="vista" and (m.day.stairway or m.day.outside_seen>0. and stalled<4.): return
	var nearby:bool=still>4.4 and m.inquiry.nearby.has(site)
	var lost:bool=idle>16. and (still>5.7 or idle>31.)
	if frozen:
		if stop_time<8.5: return
	elif not (lost or nearby or stalled>4.6): return
	# Waiting in a scene is never a deadline. Refresh short cues after a
	# quiet gap, independently of whether the last wording was identical.
	var words:=route_hint()
	if words==last_advice and not (frozen or waiting or lost): return
	last_advice=words
	reminder=4.56
	again=13.4 if reminders<2 else 19.
	reminders+=1
	if not waiting or frozen or m.minimal: return
	if site=="drape":
		var hot:Vector3=m.studio.rafter.ORIGIN if m.day.impact_blocked else m.studio.Offering.DRAPE+Vector3.UP
		m.sound(&"ember",m.to_global(hot),.88)
	elif site=="vista":
		m.sound(&"beam_short",m.to_global(SOUTH_SKY),.77)
	elif site=="gate":
		m.sound(&"knock",m.to_global(m.studio.GATE+Vector3.UP),.84)

func _beacon() -> void:
	if site.is_empty() or m.line!="" or m.focus==site or m.day.frozen: return
	var point:Vector3=m.to_global(mark)
	var rel:Vector3=m.eye.to_local(point)
	var p:=b.project(point) if rel.z<0. else Vector2(-100,-100)
	var fade:=smoothstep(.0,.4,maxf(followed,reminder))
	var tint:=Color(GLOW,.87*fade)
	if marker_ok and Rect2(95,123,1730,749).has_point(p):
		p+=Vector2(65,4) if site in ["woman","man","self"] else Vector2(0,-30)
		b.gem(p,10.,Color(NIGHT,.61*fade))
		b.gem(p,7.8,tint)
		b.gem(p,4.,Color(NIGHT,.72*fade))
	elif followed>.0 or stalled>5. and reminder>.0:
		var angle:=atan2(rel.x,-rel.z)
		var dir:=Vector2(signf(angle),0)
		if absf(angle)<.49: dir=Vector2(0,-1. if near_turn or rel.y>0. else 1.)
		p=Vector2(960,524)+dir*Vector2(850,298)
		var u:=dir.orthogonal()*8.
		b.stroke([p-dir*8.-u,p+dir*3.,p-dir*8.+u],Color(NIGHT,.54*fade),5.)
		b.stroke([p-dir*8.-u,p+dir*3.,p-dir*8.+u],tint,2.2)

func brocade() -> void:
	var silk:RefCounted=m.studio.silk
	if m.tip!="": note(m.tip)
	elif not m.tutorial or m.line!="": return
	elif quick_help and not silk.moved_light and m.age<4.55:
		var a:=smoothstep(.59,.93,m.age)*(1.-smoothstep(4.21,4.55,m.age))
		b.subtitle("拖动移光，右键细看，Esc 离开",1022.,a,26)
	elif glance_age>=1.12 and not first_turn and not silk.visited_flip and silk.zoom<.06:
		var a:=smoothstep(1.12,1.44,glance_age)*(1.-smoothstep(4.06,4.5,glance_age))
		b.subtitle("点左侧木牌翻面，Esc 离开",1022.,a,26)
	elif not silk.moved_light and m.assist and m.age>19. and fmod(m.age-19.,31.)<3.8:
		b.subtitle("拖动移光，右键细看，Esc 离开",1022.,1.,26)

func sentence() -> String:
	var k:String=m.focus
	if k=="tree": return "回到树下" if m.grove.active else "攀上树干"
	if k in m.inquiry.GARMENTS: return "细看衣样"
	if k=="loom" and not m.touring and d.data.n==1 and not d.data.woven: return "看看梭上的红线"
	if k=="loom": return "看看织好的火章" if d.data.woven else "按住送梭，到金线松手"
	if k=="tea" and (m.touring or d.data.n==5) and not m.studio.cup.tasted: return "喝完这碗茶"
	if k=="gate" and d.data.n==3: return "按住抬起横梁" if d.data.pinned else "按住，别闩抬梁"
	if m.day.missed() and (k=="brazier" and d.data.brazier or k in ["wind","window"] and d.data.shutter): return "再试一次，回到风起前"
	if k=="brazier": return "掀开铜网" if d.data.brazier else "合上铜网，拦住飞火"
	if k in ["wind","window"]: return "升起挡板" if d.data.shutter else "放下挡板"
	if k in m.studio.echoes.loci: return "想起这里的"+{"echo_lamp":"灯盏","echo_hand":"红衣","echo_screen":"窗格","echo_loom":"梭声"}[k]
	return VERB.get(k,"")

func explore() -> void:
	if m.grove.active:
		if m.grove.direction==0: b.speak("回到树下","E")
		return
	if m.state=="day" and m.day.backward:
		b._time_curve(1.-m.day.time/m.day.END)
		return
	if followed>0. or reminder>.0 and (idle>16. or stalled>4.) and m.assist:
		_beacon()
	if m.tip!="":
		note(m.tip)
	elif opacity>.0 and not (reminder>0. and (m.day.frozen or m.focus!=site or stalled>4.)):
		b.speak(label,"E",-1.,1002.,false,smoothstep(.0,1.,opacity))
	elif m.line=="":
		if m.album.pick_age<5.55 or b.vow.note(m): return
		if m.touring and m.tutorial and m.day_age>1.4 and m.day_age<6.1:
			b.subtitle("WASD 漫步　·　空格跳跃　·　左键挥拳　·　V 切换视角",1008.,smoothstep(.0,.38,6.1-m.day_age),26)
		elif m.touring and m.tutorial and m.day_age>=6.1 and m.day_age<11.2 and chosen=="":
			b.subtitle("走近绣章即可入册　·　C 集章册　·　按住 %s 点选近章"%m.album.modifier_key,1008.,smoothstep(.0,.38,11.2-m.day_age),26)
		elif reminder>0.:
			b.subtitle(last_advice,1009.,smoothstep(.0,.34,reminder),27)
		elif m.tutorial and not b.seen_move and m.state=="day" and d.data.n==1 and m.day_age>2.8 and m.day_age<10.4:
			b.speak("走动，鼠标环顾","WASD")
		elif m.state=="after" and m.age>.65 and m.age<4.3:
			b.speak("收起记忆","回车",-1.,1002.,false,smoothstep(.0,.38,4.3-m.age))
