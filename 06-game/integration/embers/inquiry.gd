extends RefCounted
## Site access depends on chapter, actual feet position and line of sight.
## Ownership of input stays with Case. No automatic walk to the target.
const GARMENTS:=preload("res://integration/embers/brocade/robe.gd").TAGS
const NAMES := {"robe":"黄地衮服","robe_red":"朱地衮服","robe_jade":"墨绿通袖夹衣","robe_bunny":"玉兔万寿女衣","south":"南门","wind":"窗外","brazier":"炭笼","drape":"西帷","lamp":"供灯","block":"东架","loom":"织架","woman":"织女","man":"工匠","gate":"西间",
	"window":"窗格","chip":"焦黑的碎片","steps":"足迹","book":"门房 · 值守簿","self":"那个人","farewell":"正阶前","echo_lamp":"供灯旧址","echo_screen":"窗下","echo_hand":"西帷下","echo_loom":"织房旧址","vista":"南阶","bell":"裂铃","tea":"茶碗"}
var spots := {}
# Preserve the last probe for the keeper's hints. A sight line that
# failed behind a post must never offer the action itself.
var nearby:={}

var m: Node3D
var d: RefCounted
var world: Node3D
var hot:=false
var loom_back:=.0
var weft_line:=""
var action:=""
var cooldown:=0.
var voice:={}
var free_to_leave:=false
var chapel:=false

func _init(owner_node: Node3D) -> void:
	m = owner_node
	d = m.ledger
	world = m.studio
	spots = {
		"south":world.Threshold.SOUTH, "wind":world.West.OUTSIDE,
		"brazier":world.Threshold.BRAZIER+Vector3.UP*1.35,"drape":world.Offering.DRAPE+Vector3(0,1.2,.28),
		"lamp":world.LAMP, "block":world.shop.BLOCK, "loom":world.LOOM+Vector3(0,.91,.255),
		"woman":world.WOMAN+Vector3.UP*1.35,"man":world.WORKER+Vector3.UP*1.35,
		"gate":world.GATE+Vector3(0,1.37,.14),
		"window":world.West.WINDOW+Vector3.BACK*.087,"chip":world.west.chip.position+Vector3.UP*.084,
		"steps":world.Remnants.STEPS,"book":world.Remnants.BOOK,"self":world.Remnants.GUARD+Vector3.UP*1.275}


	for stand in world.east.stands:
		spots[stand.get_meta("witness")]=m.to_local(stand.to_global(stand.touch))
	spots["vista"]=Vector3(0.,.3,9.12)
	spots["farewell"]=Vector3(.0,-3.162,19.65)
	spots["tea"]=world.tea.position+world.tea.seat+Vector3.UP*.052
	spots.merge(world.echoes.loci)

func reset() -> void:
	hot=false
	loom_back=0.
	action=""
	cooldown=.0
	voice.clear()
	chapel=false
	free_to_leave=false
	spots.lamp=world.LAMP

func on_square() -> bool:
	var p:Vector3=m.to_local(m.player.global_position)
	return absf(p.x)<6. and p.z>=17.19 and p.z<25.78 and p.y<-2.63

func at_window() -> bool:
	var p:Vector3=m.to_local(m.player.global_position)
	return p.x<-5. and p.x>-9.76 and p.z<-1.21 and p.z>-4.24

func active() -> Array:
	var n:int=d.data.n
	if m.state=="after": return world.echoes.loci.keys()
	if m.state!="day": return []
	var all:=["loom","woman","man","tea","book","block"]
	all.append_array(GARMENTS)
	if m.day.time<131. or d.data.moved: all.push_front("lamp")
	if world.court.turn<.87: all.push_front("south")
	if m.touring:
		all.erase("book")
		all.erase("south")
		return all
	if n!=5:
		all.append_array(["wind","brazier","window"])
		if n!=4: all.append("steps")
		if not d.data.crossed: all.append("gate")
		if m.day.time>125.34 and n<3 and m.day.caught_edge<.0: all.push_front("drape")
	elif on_square(): all.push_back("farewell")
	return all

# A destination can be an observation site before it becomes a nearby
# E action. Today's echoes and the last morning have distinct destinations.
func can_track(k:String) -> bool:
	if not spots.has(k): return false
	if k.begins_with("seal_"): return m.album.can_track(k)
	if m.state=="day":
		if k=="farewell": return d.data.n==5
		if k=="steps" and d.data.n==4: return true
		if k=="self": return false
		if k=="vista": return d.data.n==3 and d.data.crossed and not m.day.stairway
		if k=="drape": return not m.touring and d.data.n<3 and (d.data.moved if d.data.n==1 else d.data.woven)
		if k=="woman" and (not world.woman.visible or m.day.time>124.94) or k=="man" and (not world.worker.visible or m.day.time>119.): return false
	return k in active()

