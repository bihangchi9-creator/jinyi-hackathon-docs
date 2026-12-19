extends "res://integration/embers/ui/binding.gd"
const QUESTIONS := [
	["瓷响与火光，哪件在先？","同一刻的西帷与供灯","移去供灯，西帷仍然起火。灯碎时，火早已烧了起来。"],
	["她在放火，还是救火？","比较两刻与织样，再让光照过衣样双肩。","红光来自布上的火章。她压下织物时，火势变小了。"],
	["第一颗火星从哪里来？","对照窗里、窗外，辨明光点的来路。","在火星到达前封住窗孔，帷幕没有起火。"]]
const CLAIMS := [[],[["她手里的红光","油灯","飞溅的火种","织物章纹"],["她俯身的动作","压住火苗","点燃帷幕","借光找路"]],[["最先受损的是","窗纸","内帷","东案"],["光点的去向","帷幕向外","由窗外入内","由供桌向西"]]]
var notes_page := 0
const LINES_PER_LEAF := 3
var partner := 0
var flipped := true

func album() -> Array:
	var list: Array = d.album(m.page_idx)
	list.reverse()
	return list

func marked() -> Array:
	if m.page_idx>d.chapter(): return []
	return d.data.proofs[m.page_idx] if d.data.verified[m.page_idx] else d.selected

func enough() -> bool:
	return d.missing(m.page_idx,marked()).is_empty()

func ready() -> bool:
	return m.page_idx==d.chapter() and m.page_idx in [1,2] and enough() and 0 not in d.parts and (m.page_idx!=2 or m.inquiry.at_window())

func _ids() -> Array:
	return album().map(func(p): return p.id)

func _current() -> int:
	var ids := _ids()
	if ids.is_empty():
		return 0
	if b.focus_pic not in ids:
		b.focus_pic=ids[0]
	return b.focus_pic

func _flip(right_leaf: bool) -> void:
	b.turn=.36
	flipped=right_leaf
	b.hover=""
	b.focused=""
	b.rustle(&"paper",-16.)
	b.queue_redraw()

func _diff() -> void:
	var picks := _ids()
	picks.erase(b.focus_pic)
	if picks.size()>0 and partner not in picks:
		partner=picks[0]
		for other in picks:
			if d.find_pic(other).k==d.find_pic(b.focus_pic).k:
				partner=other
				break

func step(dir: int) -> void:
	var ids := _ids()
	if ids.size()<=1:
		return
	_current()
	if b.spread:
		ids.erase(b.focus_pic)
		partner=ids[wrapi(ids.find(partner)+dir,0,ids.size())]
	else:
		b.focus_pic=ids[wrapi(ids.find(b.focus_pic)+dir,0,ids.size())]
	_flip(b.spread)

func change(id: String) -> bool:
	var n := int(id.get_slice(":",1)) if ":" in id else 0
	match id.get_slice(":",0):
		"case":
			if n!=m.page_idx and d.can_read(n):
				m.act(id)
				b.focus_pic=0
				b.spread=false
				b.section=0
				b.selected_part=-1
				_flip(true)
		"image":
			b.focus_pic=n
			_flip(false)
		"compare":
			b.spread=not b.spread
			if b.spread:
				_current()
				partner=0
				_diff()
			_flip(true)
		"previous","following": step(-1 if id=="previous" else 1)
		"notes_prev","notes_next":
			notes_page=wrapi(notes_page+(-1 if id=="notes_prev" else 1),0,_leaf_count())
			_flip(true)
		"notes":
			notes_page=0
			b.section=1-b.section
			_flip(true)
		"edit":
			b.selected_part=n
			_flip(true)
		"pick":
			m.act(id)
			b.pick_age=0.
			b.last_mark=n
			b.rustle(&"shuttle",-17.)
		"part":
			m.act(id)
			b.selected_part=-1
			b.pick_age=0.
			b.last_mark=0
			b.focused=""
			b.hover=""
			b.rustle(&"weft",-14.)
		"submit":
			m.act(id)
			b.last_mark=0
			b.pick_age=0.
			if m.error!="":
				b.rustle(&"knock",-13.)
			else:
				b.rustle(&"catch",-13.)
		_: return false
	return true

