extends "res://integration/embers/ui/binding.gd"

const COMPASS := ["北","西北","西","西南","南","东南","东","东北"]
# Both maps are surveyed in hall metres. -Z is north, +X east.
const YARD:=Rect2(-27.,-19.,54.,46.)
const PLINTH:=Rect2(-16.,-11.,32.,22.)
const HALL:=Rect2(-9.5,-4.5,19.,9.)
const WEAVING:=Rect2(17.66,6.38,7.62,9.72)
const RISERS:=[-8.33,0.,8.33]
const GATES:=[Vector2(0.,27.),Vector2(0.,-19.),Vector2(-27.,10.)]
static func north_arrow(yaw:float) -> Vector2:
	return Vector2.UP.rotated(-yaw)

const LAND = preload("res://world/terrain/land.gd")
const TEAL_INK := Color("3c6861")
const WASH := Color("d7bd88")
const MUTED_INK := Color("7b664a")
var modern:=false
var far:=false
var here:=Vector2.ZERO
var end:=Vector2.ZERO
var factor:=Vector2.ONE
var origin:=Vector2.ZERO
static func map_label(box: Rect2,point: Vector2,heading: Vector2) -> Rect2:
	var reserved := Rect2(point,heading).abs().grow(20.)
	for anchor in [Vector2(12,16),Vector2(188,16),Vector2(12,79),Vector2(188,79)]:
		var area := Rect2(box.position+anchor,Vector2(94.,43.))
		if not reserved.intersects(area):
			return area
	return Rect2(box.position+Vector2(18,16),Vector2(94.,43.))

func xy(x:float,z:float) -> Vector2:
	return origin+Vector2(x,z)*factor

func coord(p:Vector3) -> Vector2:
	return xy(p.x,p.z)

const COURT=preload("res://integration/embers/album/court.png")
const VALLEY=preload("res://integration/embers/album/valley.png")
const INNER_CENTRE=Vector2(.497,.431)
const OUTER_CENTRE=Vector2(.5,.301)
const INNER_SIZE=Vector2(66.,64.)
const OUTER_SIZE=Vector2(218.,224.)
var range_swap:=false
var forced:=false

func _label(x:float,z:float,t:String,sz:=24) -> void:
	var at:=xy(x,z)
	var w:=b.width(t,sz)+14.
	var box:=Rect2(at-Vector2(w*.5,sz*.76),Vector2(w,sz*1.52))
	for i in [0,1,-1,2,-2]:
		var off:=Vector2(0,i*(sz+7))
		var check:=Rect2(box.position+off,box.size).grow(15.)
		if not check.has_point(here) and not check.has_point(end):
			at+=off
			break
	b.fog(at,Vector2(w*1.5,sz*2.24),.9,Color("1c2522"))
	b.luminous(t,at+Vector2((14.-w)*.5,sz*.35),sz,Color("ffefd2"))

func _route() -> void:
	var list:PackedVector2Array=m.route.trail
	var carry:=0.
	if list.size()<2: return
	for i in range(1,list.size()):
		var a:=origin+list[i-1]*factor
		var c:=origin+list[i]*factor
		var delta:=a.distance_to(c)
		if delta<.1: continue
		b.line(a,c,Color("412016aa"),4.8)
		while carry<delta:
			b.draw_circle(a.lerp(c,carry/delta),3.1,Color("ffe89e"),true,-1.,true)
			carry+=12.
		carry-=delta