# Ask from the nearest free side, relative to the current view. A pillar
# can hide the wick even when the table is already within arm’s reach.
func _around_post(point:Vector3) -> String:
	var eye:Vector3=m.eye.global_position
	var across:Vector3=m.eye.global_basis.x
	var space:=m.get_world_3d().direct_space_state
	for distance:float in [.46,.88,1.24]:
		for sign_:float in [-1.,1.]:
			var side:=eye+across*distance*sign_
			if not space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,side,5)).is_empty(): continue
			var hit:=space.intersect_ray(PhysicsRayQueryParameters3D.create(side,point,5))
			if hit.is_empty() or hit.collider.get_meta("witness","")=="lamp" or hit.position.distance_to(point)<.23:
				return "往"+("左" if sign_<.0 else "右")+"挪一步，就能看见供灯"
	return ""

func best() -> String:
	nearby.clear()
	if m.grove.active: return "tree"
	if not m.player.is_on_floor() or m.player.swimming or m.player.swing>=.0:
		return ""
	var found := ""
	var score := 100.
	var feet:Vector3=m.to_local(m.player.global_position)
	for k in active():
		if k=="wind" and feet.z>-4.38: continue
		if k=="window" and feet.z<-4.1: continue
		if k=="farewell": continue
		if k=="woman" and (m.day.time>124.94 or not world.woman.visible): continue
		if k=="man" and m.day.time>119.: continue
		if k=="man" and d.data.n==3 and feet.z>-1.4 and spots.man.z<-1.5: continue
		if not spots.has(k):
			continue
		var point: Vector3 = m.to_global(spots[k])
		var to: Vector3 = point-m.player.global_position
		var dist := Vector2(to.x,to.z).length()
		var reach := 3.18 if k in ["wind","drape","woman","self"] else (2.64 if k in ["loom","robe","gate","window"] else 2.38)
		if k=="lamp": reach=2.89
		if k=="tea": reach=3.15
		if k in GARMENTS: reach=2.54
		if absf(to.y)>2.46 or dist>=reach+1.44:
			continue
		var tag:String=NAMES.get(k,"")
		var rel: Vector3 = m.eye.to_local(point)
		var yaw := absf(atan2(rel.x,-rel.z))
		var pitch := absf(atan2(rel.y,Vector2(rel.x,rel.z).length()))
		var cloth_hit:=false
		if m.touring and not m.orbit.first_person:
			# Judge reach from the body even when the trailing camera is
			# on the far side of a post or a rack.
			var local:=Vector2(to.x,to.z).rotated(m.orbit.yaw)
			if local.y>.28 and dist>.58: continue
		if k in GARMENTS:
			var frame:Node3D=world.east.stands[GARMENTS.find(k)]
			if frame.to_local(m.eye.global_position).z<.205: continue
			var hit_silk:Vector3=frame.local_hit(m.eye,m.eye.get_viewport().get_visible_rect().get_center())
			cloth_hit=absf(hit_silk.x)<1.16 and absf(hit_silk.z)<.74
			if not cloth_hit and (yaw>.289 or pitch>.336):
				nearby[k]="转向"+tag
				continue
		var low:bool=k in ["steps","chip"] and dist<1.64
		if k=="steps" and d.data.steps and m.orbit.pitch>-.37: continue
		# Keep the gaze on the object, with more room for nearby hands.
		var close_by:=1.-smoothstep(.32,1.65,dist)
		var allowance:=.258+.336*close_by
		if k in ["drape","gate","south","self","woman","man"]: allowance+=.114
		if k in ["steps","loom"]: allowance+=.048
		if k==m.focus: allowance+=.047
		if not cloth_hit and yaw>allowance and not (low and dist<.66 and m.orbit.pitch<-.39):
			nearby[k]="转过身，"+tag+"就在身后" if yaw>2.34 else ("往左看，" if rel.x<0. else "往右看，")+tag+"就在旁边"
			continue
		var vertical:=.395+.283*close_by
		if k in ["steps","gate","drape","self","woman","man","south"]: vertical+=.145
		if not cloth_hit and pitch>vertical and not (low and m.orbit.pitch<-.314):
			nearby[k]=("低头看，" if rel.y<0. else "抬头看，")+tag+"就在眼前"
			continue
		var from:Vector3=m.player.global_position+Vector3.UP*1.47 if m.touring and not m.orbit.first_person else m.eye.global_position
		var test := PhysicsRayQueryParameters3D.create(from,point,5)
		var hit: Dictionary = m.player.get_world_3d().direct_space_state.intersect_ray(test)
		if k not in ["gate","steps"] and not hit.is_empty() and hit.collider.get_meta("witness","")!=k and hit.position.distance_to(point)>.23:
			var side:=_around_post(point) if k=="lamp" and not d.data.moved else ""
			nearby[k]=side if side!="" else "视线被挡住了，绕到"+tag+"跟前"
			continue
		if dist>=reach:
			nearby[k]="快到"+tag+"了，再靠近两步"
			continue
		var weight := yaw+.4*pitch+.12*dist
		if k=="window": weight-=.18
		if cloth_hit: weight-=.43
		if k in ["lamp","drape","gate","self"]: weight-=.46
		if weight<score:
			score = weight
			found = k
	if found=="" and m.state=="day": found=m.grove.nearby(feet)
	if found=="" and m.state=="day" and d.data.n==5 and on_square():
		var gaze:Vector3=m.eye.to_local(m.to_global(Vector3(0,3.76,2.38)))
		if absf(atan2(gaze.x,-gaze.z))<.755 and absf(m.orbit.pitch)<1.14: return "farewell"
		nearby.farewell="回过身，再看一眼大殿"
	return found