func key(k: int) -> bool:
	match k:
		KEY_ESCAPE:
			if b.spread:
				return change("compare")
			if b.section==1:
				return change("notes")
			if b.selected_part>=0:
				b.selected_part=-1
				return true
		KEY_F:
			if m.page_idx==2 and d.chapter()==2 and enough() and not m.inquiry.at_window():
				m.act("guide_window")
			return true
		KEY_X:
			if m.page_idx==d.chapter(): m.act("restore_picks")
			return true
		KEY_A,KEY_D:
			if b.section==1 and not b.spread and _leaf_count()>1:
				return change("notes_prev" if k==KEY_A else "notes_next")
			step(-1 if k==KEY_A else 1)
			return true
		KEY_LEFT,KEY_RIGHT:
			return change("case:"+str(clampi(m.page_idx+(-1 if k==KEY_LEFT else 1),0,2)))
		KEY_C:
			if _ids().size()>1:
				return change("compare")
		KEY_N: return change("notes")
		KEY_SPACE:
			if _current()>0 and m.page_idx==d.chapter():
				return change("pick:"+str(partner if b.spread else b.focus_pic))
		KEY_Z:
			if _current()>0:
				m.act("zoom:"+str(b.focus_pic))
			return true
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6:
			if not b.spread and m.page_idx==d.chapter() and b.section==0:
				return change("part:%d:%d"%[(k-KEY_1)/3,(k-KEY_1)%3+1])
			return true
		KEY_ENTER,KEY_KP_ENTER:
			if b.focused!="" and b.focused in b.nav:
				b.run(b.focused)
				return true
			if b.spread or b.section!=0:
				return change("compare" if b.spread else "notes")
			if m.page_idx!=d.chapter():
				m.act("book")
				return true
			if not enough():
				if d.complete(m.page_idx):
					m.act("restore_picks")
					return true
				return change("submit")
			if 0 in d.parts or b.selected_part>=0:
				for id in b.nav:
					if id.begins_with("part:"):
						b.focused=id
						break
				return true
			return change("submit")
		KEY_UP,KEY_DOWN:
			var targets:=b.nav.filter(func(id):return id.begins_with("part:") or id.begins_with("edit:") or id=="submit")
			if not targets.is_empty():
				var i := targets.find(b.focused)
				b.focused=targets[wrapi(i+1 if k==KEY_DOWN else maxi(0,i)-1,0,targets.size())]
				b.hover=""
			return true
	return false

func _tabs() -> void:
	for i in 3:
		var x := 1101.+i*212.
		var name: String = ORDINAL[i]+"　"+d.PHASE[i]
		if d.can_read(i):
			label_link("case:"+str(i),name,x,170,29,m.page_idx==i)
			if d.data.verified[i]:
				b.signet(Vector2(x+84,158),37.,RED)
		else:
			b.mid(ORDINAL[i]+"　未启",x,170,27,FAINT)
	crease(1031,209,653.)

func _plate(id: int,r: Rect2,small := false) -> void:
	var actual := b.picture(id,r,true)
	var link := "image:" if small else "zoom:"
	var hover := b.hit(link+str(id),r.grow(9.))
	if hover or (small and id==b.focus_pic):
		b.draw_rect(actual.grow(9.),RED,false,3.)
	if not small:
		for c in [actual.position,actual.end]:
			var s := 1. if c==actual.position else -1.
			b.draw_colored_polygon(PackedVector2Array([c+Vector2(-8,-8)*s,c+Vector2(36,-8)*s,c+Vector2(-8,36)*s]),Color("bfa984"))
			b.line(c+Vector2(31,-5)*s,c+Vector2(-5,31)*s,Color(FAINT,.6),1.25)
	if id in marked():
		var z := 39. if small else 73.
		if not b.reduce and id==b.last_mark:
			z*=1.+.29*(1.-smoothstep(0.,.14,b.pick_age))
		var stamp := actual.end-Vector2(.24,.26)*z
		b.signet(stamp,z,RED if small else Brush.VERMILION,-.135)
	if small and id==b.focus_pic:
		b.gem(Vector2(r.get_center().x,r.end.y+21),6.,RED,1.4)

func _empty() -> void:
	b.bell(Vector2(518,398),93.,Color(FAINT,.5))
	b.mid("此页尚无留影",518,521,39,INK)
	var place := "殿内看西帷，东织房看衣样。" if m.page_idx==1 else "去殿后西北角，或从西间看窗。"
	b.mid(place,518,615,29,FAINT)
	b.mid("拖动金线，停下后按回车留影。",518,672,29,FAINT)
	label_link("book","回到现场",518,834,32,true)

