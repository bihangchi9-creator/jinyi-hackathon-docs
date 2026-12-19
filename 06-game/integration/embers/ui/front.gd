extends "res://integration/embers/ui/view.gd"

func _menu(id:String,t:String,y:float,size_:int,note:="",w:=522.) -> void:
	var title:bool=m.state=="title" and m.modal==""
	var x:=136. if title else 158.
	var a:=b.energy(id)
	b.hit(id,Rect2(102,y-34,w,68),true)
	var color:=PEARL.lerp(GLOW,a)
	var tx:=x+(.0 if b.reduce else a*6.)
	if a>.03:
		b.line(Vector2(x-25,y-13),Vector2(x-25,y+13),Color(NIGHT,.6*a),5.)
		b.line(Vector2(x-25,y-13),Vector2(x-25,y+13),Color(Color("e36042") if title else GOLD,a),3. if title else 2.4)
	b.luminous(t,Vector2(tx,y+size_*.34),size_,color)
	if note!="":
		b.luminous(note,Vector2(x+size_*t.length()+57,y+8.),23,Color(MUTE,.93),HEI)

func cover() -> void:
	var a:=1. if b.reduce else .5+.5*smoothstep(.0,1.24,m.age)
	var rect:=Rect2(76,158,640,290)
	b.draw_texture_rect(Brush.BRAND,rect,false,Color(Color.WHITE,a))
	b.choices.append("start")
	if d.saved:
		b.choices.append("continue")
		_menu("continue","继续昨日",485.,37,("第"+b.number(d.data.n)+"个清晨" if d.data.n>0 else "殿中") if not d.data.modern else "今日遗址")
		_menu("start","从头开始",559.,30,"第一人称")
	else:
		_menu("start","走入故事",485. if d.previous else 559.,37,"第一人称")
		if d.previous: _menu("previous","沿用旧记忆",559.,30,"保留原档")
		elif m.tip!="": b.subtitle(m.tip)
	b.choices.append("tour")
	_menu("tour","自由游览",637.,32 if d.saved else 36,"第三人称")
	_menu("pause","操作与设置",719.,30)
	_menu("credits","制作与出处",789.,30)

func ending() -> void:
	b.draw_rect(b.full,m.coda.BLACK)
	var a:=1. if b.reduce else smoothstep(.15,m.END_LINE,m.age)
	b.draw_texture_rect(Brush.BRAND,Rect2(772.,314.,532.,241.),false,Color(PEARL,a))
	b.mid("北京昌平　明十三陵 · 定陵祾恩殿遗址",960.,615.,28,Color(MUTE,a),HEI)
	b.choices.append_array(["watch","home","start"])
	var destinations:=[["watch","再走一走遗址",744.],["home","回到标题",999.],["start","从头开始",1210.]]
	for choice in destinations:
		var x:float=choice[2]
		var id:String=choice[0]
		var text:String=choice[1]
		var span:=b.width(text,27)
		var hot:=b.hit(id,Rect2(x-span*.5-29.,922.,span+58.,70.),true)
		var ink:=Color(GLOW if hot else PEARL,a)
		b.luminous(text,Vector2(x-span*.5,967),27,ink)
		if hot: b.line(Vector2(x-23,985),Vector2(x+23,985),ink,1.7)

func restart() -> void:
	b.draw_rect(b.full,Color(NIGHT,.82))
	b.mid("从头开始？",960,470,66)
	b.mid("再次入殿，会替换这一次的清晨记忆。",960,575,33,MUTE)
	b.options([["new","重新开始"],["continue","继续昨日"],["back","返回"]],752.,335.)