func footprints(close:bool) -> void:
	d.data.steps=true
	d.remember("turn","两行鞋印下了石阶。还有一行，走到半途，又走了回去。")
	m.sound(&"step",m.to_global(spots.steps),.48)
	if d.data.n==4:
		m.day.interrupt()
		m.day.retrace=.0
		m.day.heel_rest=.0
		m.day.returned_step=-1
		m.hud.field.chosen=""
		m.enter("trace")
	else:
		if close: m.enter("print")
		m.say("到这里又转了身。往回走的，是谁？",4.)
	m.checkpoint()

func converse(person:String) -> void:
	var near_loom:bool=world.woman.position.x>15.95 and world.woman.position.z<16.57
	var place:=person
	if person=="woman":
		if near_loom: place+="_room"
		if world.shower.amount>.24: place+="_shower"
	var index:int=voice.get(place,0)
	var replies:Array
	var n:int=d.data.n
	if person=="woman":
		d.visit("woman")
		if m.touring:
			replies=["「大人，又要落雨了。」","「廊下有青色布幡。跟着我，去东织房吧。」"]
			if near_loom:
				replies=["「你接的这一梭，我给你留着呢。」","「你帮我织的那一截，我一直带着。」"] if d.data.woven else ["「我给你绷着经线。你来送梭。」","「昨日剩的红线，正好够再织一朵。」"]
		elif n==5 and world.shower.amount>.24:
			replies=["「雨过了，就能看见那座山。」","「等我织完这一行，咱们就回去。」"]
		elif n==5:
			replies=["「等我织完这一行，咱们就回去。」" if d.known("warm") else "「今天别走那么急，喝口茶吧。」","「雨过了，就能看见那座山。」"]
		elif n==1 and not d.data.woven:
			replies=["「大人，又要落雨了。」","「昨日剩的红线，正好够再织一朵。」"]
		elif near_loom and d.data.woven:
			replies=["「大人先走，我带上这块布就来。」","「你帮我织的那一截，我一直带着。」"]
		elif near_loom:
			replies=["「大人，搭把手。帮我把这道红线织完。」","「昨日剩的红线，正好够再织一朵。」"]
		elif d.data.woven:
			replies=["「你帮我织的那一截，我一直带着。」","「那么大的风，怎么不把西北窗关上？」"]
		else:
			replies=["「廊下有青色布幡。跟着我，去东织房吧。」","「昨日剩的红线，正好够再织一朵。」"]
		m.sound(&"silk",world.woman.global_position,.34)
	else:
		d.visit("man")
		replies=["「门闩松了。要是落下来，拿织针卡住就成。」","「风越来越大了。得收好北窗外的炭火。」"] if n<4 else ["「有你在，我放心。喝茶去吧。」","「这木头好，往后还能用上好多年。」"]
		if m.touring: replies=["「有你在，我放心。喝茶去吧。」","「这木头好，往后还能用上好多年。」"]
		if n==3 and not d.data.crossed: replies=["「我在这儿！门闩卡住了，得从外面抬！」","「门闩松了。要是落下来，拿织针卡住就成。」"]
		m.sound(&"knock",world.worker.global_position,.54)
	voice[place]=index+1
	m.say(replies[index%replies.size()],4.5)

