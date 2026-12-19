extends "res://integration/embers/ui/view.gd"
## One knot position = one ledger tick. Curvature affects only the drawn
## strand, never the horizontal hit mapping. No inferred answer windows.
const MAIN := Rect2(423.,891.,1074.,64.)
const CUFF := Rect2(106.,980.,596.,65.)
const ENDS := {"oil":["失火前","灯碎后"],"gesture":["靠近前","落下后"],"cloth":["完好","烧损"],"cuff":["入殿","坍塌"]}
const SUBJECT := {"oil":"灯碎和起火，哪个在先？","gesture":"她拿着什么，做了什么？","cloth":"织架上的残样","paper":"窗纸上的焦痕","track":"窗外的火星","cuff":"那人的袖口"}
var tension := 0.
var speed := 0.
var before := 1000
var motion := 0.
var paused_at := 0.
var reading := ""
var fine := 0.
var receipt := "已留影"

func tick(dt: float) -> void:
	fine=maxf(.0,fine-dt)
	if reading!=m.state:
		reading=m.state
		fine=0.
		paused_at=0.
		before=m.frame_at
		tension=0.
	var rolling: bool = m.dragging or m.frame_at!=before
	if rolling and m.frame_at!=before:
		speed=signf(m.frame_at-before)
		motion+=float(m.frame_at-before)*.019
		paused_at=0.
	else:
		paused_at+=dt
	tension=move_toward(tension,1. if rolling else 0.,dt*6.4)
	before=m.frame_at

func rewind() -> void:
	var u: float = m.rebuild
	var back: bool = m.grip!="" or m.controls.has(KEY_LEFT)
	var forward: bool = m.controls.has(KEY_RIGHT) or m.controls.has(KEY_Q)
	b.foot(790.,.89)
	if u>=1.:
		if back:
			b.speak("松手，回到失火前的清晨","左键" if m.grip=="mouse" else "E",1.,973.,true)
			return
		b.subtitle("金线的另一头，是失火前的清晨。",887,.96,32)
		b.prompt("awaken","Enter","回到清晨",960,979,34,true)
		b.prompt("forward","右键","按住正放",1657,982,24)
	elif back or forward:
		b.speak("正放中，松开停住" if forward else "正在倒拨，松手就能停住","右键" if forward else ("左键" if m.grip=="mouse" else "E"),u,973.,true)
	elif m.spun:
		var focus_moment := "碎片停在了半空。" if u>.29 and u<.46 else "时间停住了。"
		b.subtitle(focus_moment,897,.95,34)
		b.prompt("hold","E","按住继续倒拨",775,984,30,true)
		b.prompt("forward","右键","按住正放",1175,984,27)
	else:
		b.speak("按住，牵动指间的金线","E",0.,965,true)
		b.hit("hold",Rect2(640,908,640,115))
		if m.age>5.:
			b.mid("也可按住鼠标左键",960,1043,24,MUTE,HEI)

func _height(u: float,knot: float,small: bool) -> float:
	var curve := (1.-tension)*sin(PI*u)*minf(1.,absf(u-knot)*4.6)
	return curve*(12. if small else 32.)