func _directions(target:String) -> void:
	var options:=[]
	if m.state in ["today","protect","after"]:
		if target!="": options.append([target,m.inquiry.NAMES.get(target,"记录台")])
		for k in m.studio.echoes.loci:
			if k!=target: options.append([k,m.inquiry.NAMES[k]])
	else:
		options=[["lamp","祾恩殿 · 供灯"],["loom","东织房 · 织机"],["wind","西北廊 · 窗外"],["robe","东织房 · 衣样"],["steps","正阶下 · 足迹"]]
		if m.touring:
			options[2]=["woman","织女"]
			options[4]=["man","工匠"]
		if d.data.n==1 and d.data.moved or d.data.n==2 and d.data.woven:
			options[0]=["drape","祾恩殿 · 西帷"]
		if d.data.n==3:
			if not d.data.crossed: options[0]=["gate","西间 · 门闩"]
			elif not m.day.stairway: options[0]=["vista","南阶 · 远望"]
		if d.data.n==4:
			options[0]=["book","南门 · 值守簿"]
		if d.data.n==5:
			options[2]=["tea","祾恩殿 · 茶碗"]
			options[4]=["farewell","广场 · 回望"]
	options=options.filter(func(item): return m.inquiry.can_track(item[0]))
	for i in options.size():
		var key:String=options[i][0]
		var y:=603.+i*(49. if options.size()>4 else 57.)
		var id:="way:"+key
		b.choices.append(id)
		b.keycap(str(i+1),1287,y-9.,22,target==key,true)
		label_link(id,options[i][1],1478,y,27,key==target,276.)
	b.choices.append("back")
	b.prompt("back","Tab","收起",1331,894,26,true,true)
	b.prompt("book","R","记忆",1572,894,26,false,true)

func plan(target: String,direction_text: String) -> void:
	modern=m.state in ["today","protect","after"]
	var current:Vector3=m.to_local(m.player.global_position)
	var aim:Vector3=m.inquiry.spots.get(target,current)
	forced=not YARD.grow(1.54).has_point(Vector2(current.x,current.z)) or not YARD.grow(1.54).has_point(Vector2(aim.x,aim.z))
	far=forced or range_swap
	var bounds:=Rect2(256.,138.,724.,724.)
	var dim:=OUTER_SIZE if far else INNER_SIZE
	origin=bounds.position+bounds.size*(OUTER_CENTRE if far else INNER_CENTRE)
	factor=bounds.size/dim
	here=coord(current).clamp(bounds.position+Vector2.ONE*11.,bounds.end-Vector2.ONE*11.)
	end=coord(aim) if target!="" else Vector2(-1,-1)
	sheet(Rect2(159,77,1602,923))
	b.draw_texture_rect(VALLEY if far else COURT,bounds,false)
	b.tracked("定陵祾恩殿",1242,183,42,5.,INK)
	b.mid("今日遗址" if modern else ("天寿山 · 山水舆图" if far else "祾恩殿 · 院落图"),1441,233,26,FAINT)
	if target!="": _route()
	if far:
		_label(0.,-8.,"殿址" if modern else "祾恩殿")
		_label(56.,-6.,"山亭",22)
		_label(31.,61.,"东湖",22)
		_label(-18.,132.,"山泉",22)
		_label(-38.,44.,"西岭",22)
	else:
		_label(0.,-15.,"北门",21)
		_label(-23.65,10.,"西门",21)
		_label(0.,21.9,"殿前广场",23)
		_label(0.,-2.5,"祾恩殿遗址" if modern else "祾恩殿",26)
		if modern:
			_label(-5.,7.56,"记录台")
			_label(6.,8.42,"围绳")
		else:
			_label(-9.2,-8.13,"北廊" if d.data.n==5 or m.touring else "窗外",22)
			_label(0.,7.46,"南门",22)
			_label(-12.56,3.2,"西廊",22)
			_label(21.24,11.01,"东织房",23)
	if end.x>0.:
		b.draw_circle(end,15.,Color("453020"),true,-1.,true)
		b.gem(end,14.,Color("fff2b4"))
		b.gem(end,7.,RED)
	var heading:Vector2=(north_arrow(m.orbit.yaw)*factor).normalized()
	b.draw_circle(here,13.,SHEET,true,-1.,true)
	b.draw_circle(here,9.,RED,true,-1.,true)
	b.draw_colored_polygon(PackedVector2Array([here+heading*31.,here+heading*7.+heading.orthogonal()*6.,here+heading*7.-heading.orthogonal()*6.]),RED)
	b.draw_circle(here,3.,SHEET,true,-1.,true)
	var rose:=Vector2(1441,320)
	b.draw_arc(rose,47.,0.,TAU,64,FAINT,1.4,true)
	for i in 8:
		var axis:=Vector2.UP.rotated(-i*PI/4.)
		b.line(rose+axis*39.,rose+axis*51.,FAINT)
		if i%2==0:
			var v:=rose+axis*69.
			b.mid(COMPASS[i],v.x,v.y+8,23,INK)
	heading=Vector2.UP.rotated(-m.orbit.yaw)
	b.draw_colored_polygon(PackedVector2Array([rose+heading*42.,rose-heading*18.+heading.orthogonal()*9.,rose,rose-heading*18.-heading.orthogonal()*9.]),RED)
	b.mid("面朝"+COMPASS[wrapi(roundi(m.orbit.yaw*4./PI),0,8)],rose.x,444,31,RED)
	b.block(direction_text,rose.x,495,405.,26,INK,39.,SONG,true)
	_directions(target)
	b.write(m.album.tally(),256,906,26,RED)
	if not forced: b.prompt("zoom_plan","空格","院内" if far else "山野",766,896,25,true,true)
	else: b.mid("上北下南",766,906,24,FAINT)
	b.mid("场景示意　·　依创作布局绘制",600,950,20,FAINT)
	b.prompt("album","C","集章册",1031,896,26,true,true)