func sit() -> void:
	weft_line=""
	world.shop.loom.cancel()
	if not world.company.tending:
		m.say("她说过，红线到这儿，就得折回来。" if d.data.woven else "红线还差一梭。我替她接上吧。",3.33)
	elif d.data.woven:
		m.say("「你接的这一梭，我给你留着呢。」",3.6)
	else:
		m.say("「我给你绷着经线。你来送梭。」",2.8)

func visit(k:String) -> void:
	if k=="tree":
		m.grove.toggle()
		return
	if k in ["wind","window","brazier","tea","block","south","gate"] and m.state=="day":
		m.day.reach_point=m.to_global(spots[k])
		m.day.reach_time=.0
	match k:
		"south": world.court.open()
		"lamp": m.enter("lifting")
		"brazier":
			if d.data.brazier and m.day.missed():
				m.day.repeat_gust()
				return
			m.day.outside_draught()
			d.remember("brazier","炭笼摆在西北角。风把红穗吹向了窗格。")
			m.sound(&"latch",m.to_global(spots.brazier),.47)
			m.day.listen()
			d.data.brazier=not d.data.brazier
			if d.data.brazier:
				if m.day.time>=120. and not m.day.hooded:
					m.day.late()
				else: m.say("罩严些，风就吹不走炭火了。",3.92)
			else: m.say("炭还没熄。风把灰都卷到窗子那边了。",3.92)
			m.checkpoint()
		"wind","window":
			if k=="wind":
				if m.day.time>122.06: m.day.hear_wind()
				else: m.day.outside_draught()
			if d.data.shutter and m.day.missed():
				m.day.repeat_gust()
				return
			m.day.shutter(not d.data.shutter)
		"book":
			d.data.book=true
			d.remember("watched","名册只记着一个当值的人。书脊上，三针白线。")
			m.enter("book")
			m.cue(&"paper",.43)
			m.say("祾恩殿，当值壹人。",3.5)
			m.checkpoint()
		"steps": footprints(true)
		"tea":
			m.sound(&"tea",world.tea.global_position,.53)
			if (d.data.n==5 or m.touring) and not world.cup.tasted:
				m.enter("sip")
				m.say("忙了半晌，茶还温着。" if m.touring else "这回，喝完再走。",3.38)
			else:
				m.say("她每天留的那碗茶。还有一点温。",3.64)
			d.remember("tea","每天早上，她都在柱旁给我留一碗茶。")
		"woman","man": converse(k)
		"loom":
			if not m.touring and d.data.n==1 and not d.data.woven:
				m.day.reach_point=m.to_global(spots.loom)
				m.day.reach_time=.0
				m.cue(&"weft",.41)
				d.remember("skein","东织房。织机右边的梭子上，绕了一缕红线。")
				m.tell("红纬留在梭上。先回殿，照看供灯。" if not d.data.moved else "风起了。先回殿看西帷。",4.)
				m.hud.field.chosen=""
				m.hud.field.followed=14.
				return
			m.enter("thread")
			hot=false
			loom_back=0.
		"robe","robe_red","robe_jade","robe_bunny":
			world.silk.focus(k)
			m.enter("brocade")
		"gate":
			if d.data.n==3:
				m.enter("beam")
			else:
				m.say("门槽磨得厉害，得跟工匠说一声。",3.16)
				d.visit("latch")
				m.sound(&"knock",m.to_global(spots.gate),.47)
		"drape":
			m.day.hold_edge()
			m.say("「压低一点！别让火攀上梁！」",2.71)
		"block":
			m.cue(&"knock",.31)
			m.say("「木榫挪半寸，这根梁就坐稳了。」",3.96)
			d.visit("block")
		"farewell": m.enter("restore")
		_:
			if k in world.echoes.loci: world.echoes.recall(k)