func _left() -> void:
	var ids := _ids()
	var id := _current()
	b.tracked("留影",193,176,44,9,INK)
	if id==0:
		_empty()
		return
	var photo: Dictionary=d.find_pic(id)
	var ix := ids.find(id)
	b.write("%02d  /  %02d"%[ix+1,ids.size()],343,174,25,FAINT,HEI)
	if ids.size()>1:
		label_link("previous","上一张",643,170,26)
		label_link("following","下一张",793,170,26)
	_plate(id,Rect2(193,235,644,358))
	b.write(d.stamp(photo),192,664,31,INK)
	var done: bool = d.data.verified[m.page_idx]
	if m.page_idx>d.chapter():
		b.right("已存入后卷",833,662,26,RED)
	elif not done and d.slot_of(photo)=="":
		b.right("旧影 · 需再查",833,662,26,RED)
	elif not done:
		label_link("pick:"+str(id),"已入选，取下" if id in d.selected else "选入本问",736,663,27,id in d.selected)
	else:
		b.right("已用此影核实" if id in marked() else "另存",833,662,26,RED)
	var first := clampi(ix-1,0,maxi(0,ids.size()-4))
	for i in mini(4,ids.size()):
		_plate(ids[first+i],Rect2(193+i*168,723,138,79),true)
	crease(189,849,650)
	b.prompt("zoom:"+str(id),"Z","放大查看",313,906,26,false,true)
	if ids.size()>1:
		b.prompt("compare","C","并排对照",703,906,26,false,true)

func _compare() -> void:
	_diff()
	for i in 2:
		var cx := 517.+i*879.
		var id := b.focus_pic if i==0 else partner
		var photo: Dictionary = d.find_pic(id)
		b.mid("留影对照" if i==0 else "同卷留影",cx,188,41,INK)
		_plate(id,Rect2(cx-351.,268.,702.,395.))
		b.mid(d.stamp(photo),cx,754,33,INK)
		if m.page_idx==d.chapter():
			label_link("pick:"+str(id),"已入选，取下" if id in d.selected else "选入本问",cx,834,29,id in d.selected)
	b.prompt("compare","C","返回推断",517,906,27,true,true)
	if _ids().size()>2:
		b.prompt("previous","A","上一张",1223,906,26,false,true)
		b.prompt("following","D","下一张",1562,906,26,false,true)

func _leaf_count() -> int:
	return maxi(1,ceili(float(d.data.notes.size())/LINES_PER_LEAF))

func _notes() -> void:
	b.tracked("查访手记",1038,297,42,6,INK)
	var y := 382.
	var pages := _leaf_count()
	b.right("%02d  /  %02d"%[notes_page+1,pages],1682,294,25,FAINT,HEI)
	for i in LINES_PER_LEAF:
		var idx:int=d.data.notes.size()-1-(notes_page*LINES_PER_LEAF+i)
		if idx<0: break
		b.gem(Vector2(1049,y-10),7.,RED)
		y=b.block(d.data.notes[idx],1081,y,620.,27,INK,43.)+24.
	crease(1036,848,659.)
	b.prompt("notes","N","回到推断",1141,906,26,true,true)
	if pages>1:
		b.prompt("notes_prev","A","上页",1422,906,25,false,true)
		b.prompt("notes_next","D","下页",1612,906,25,false,true)

func _evidence() -> String:
	var need: Array = d.missing(m.page_idx,marked())
	var summary := PackedStringArray()
	for k in d.SLOTS[m.page_idx]:
		summary.append(d.PHASE_NAME[k]+(" · 缺" if k in need else " · 有"))
	if m.page_idx==1: summary.append("移光 · "+("待查" if "gold" in need else "已查"))
	return "　".join(summary)