func journal() -> void:
	sheet(Rect2(159,96,1602,888))
	b.tracked("游览手记" if m.touring else "昨日手记",298,217,54,11.,INK)
	b.right("定陵 · 祾恩殿" if m.touring else ("第"+b.number(maxi(1,d.data.n))+"个清晨" if d.data.modern==0 else "今日遗址"),1592,215,29,RED)
	crease(281,259,1326)
	b.mid(d.tally(),1001.,208.,31,RED)
	for i in d.EMBLEMS.size():
		var name_:String=d.EMBLEMS[i]
		var mark:bool=d.recognized(name_)
		var cx:=339.+float(i)*111.
		b.mid(name_,cx,321.,31,RED if mark else Color("86775e"))
		if mark: b.gem(Vector2(cx,346.),5.6,RED)
	var base:=b.section*10
	if d.data.notes.is_empty():
		b.mid("我得守住这座殿。",910,533,43,INK)
	for j in 10:
		if j+base>=d.data.notes.size(): break
		var x:=304.+651.*floorf(j/5.)
		var y:=398.+(j%5)*91.
		b.gem(Vector2(x,y-9.),6.,RED)
		b.block(d.data.notes[j+base],x+29.,y,571.,26,INK,36.)
	var clue:="移光照遍红、黄衮服的正反两面。十二章可随缘收集。"
	if d.emblems().size()==12: clue="两肩日月，身披山川。十二章都认全了。"
	elif not d.recognized("火"): clue="在东织房织出火章，其余十一章可在黄或红衮服上移光辨认。"
	elif not d.recognized("星辰") or not d.recognized("山") or not d.recognized("华虫"):
		clue="在黄或红衮服前，点木牌翻面，移光看背上的星辰、山和华虫。"
	elif not d.recognized("月"): clue="还缺月章。面对衮服正面，把光移到画面左边的肩头，找一找玉兔。"
	elif not d.recognized("日"): clue="还缺日章。面对衮服正面，把光移到画面右边的肩头，找一找金乌。"
	else: clue="移光扫过衮服正面的团龙，再看龙纹左右的两列小章纹。"
	b.mid(clue,951.,855.,25,FAINT)
	if d.data.notes.size()>10: b.prompt("turn","A D","翻页",451,891,25,true,true)
	b.prompt("plan","R","方位图",1219,891,25,false,true)
	b.prompt("back","Tab","收起",1488,891,25,true,true)
