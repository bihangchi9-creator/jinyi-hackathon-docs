extends "res://code/state.gd"

func knock()->void:
	var now:float=clock if OS.has_feature("movie") else Time.get_ticks_usec()/1000000.
	if knocks.size()==3: return
	if knocks.is_empty():hit_at=now
	knocks.append(now-hit_at)
	ice=clock
	sound.cue("knock")
	if knocks.size()==3:after(REVEAL,.63)

func brush(force:float)->void:
	if phase!=CLEAN or dust<=0.:return
	dust=maxf(dust-force,0.)
	sound.cue("brush")
	silt.set_shader_parameter("exposed",1.05-dust)
	if dust<=.01:
		grit.visible=false
		item.brush.position=ORIGIN.brush
		tell("细凿纹下，露出一弯月牙。",1.55,"good")
		after(SEAT,1.38)

func flip()->void:
	if phase==SEAT:
		turned=not turned
		sound.cue("stone")
		if seated!="" and hold!="stone": settle(seated)
	elif phase==NEWSTONE:
		inspected=true
		inspector=0.
		tell("侧款「新制」。勘察记录里，没有这块原件。",4.,"wood")

func settle(id:String)->void:
	seated=id
	leak.visible=id!="" and (id=="left" or not turned)
	if id=="":
		item.stone.position=HOME
		sound.cue("wood")
		return
	var p:Vector3=L if id=="left" else R
	item.stone.position=p+Vector3.UP*.043
	leak.position=p+Vector3(0,-.056,.225)
	if id=="left":
		tell("石底漏光，凿纹也对不上。再看看存照。",3.,"bad")
	elif not turned:
		tell("凿痕反了。拖住石边转向，或按空格。",4.,"bad")
	else:
		tell("听，另一头也有人在用力。",1.5,"good")
		after(JOIN,.93)

func unseat()->void:
	enter(SEAT)
	seated=""
	item.stone.position=HOME
	item.rule.position=R+Vector3(0,-.067,.31)
	pulled=0.

func draw_rule(v:float)->void:
	pulled=clampf(v,0.,1.)
	item.stone.position=R+Vector3.UP*(.046*(1.-pulled))
	item.rule.position=R+Vector3(0,-.067,.31+.52*pulled)
	if pulled>=.94:
		pulled=1.
		seated="right"
		item.stone.position=R
		tell("归安。原件落回了它的位置。",2.6,"stone")
		after(TILES,2.42)

func tile_action(id:String,target:String)->void:
	var n:StaticBody3D=item[id]
	n.position=ORIGIN[id]
	if target=="keep": target="tile_a"
	elif target=="check":target="tile_b"
	if target=="glass":target=selected
	if id=="glass":
		selected=""
		glass_trace.visible=false
		clay.visible=false
		if target in ["tile_a","tile_b","tile_c"]:
			selected=target
			n.position=item[target].position+Vector3.UP*.16
			glass_trace.visible=true
			clay.visible=target=="tile_b"
			if target=="tile_a":
				diagnosed|=1
				tell("甲　釉层有失，胎体完整。",4.3,"good")
			elif target=="tile_b":
				diagnosed|=2
				tell("乙　釉色尚好，裂纹已入胎。",4.3,"drop")
			else:tell("丙　新烧试样，无旧件编号。",3.6,"wood")
		return
	if id=="tile_c":
		stored=target=="store"
		if stored: tell("新样已收。",1.7,"wood")
		elif target.begins_with("tile_"): tell("新件盖住了原来的编号。",3.,"bad")
	elif id in ["tile_a","tile_b"]:
		if target=="store":tell("这是有编号的旧件，请先核对勘察记录。",3.,"bad")
		else:tell("把勘察透片覆上来，对照编号。",2.7)
	else:
		var ok:bool=(target=="tile_a" and id=="keep") or (target=="tile_b" and id=="check")
		if id=="keep":kept=false
		else:checked=false
		if not target.begins_with("tile_"):return
		if target=="tile_c":tell("新样不挂旧件签。",2.,"bad")
		elif (diagnosed & (1 if target=="tile_a" else 2))==0:
			tell("检测片还没对过这一件。",2.6,"bad")
		elif ok:
			if id=="keep":kept=true
			else:checked=true
			tell("留用甲瓦，脱釉处仍可辨。" if kept and id=="keep" else "乙瓦挂签，等待复核。",2.6,"good")
		else:tell("再看检测片，要查的是胎体。",2.6,"bad")
	if stored:item.tile_c.position=TRAY+Vector3.UP*.09
	if kept:item.keep.position=A+Vector3(0,.113,.29)
	if checked:item.check.position=B+Vector3(0,.113,.29)
	if kept and checked and stored:
		item.glass.position=ORIGIN.glass
		tell("旧瓦留在原处。雨声里，绢屏展开。",2.2,"bell")
		after(ROBE,2.)

func album_action(id:String)->void:
	match id:
		"portrait":
			album|=1
			portrait=0
			tell("明宣宗坐像　翼善冠，云龙黄袍。",3.7,"cloth")
		"hunt":
			album|=2
			portrait=1
			tell("还是明宣宗。行猎时，黄比甲下露出窄红袖。",4.4,"cloth")
		"robe":
			if album!=3:tell("先看左边两幅画。同一个人，穿的是什么？",3.)
			else:
				portrait=2
				tell("明神宗　定陵出土衮服纹样拟绘。试着拉开绢屏。",3.6,"bell")
		"visitor":
			if compared and fabric>.81:
				tell("《万历起居注》记下了他的到访，未记此衣。",3.3,"cloth")
				after(NEWSTONE,2.9)

func slide(value:float)->void:
	if phase==ROBE and portrait!=2:
		tell("先看两幅小像，再照亮衮服。",2.3)
		return
	fabric=clampf(value,0.,1.)
	if phase==ROBE:
		item.bar.position.x=1.6+1.5*fabric
		item.visitor.visible=fabric>.81
		item.visitor.collision_layer=1 if fabric>.81 else 0
		item.robe.collision_layer=0 if fabric>.81 else 1
	if fabric>.81 and not compared:
		compared=true
		sound.cue("cloth")
		tell("春祭有记。当天穿这件衣服吗？" if phase==ROBE else "那半道云，随屏走了。",3.4)

func try_sample(target:String)->void:
	fitted=target=="left"
	item.sample.position=L if fitted else NEW
	if fitted:
		returned=false
		tell("云纹正好接上。可它原本就在那里吗？",3.5,"bell")
	elif target in ["return","archive"]:
		returned=true
		tell("新石已回盘。",2.,"wood")

func archive()->void:
	if fitted:tell("先将试样撤回木盘。",2.4,"bad")
	elif not compared:tell("云纹的来历，还可以再查一查。",3.,"bad")
	elif not inspected:tell("看过这块石头的侧款了吗？按空格细看。",3.7,"bad")
	else:
		returned=true
		tell("推想留在图上。原址，暂留其缺。",2.8,"good")
		after(SIGN,2.2)

func seal_book()->void:
	if not (seated=="right" and kept and checked and stored and returned): return
	item.seal.position=Vector3(-.51,.271,2.273)
	sealed=true
	stamp.visible=true
	tell("原件归安，缺处暂留。",2.7,"seal")
	after(POND,2.6)