func filament(rail: Rect2) -> void:
	var u: float = m.frame_at*.001
	var y := rail.get_center().y-5.
	var small: bool = m.state=="cuff"
	var from := Vector2(rail.position.x,y)
	var to := Vector2(rail.end.x,y)
	var p := from.lerp(to,u)
	var bright := maxf(tension,.64 if rail.grow(12.).has_point(b.cursor) else .0)
	var tint := GOLD.lerp(PEARL,bright)
	var end: Array = ENDS.get(m.state,["事发前","事发后"])
	if small:
		b.write(end[0],from.x,y-25,24,MUTE,HEI)
		b.right(end[1],to.x,y-25,24,MUTE,HEI)
	else:
		b.right(end[0],from.x-55,y+10,25,MUTE)
		b.write(end[1],to.x+55,y+10,25,MUTE)
	for j in 3:
		var strand := PackedVector2Array()
		for i in 98:
			var x := i/97.
			var pos := from.lerp(to,x)
			var bow := _height(x,u,small)
			var ripple := sin(x*18.+j*2.67-motion)*sin(PI*x)*sin((x-u)*4.)
			pos.y+=bow+(ripple*(1.-tension*.69)*j*6. if not b.reduce else 0.)
			strand.append(pos)
		b.draw_polyline(strand,Color(tint,[.94,.49,.29][j]),2. if j==0 else 1.15,true)
	for endpt in [from,to]:
		b.gem(endpt,6.,GOLD,1.46)
		b.gem(endpt,3.4,NIGHT,1.5)
	for photo in d.data.photos:
		if photo.k!=m.state and photo.k!=m.PAIR.get(m.state,""):
			continue
		var t: float = photo.at*.001
		var mark := from.lerp(to,t)+Vector2.DOWN*_height(t,u,small)
		b.line(mark,mark+Vector2.UP*24.,GOLD)
		b.gem(mark+Vector2.UP*28,8.,PEARL)
		b.gem(mark+Vector2.UP*28,5.,Brush.VERMILION)
		b.hit("time:"+str(photo.at),Rect2(mark.x-14,mark.y-45.,28,33))
	if tension>.001 and not b.reduce:
		for i in 9:
			var v := fposmod(i*.113+motion*.054,1.)
			var q := from.lerp(to,v)+Vector2(0,_height(v,u,small))
			b.fog(q,Vector2(28,9),.46*tension,GOLD)
			b.gem(q,2.2,Color(PEARL,tension),2.8)
	b.fog(p,Vector2(142,48),.44+.26*bright,GOLD)
	b.fog(p,Vector2(66,23),.47,GLOW)
	for side in [-1.,1.]:
		var s: float = side
		b.stroke([p+Vector2(s*51.,0),p+Vector2(s*19.,-4.),p+Vector2(0,-17.),p+Vector2(s*11.,0),p+Vector2(0,17.),p+Vector2(s*19.,4.),p+Vector2(s*51.,0)],tint,1.8)
	b.gem(p,19.,GLOW,.69)
	b.gem(p,12.,Brush.RED,.56)
	b.gem(p,6.,PEARL,.45)

func _caption(s: String) -> String:
	if m.tip!="" and not (m.negative>0 and m.tip.ends_with("留影已存")):
		return m.tip
	if m.sealing:
		return "按 E 倒拨，再按回车，试着截住它。"
	if s in ["gesture","cloth"] and d.data.verified[1]:
		return "这段记忆已经核实。按 Esc 离开，去西间查看。"
	match s:
		"oil":
			if m.frame_at==1000 and not b.seen_reel:
				return "供灯碎了。往回拨，看看远处的帷幕。"
			if d.slot("oil",m.frame_at)!="" and tension<.4:
				return "供灯还亮着。把它和远处的火一起留下。"
			if tension>.5:
				return "松手停住，比较供灯和远处的帷幕。"
			return "找出火光和瓷响之间的那一刻，按回车留影。"
		"gesture":
			if d.has("raised") and d.has("pressed"):
				if not d.has("woven"): return "两刻已记。去东织房，比一比她手里的花纹。"
				if "gold" not in d.data.views: return "按 Esc，回东织房，让光掠过衣样两肩。"
				return "两刻和织样都有了。按 Tab 翻开案卷。"
			if d.has("pressed"):
				return "她还没放下布。留住这一刻。" if d.slot(s,m.frame_at)=="raised" else "按 E 倒拨，找她还举着布的一刻。"
			if d.has("raised"):
				return "看看火势。留住这一刻。" if d.slot(s,m.frame_at)=="pressed" else "按 Q 正放，看看布落下以后。"
			return "先留一刻，再倒拨，对比布落下前后的火势。"
		"cloth":
			if d.data.woven and d.has("woven"):
				if "gold" not in d.data.views: return "织样已入卷。按 Esc，到旁边的衣样前移光。"
				if d.complete(1): return "最后一梭已补齐。按 Tab 核对两刻和织样。"
				return "复原样已入卷。回殿内的西帷，看看她举布和落布的动作。"
			return "倒拨到烧损前，辨认断纬旁的纹样。"
		"paper","track":
			if d.complete(2):
				if d.chapter()<2: return "两刻已存。回到红衣一问时，留影会留在卷中。"
				if not m.bridged: return "窗里窗外对上了。回到殿内西门复验。"
				return "两处都有留影。按 Tab 对照先后。" if m.inquiry.at_window() else "两处都有留影。回殿内西间，再按 Tab 复验。"
			if s=="track":
				if d.has("incoming"):
					return "来路已记入第三问。按 Tab 查看，或按 Esc 继续查红衣女子。" if d.chapter()<2 else "来路已记。进殿，从西间里看窗纸。"
				return "光点还在窗外。留住这一刻。" if d.slot(s,m.frame_at)!="" else "按 E 倒拨，追到火星穿窗以前。"
			if d.has("scorch"): return "从殿外的西北角，再看看同一扇窗。"
			return "窗纸刚破，帷幕还完好。按回车留影。" if d.slot(s,m.frame_at)!="" else "纸和帷，哪一处先烧着？"
	return ""