func _writing(area: int,parts: Array) -> void:
	var rows: Array=CLAIMS[area]
	var active := b.selected_part if b.selected_part>=0 else parts.find(0)
	if active>=0:
		b.write("第"+b.number(active+1)+"笔",1036,483,26,RED,HEI)
		b.write(rows[active][0],1170,486,35,INK)
		for i in 3:
			var y := 558.+i*67
			var id := "part:%d:%d"%[active,i+1]
			var chosen: bool = i+1==parts[active]
			var hot := b.hit(id,Rect2(1070,y-40.,546,62),true)
			var pen := RED if hot or chosen else INK
			if hot or chosen:
				b.needle(Vector2(1113,y-11),RED,.96)
			else:
				b.gem(Vector2(1113,y-11),6.,FAINT,1.1)
			b.write(rows[active][i+1],1169,y,32,pen)
			b.rule(1169,y+17,470.,Color(pen,.56 if hot else .23))
		var other := 1-active
		if parts[other]>0:
			label_link("edit:"+str(other),"改写第"+b.number(other+1)+"笔",1604,674,25)
	else:
		for j in 2:
			var y := 508.+j*100.
			var id := "edit:"+str(j)
			b.write(rows[j][0],1036,y,28,FAINT)
			b.write(rows[j][parts[j]],1292,y,35,INK)
			label_link(id,"改写",1652,y,25)
			var wet := 1. if b.reduce else smoothstep(.0,.26,b.pick_age)
			b.rule(1291,y+19,120.+226.*wet,Color(INK,.63))
		b.write("两笔已记。回现场复验，才算核实。",1039,699,26,FAINT)
	if not enough() and d.complete(area):
		b.write("有关键留影未选。",1037,778,28,RED)
		b.prompt("restore_picks","X","重新选齐",1534,768,27,true,true)
	elif m.error!="" or not enough():
		b.block(m.error if m.error!="" else d.advice(area,marked()),1037,768,673,27,RED,42.,HEI)
	elif area==2 and not m.inquiry.at_window():
		b.block("留影已经齐全。要合上铜片，得先回到西间里。",1037,778,674,26,RED,40.,HEI)
	elif active>=0:
		b.block("新留影自动入选。点选一行，或用上下键和回车落笔。",1037,778,674,25,FAINT,40.,HEI)
	crease(1036,848,659)
	b.prompt("notes","N","查访手记",1157,906,25,false,true)
	if area==2 and enough() and not m.inquiry.at_window():
		b.prompt("guide_window","F","带我回西间",1543,906,27,true,true)
	elif active<0 and enough():
		b.prompt("submit","Enter","落印复验",1543,906,28,ready(),true)
	else:
		label_link("book","回现场",1584,918,27)

func _right() -> void:
	_tabs()
	if b.section==1:
		_notes()
		return
	var i: int=m.page_idx
	var question: Array=QUESTIONS[i]
	b.write(question[0],1037,300,41,INK)
	if i>d.chapter():
		b.block("窗外这一刻，已经记下。",1038,419,663.,34,INK,59.)
		b.block("那人手里的一团红光，还说不清。先查完红衣一问，等西间的门能打开，再拿这张影像和窗内对照。",1038,527,640.,30,FAINT,52.)
		crease(1036,848,659.)
		b.prompt("notes","N","查访手记",1157,906,25,false,true)
		b.prompt("case:1","←","回到红衣",1536,906,27,true,true)
		return
	if d.data.verified[i]:
		b.block(question[2],1038,418,663.,34,INK,59.)
		b.signet(Vector2(1561,636),117.,RED,-.139)
		b.write("已核实",1336,654,41,RED)
		crease(1036,848,659.)
		b.prompt("notes","N","查访手记",1157,906,25,false,true)
		return
	b.write(question[1],1038,354,28,FAINT)
	b.write(_evidence(),1039,407,26,RED if not enough() else FAINT,HEI)
	_writing(i,d.parts)

func draw() -> void:
	open()
	if b.spread and album().size()>=2:
		_compare()
	else:
		_left()
		_right()
	fold(flipped)
	b.prompt("book","Tab","合卷",208,1039,24)
	var selected: int=d.selected.size() if d.chapter()<3 else 0
	for i in d.chapter():
		selected+=d.data.proofs[i].size()
	b.mid("失火案　　已核实 %d 问　　入选留影 %d / 6"%[d.chapter(),selected],960,1048,24,MUTE,HEI)
	b.prompt("help","H","求助",1712,1039,24)

func enlargement() -> void:
	var p: Dictionary=m.inquiry.sheet
	b.draw_rect(b.full,Color(NIGHT,.94))
	var picture := b.picture(p.photo,Rect2(222,134,1476,746),true)
	b.mid(p.title,960,85,36,GOLD)
	b.signet(picture.end-Vector2(25,20),76.,Color("be3822"))
	if p.options.size()==1:
		b.choices.append(p.options[0][0])
		b.prompt(p.options[0][0],"Esc","返回",960,987,28)
	else:
		b.options(p.options,983.,465.)