func pause() -> void:
	b.draw_rect(b.full,Color(NIGHT,.77))
	var home: bool = m.state=="title"
	b.write("设置",158,181,45,PEARL)
	b.choices.append_array(["back","assist","quality","home" if not home else "mute"])
	_menu("back","返回标题" if home else "回到现场",279.,38)
	var toggles := [
		["assist","迷路时自动指路","开启" if m.assist else "关闭"],
		["quality","画面细节","轻量" if m.game.economy else "完整"],
		["mute","游戏声音","关闭" if m.game.muted else "开启"],
		["fullscreen","全屏显示","开启" if m.get_window().mode==Window.MODE_FULLSCREEN else "关闭"],
		["large","加大字幕","开启" if b.large else "关闭"],
		["reduce","减少界面动效","开启" if b.reduce else "关闭"],
		["compass","方位小图","开启" if b.compass.enabled else "关闭"]]
	for i in toggles.size():
		var entry: Array = toggles[i]
		_menu(entry[0],entry[1],379.+i*70.,30)
		b.right(entry[2],578,388+i*70.,26,GOLD if b.selected(entry[0]) else MUTE,HEI)
	_menu("credits","制作与出处",867.,30)
	if not home:
		if m.footing.available():
			_menu("unstick","脱困，退回来路",937.,30)
			_menu("home","回到标题" if m.touring else "保存并回标题",1007.,30)
		else:
			_menu("home","回到标题" if m.touring else "保存并回标题",937.,30)
	var sec := floori(d.elapsed)
	b.write("操作",797,181,45)
	b.right("游览不改写故事进度" if m.touring else "%02d:%02d　　记下 %d 件事"%[sec/60,sec%60,d.data.notes.size()],1768,175,25,MUTE,HEI)
	b.rule(798,232,1065.,Color(GOLD,.7))
	var groups := [
		["脚下与手边",["WASD","走动，按住 Shift 快步"],["鼠标","环顾四周，也可用方向键"],["E","靠近，伸手或说话。也可用鼠标左键"],["Tab","舆图标路，空格看山野，C 翻集章册"],["H","需要时，听一句提醒"],["Esc","退出近看，或暂停"]],
		["昨日的时间",["右键","按住向过去走，也可以按 Q"],["松开","时间停住，能四处走动"],["轻点","让时间继续流动，再点一次停住"],["E","手边能动的东西，可以试着改变"],["Tab","打开方位图时，太阳也会等你"],["F2","只留对白字幕，再按一次恢复提示"]],
		["守陵人的手",["E","轻按端起供灯，到平地再按放下"],["E","靠近织机，按住送纬，到色界松手"],["E","在窗边落下或升起挡板"],["E","按住别闩抬梁"],["鼠标","入衣架拖动移光，右键细看，点木牌翻面"],["Esc","松开手，站回原处"]]]
	if m.touring:
		groups[1]=["漫步定陵",["V","切换第一人称和第三人称"],["滚轮","拉近或拉远第三人称镜头"],["空格","起跳。走入深水会自行游泳"],["左键","空手时，朝空处挥拳"],["E","靠近树干攀高，再按一次下来"],["F2","暂时收起地图和操作提示"]]
		groups[2][3]=["E","靠近织女和工匠，听他们说话"]
		groups[2][4]=["C","选未拾的章标路。贴近树干按 E 攀树"]
	var g: Array = groups[b.guide]
	b.write(g[0],798,315,36,GOLD)
	for i in range(1,g.size()):
		var cy := 322.+i*79.
		b.keycap(g[i][0],868,cy,24)
		b.write(g[i][1],982,cy+11,29,PEARL,HEI)
	b.prompt("guide_prev","A","上一页",901,901,25)
	b.mid("%d  /  3"%(b.guide+1),1272,910,26,GOLD,HEI)
	b.prompt("guide_next","D","下一页",1654,901,25)
	b.nav.append("lesson")
	b.prompt("lesson","","跳过教学" if m.tutorial else "恢复教学",908.,993.,26)
	if not home:
		b.nav.append("recall")
		b.prompt("recall","","重看当前引导",1272.,993.,26)
	b.mid("方向键选择　回车确认",1654,1002,23,MUTE,HEI)

func credits() -> void:
	b.draw_rect(b.full,Color(NIGHT,.88))
	b.draw_texture_rect(Brush.BRAND,Rect2(89,142,612,277),false,PEARL)
	b.block("明崇祯十七年，甲申兵火。\n祾恩殿后经重建，又遭损毁。\n\n守陵人、织女、工匠和炭笼\n飞火的经过均为虚构。织房、\n服饰与织样为艺术演绎。",151,511,572,30,MUTE,52.)
	b.write("制作与出处",759,132,47)
	var credit := [
		["世界、玩家与主工程","航驰"],
		["故事与原型设计","雪玉"],
		["人物与手部模型","舒然"],
		["声音与细节分工","李敏"],
		["引擎","Godot Engine 4.7.2  /  MIT"],
		["字体","志莽行书、思源宋体与黑体  /  SIL OFL 1.1"]]
	for i in credit.size():
		var y := 264.+i*86.
		b.write(credit[i][0],759,y,30,GOLD)
		b.write(credit[i][1],1131,y,28,PEARL,HEI)
	b.block("古琴演奏　Charlie Huang　《平沙落雁》《流水》《酒狂》\n史料参考《昌平山水记》、北京市文物局及故宫博物院。\n对白为合成配音，部分美术有 AI 辅助。录音与照片出处随附。",759,779,1040,27,MUTE,46.,HEI)
	b.choices.append("back")
	b.prompt("back","Esc","返回",860,973,30,true)