func _proof() -> void:
	if m.state=="oil" or m.negative<=0 or b.incident>4.45 or m.sealing:
		return
	var photo: Dictionary = d.find_pic(m.negative)
	if photo.is_empty() or photo.k!=m.state and m.state!="still":
		return
	var alpha := 1.-smoothstep(3.95,4.45,b.incident)
	b.fog(Vector2(1664,158),Vector2(450,312),alpha*.89)
	var text: String = receipt+"　"+d.stamp(photo)
	b.right(text,1824,103,27,Color(GOLD,alpha),HEI)
	var group := 1 if photo.k in d.TYPES[1] else 2
	b.right(d.progress(group),1824,150,24,Color(PEARL,alpha),HEI)
	var down := 0. if b.reduce else (1.-smoothstep(.0,.23,b.incident))*13.
	b.picture(m.negative,Rect2(1581,182-down,238,135),true,alpha)
	var press := 1. if b.reduce else smoothstep(.17,.31,b.incident)
	b.signet(Vector2(1812,299),54.+12.*(1.-press),Color("c44023",alpha*press))

func lens() -> void:
	var s: String = m.state
	if s=="still":
		var flag:="停驻" if tension<.17 else ("正放" if speed>0. else "倒拨")
		b.heading("昨日　·　%s"%flag,"%.2f 秒　%s"%[m.frame_at*.016,"灯已移走" if m.alternate_lamp else "原来的火场"])
		b.foot()
		_proof()
		if m.tip!="" and not m.tip.ends_with("留影已存"):
			b.subtitle(m.tip,884,1.,29)
		b.prompt("","WASD","走动",270,979,26)
		b.prompt("","E / Q","倒拨与正放",604,979,26)
		b.prompt("","左键","留影",956,979,26,true)
		if m.studio.carrying.anchor.is_finite():
			b.prompt("","空格","还原供灯" if m.alternate_lamp else "移走供灯",1297,979,26)
		b.prompt("","V","回清晨",1653,979,26)
		return
	b.heading("何时封窗？" if m.sealing else SUBJECT[s])
	if m.immersed:
		b.foot()
		_proof()
		if m.tip!="" and not m.tip.ends_with("留影已存"):
			b.subtitle(m.tip,897,1.,30)
		b.prompt("","WASD","走动",398,970)
		b.prompt("","E / Q","倒拨与正放",760,970)
		b.prompt("","左键","留影",1178,970,29,true)
		b.prompt("","V","回取景处",1544,970)
		return
	if s=="cuff":
		b.fog(Vector2(265,176),Vector2(688,269),.76)
		b.fog(Vector2(304,1043),Vector2(800,255),.9)
		b.fog(Vector2(1699,1037),Vector2(585,218),.86)
		var clear_now: bool = m.frame_at<350
		var msg := "三针白线……和夹页上的一样。" if clear_now else "倒拨，看清他手腕上的针脚。"
		b.block(m.tip if m.tip!="" else msg,158,168,480,28,GOLD,43.,HEI)
		filament(CUFF)
		b.prompt("exit","Esc","离开",1453,1006,26)
		b.prompt("snap","Enter","对照",1716,1006,30,clear_now)
		return
	b.foot(691.,.95)
	_proof()
	var flag := "倒拨" if speed<0. else "正放"
	if tension<.23:
		flag="停驻"
	var t: float = m.frame_at*(.005 if s in m.PAIR else .016)
	var stamp := flag+"　%.2f 秒"%t if s!="cloth" else flag+"　倒拨 %d%%"%roundi(100.-m.frame_at*.1)
	if fine>0.:
		stamp="逐刻　%04d / 1000"%m.frame_at+("　%.3f 秒"%t if s!="cloth" else "")
	b.fog(Vector2(226,158),Vector2(444,163),.58)
	b.write(stamp,160,160,26,GOLD,HEI)
	var caption := _caption(s)
	var worn: bool = s=="cloth" and d.data.woven and d.propose(1).any(func(id): return d.find_pic(id).k=="cloth")
	var text: String = "辨认纹样" if s=="cloth" and not d.data.woven else "留影"
	if m.sealing:
		text="合上铜片"
	b.subtitle(caption,846,1.,32)
	filament(MAIN)
	if s=="oil" and not b.seen_reel:
		b.prompt("hold_time","E","按住倒拨",960,1008,31,true)
		if paused_at>3.:
			b.mid("也可用鼠标拖动金线",960,891,24,GOLD,HEI)
		if paused_at>10.:
			b.fog(Vector2(1730,87),Vector2(308,127),.79)
			b.prompt("help","H","求助",1725,89,25)
		return
	if not worn:
		b.prompt("snap","Enter",text,960,1008,31,true)
	if s=="oil":
		b.prompt("hold_time","E","按住倒拨",470,1008,26)
		b.prompt("forward","右键","按住正放",1429,1008,26)

	else:
		b.prompt("exit","Esc","返回案卷" if m.sealing else "离开",215,1008,26)
		if s in ["gesture","cloth"] and "gesture" in d.data.views and "cloth" in d.data.views:
			b.prompt("cloth" if s=="gesture" else "gesture","T",("看织样" if s=="gesture" else "回看西帷"),555,1008,26,worn and not d.complete(1))
		if s in m.PAIR and not m.sealing and m.PAIR[s] in d.data.views:
			b.prompt("switch","R","同刻换位",554,1008,26)
		if not m.sealing:
			b.prompt("book","Tab","案卷",1346,1008,27,d.complete(d.chapter()))
	if m.can_roam():
		b.prompt("inside","V","走入现场",1712,1008,25)
	if s!="oil" and not worn and paused_at>1.7:
		b.mid("按住 E 倒拨，Q 正放，松手停住",960,890,23,GOLD,HEI)
	if paused_at>10. and not m.sealing and (m.negative<=0 or b.incident>4.45):
		b.fog(Vector2(1730,87),Vector2(308,127),.79)
		b.prompt("help","H","求助",1725,89,25)

