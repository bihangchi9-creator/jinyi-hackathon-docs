extends RefCounted
## The spoken return ends on the action still possible in this morning.
## Share the same target as help and the compass, even after resuming.
const STRIP=preload("res://integration/embers/album/wish.png")
const DAY:=["","初回清晨","第二回","第三回","第四回","最后的清晨"]
const CHAPTER:=["","那声瓷响","红衣与火","窗外的风","折返的人","再看一眼"]
const TASK:={
	"lamp":"到殿内东侧，把供灯移开",
	"drape":"灯已移开，回望殿内的西帷",
	"loom":"沿青幡去东织房，接过木梭",
	"wind":"从西廊绕到窗外，挡住飞火",
	"gate":"回到殿内西间，抬梁救人",
	"vista":"随工匠出殿，抬头向南望",
	"steps":"走下正阶，走到脚印折回的地方",
	"book":"回到南门内，翻看值守簿",
	"farewell":"想告别时，在广场回望大殿"}
var archive:=-1
var previous:=""
var changed:=.0
var note_age:=99.
var line:=""

func tick(m:Node3D,dt:float) -> void:
	var data:Dictionary=m.ledger.data
	var notes:int=data.notes.size()
	note_age+=dt
	if notes!=archive:
		note_age=.0 if archive>=0 and (not m.touring or m.day_age>1.) and notes>archive and m.state in ["day","print","sip","book","brocade","thread","setting"] and data.n<5 else 99.
		archive=notes
		if notes:
			line=String(data.notes[-1]).split("。")[0].split("，")[0].left(15)
	if m.state!="day" and note_age<1.: note_age=.0 if m.state in ["print","sip","book","brocade","thread","setting"] else 99.

func shown(m:Node3D) -> bool:
	return m.state=="day" and not m.minimal and m.modal=="" and not m.day.backward and not m.day.frozen and not m.grove.active

func note(m:Node3D) -> bool:
	return shown(m) and note_age<4.85 and m.album.pick_age>5.55 and m.day.time<118. and m.stitches.alpha<.01

func draw(b:Control) -> void:
	var m:Node3D=b.host
	if not shown(m) and m.state!="bearing": return
	var data:Dictionary=m.ledger.data
	var n:int=data.n
	var key:String=b.field._story_goal()
	var title:String=DAY[n]+"　·　"+CHAPTER[n]
	var text:String=TASK.get(key,"")
	var free:bool=m.touring
	if free:
		title="山野寻章　·　%d / 12"%m.album.recent.size()
		text="靠近自动入册　　C 看十二章"
		if b.field.chosen.begins_with("seal_"):
			var id:=int(b.field.chosen.substr(5))
			title="寻"+m.album.label(b.field.chosen)+"　·　%d / 12"%m.album.recent.size()
			text=m.album.WHERE[id]
		elif m.album.recent.size()==12: text="十二章齐了，翻开集章册看看"
	elif m.state=="bearing": text="找块平坦石地，按 E 放稳灯"
	elif key=="drape" and n==2: text="红纬织好了，去西帷看她举布" if m.day.time<126. else "西帷着火了，走近帮她压住布"
	elif key=="drape" and m.day.time>125.3:
		text="西帷起火了！进殿看向西侧"
		if m.day.see_drape(): text="供灯已经移开，火从哪儿来？"
	elif key=="wind" and m.day.missed(): text="倒回起风之前，再拦一次火星"
	elif n==5: text=TASK.farewell
	if m.grove.active: return
	if not free and key=="drape":
		if m.day.caught_edge>=.0: text="布边压下了火，留意西北窗"
		elif n==2 and m.ledger.known("rescue_cloth") and m.day.time>129.2: text="她用的是那块红布，再看一眼窗边"
	if not free and key=="wind" and (data.shutter or data.brazier) and not m.day.missed(): text="看风越过挡板，留意飞火的去向"
	if text!="" and (n!=5 or free or m.day_age<14. or b.field.followed>.01) and (not free or m.day_age<13. or b.field.chosen!="" or m.reading):
		if previous!=text:
			previous=text
			changed=m.clock
		var age:float=m.clock-changed
		var fade:=smoothstep(.31,.91,m.day_age)
		if age>.34 and b.reduce: fade=1.
		var k:=1.16 if b.large else 1.
		var slide:=.0 if b.reduce else 10.*(1.-smoothstep(0.,.37,age))
		var at:=Vector2(15.,-33.*k-slide)
		b.draw_texture_rect(STRIP,Rect2(at,Vector2(573.,191.)*k),false,Color(1.,1.,1.,.93*fade))
		var sz:=mini(28,floori(417./text.length()))
		b.write(title,at.x+68.*k,at.y+84.*k,roundi(21.*k),Color(b.GOLD,fade),b.HEI)
		b.write(text,at.x+68.*k,at.y+119.*k,roundi(sz*k),Color(b.PEARL,fade))
	if note(m):
		var a:=smoothstep(.08,.4,note_age)*(1.-smoothstep(4.27,4.85,note_age))
		b.draw_texture_rect(STRIP,Rect2(1376.,700.,505.,168.),false,Color(1.,1.,1.,a))
		b.write("手记已添一页　·　左键翻阅" if m.focus=="" else "手记已添一页　·　Tab 后按 R",1447.,775.,21,Color(b.GOLD,a),b.HEI)
		b.write(line,1447.,806.,25,Color(b.PEARL,a))