func start_grip(id:String) -> void:
	var taking_seat:=false
	if m.touring and m.state=="day" and (m.player.swimming or m.player.swing>=.0 or not m.player.is_on_floor() and not m.grove.active): return
	if m.grip!="" or m.modal!="": return
	if m.state=="bearing":
		world.carrying.request()
		return
	if m.state=="day" and m.day.key!="": m.day.interrupt()
	if m.state=="history":
		m.enter("opening")
		return
	if m.state=="opening":
		m.cue(&"knock",.29)
		m.tell("火太大了。得把人带出去！",1.8)
		return
	if m.state in ["print","book","sip"]:
		m.return_walk()
		return
	if m.state=="thread" and d.data.woven:
		if loom_back<=0.: m.return_walk()
		return
	if m.exploring():
		var target:=best()
		if target=="":
			m.hud.field.help()
			return
		if target==m.hud.field.chosen or target not in ["south","tea","woman","man","block","tree"]:
			m.hud.field.chosen=""
			m.hud.field.followed=0.
		m.hud.field.idle=0.
		m.tip=""
		m.line=""
		visit(target)
		taking_seat=m.state=="thread" and not d.data.woven
		if not taking_seat and m.state not in ["beam","restore"]: return
	if m.state not in ["thread","beam","restore","rewind"]: return
	m.grip=id
	if m.state=="restore": m.part.catch_again()
	m.held=0.
	m.tip=""
	m.touched=false
	hot=false
	if m.state=="thread":
		world.shop.loom.cancel()
		if not taking_seat: m.line=""
	if m.state=="beam" and not d.data.pinned:
		d.data.pinned=true
		m.sound(&"silk",m.to_global(spots.gate),.47)
		m.checkpoint()
	else: m.cue(&"string",.35)

func release(id:String) -> void:
	if m.grip!=id: return
	var t:float=m.held
	m.grip=""
	m.held=0.
	match m.state:
		"rewind":
			if m.rebuild<1.: m.tell("按住右键或 Q，从这里继续倒回清晨。",2.9)
		"thread":
			if d.data.woven: return
			if not hot:
				if m.age<.29: return
				m.tell("红纬还没碰到金线。再送远一点。",3.55)
				m.sound(&"knock",world.shop.loom.shuttle.global_position,.39)
				world.shop.loom.recoil(m.clock)
				return
			world.shop.loom.fold(m.clock)
			d.data.woven=true
			d.remember("weave","经线通到底。红纬到了色界，我回梭织完了这朵火。")
			m.cue(&"shuttle",.83)
			m.game.resolved.emit(&"shuttle",true)
			weft_line="「经线通到底，红纬在色界就得折回来。」" if world.company.tending else "她说过，红线到这儿，就得折回来。"
			loom_back=3.86
			m.day.after_loom()
		"beam":
			if not d.data.crossed:
				m.tell("织针已经别稳。按住 E 抬梁。",4.)
		"restore": m.part.release()

func work(dt:float) -> void:
	var t:float=m.held
	match m.state:
		"thread":
			if loom_back>0.:
				if weft_line!="" and m.cast.rest<=.32:
					m.say(weft_line,4.18)
					weft_line=""
				loom_back-=dt
				if loom_back<=0.: m.return_walk()
				return
			if m.grip=="" or d.data.woven: return
			var loom:Node3D=world.shop.loom
			var prev:float=loom.x
			loom.moving=true
			world.shop.set_shuttle(lerpf(1.,.6,smoothstep(.095,1.64,t)))
			if loom.fits() and not hot:
				m.sound(&"shuttle",loom.shuttle.global_position,.67)
			elif floori(prev*15.)!=floori(loom.x*15.) and prev<1.:
				m.sound(&"weft",loom.shuttle.global_position,.48)
			hot=loom.fits()
		"beam":
			var raising:bool=m.grip!="" and t>.224 and world.west.pin_time>=.998
			var before:float=m.lift
			m.lift=move_toward(m.lift,1. if raising else 0.,dt*(.821 if raising else .714))
			if before<.36 and m.lift>=.36: m.sound(&"beam",world.west.beam.global_position,.78)
			if m.lift>=1.:
				m.day.rescue()
				m.enter("day")

func tick() -> void:
	if not m.exploring() or m.state=="opening":
		m.focus=""
		return
	spots.woman=world.woman.position+Vector3.UP*1.29
	spots.man=world.worker.position+Vector3.UP*1.32
	spots.lamp=m.to_local(world.offering.lamp.global_position)+Vector3.UP*.18
	m.focus=best()
	if m.focus!="" and m.focus!=m.last_way:
		m.last_way=m.focus
		m.hud.field.idle=.0