func lamp() -> void:
	b.foot(738.,.91)
	if m.lamp_lift>0. or m.lamp_hold!="":
		var taking: bool = m.lamp_hold!=""
		var t := "端稳了，松手就能走动" if m.lamp_lift>=1. else ("继续提起供灯" if taking else "松早了，供灯正在归位")
		if taking:
			b.speak(t,"左键" if m.lamp_hold=="mouse" else "E",m.lamp_lift,959.,true)
		else:
			b.subtitle(t,967.,1.,32)
		return
	b.choices.append_array(["oil_wrong","remove","back"])
	var camera: Camera3D = m.eye
	var point: Vector3 = m.studio.offering.lamp.to_global(Vector3.UP*.216)
	var center := b.project(point)
	var half := clampf(.225*540./(maxf(.1,-camera.to_local(point).z)*tan(deg_to_rad(camera.fov*.5))),44.,351.)
	var radius := Vector2(half,half*1.16)
	b.hit("remove",Rect2(center-radius,radius*2.))
	b.hit("remove",Rect2(665,934,590,101))
	b.heading("这一刻已入卷" if receipt=="已留影" else receipt,"大殿　%.2f 秒"% (m.frame_at*.016))
	if b.seen_pause:
		b.subtitle("没端稳。握住灯足，等它离开供桌再松手。",884,1.,33)
	else:
		b.subtitle("若我先把灯端走呢？",884,1.,39)
	b.speak("按住移灯，或按住灯盏","E",-1.,985.,true)
	b.prompt("oil_wrong","1","我记得灯先碎了",308,986,26)
	b.prompt("back","Esc","再看一眼",1658,986,26)
	if b.selected("remove"):
		b.ticket(center.x,center.y,half*1.13,1.)
