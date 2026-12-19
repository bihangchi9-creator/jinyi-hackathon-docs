extends RefCounted
## Voice, camera and photographs share the paused story clock. Keep the
## viewer's walk on the actual steps until the first print comes into view.
const VOICE:=preload("res://integration/embers/jiashen/narration.gd").TAKES
const ROOT:="res://integration/embers/archive/"
var PLATES:=[
	["avenue","1871 – 1872","明十三陵神道","John Thomson","公有领域"],
	["dingling","约 1879","定陵","Lai Afong","康奈尔大学图书馆　公有领域"],
	["bases","2013","祾恩殿柱础","Can Zhao","CC BY-SA 3.0"],
	["lingxing","2017","定陵棂星门","Antigng","CC BY-SA 4.0"],
	["snow","2022","雪后定陵","Charlie fong","CC BY-SA 4.0"]] + ([
	["xxrr","2026-XXRR（锦衣黑客松）","第六个清晨","定陵祾恩殿遗址",""]
	] if ResourceLoader.exists(ROOT+"xxrr.jpg") else [])
const WORDS:=["remains","again","stone","home"]
const STEP:=722.
const SPEED:=137.
var roll_duration:=(1080.+STEP*PLATES.size())/SPEED
const BLACK:=Color("080908")
var cues:=PackedFloat32Array()
var turn:=.0
var finish:=.0
var next:=0
var images:Array[Texture2D]=[]
var score:=false
var pending:Array[String]=[]

func close() -> void:
	# A return to the title or a quit during the first seconds can leave
	# requests outstanding. Each accepted request needs one matching get.
	for source in pending:
		ResourceLoader.load_threaded_get(source)
	pending.clear()
	images.clear()

func begin() -> void:
	close()
	cues.clear()
	var at:=.73
	for key in WORDS:
		if key=="home":
			turn=at
			at+=roll_duration-.62
		cues.append(at)
		at+=float(VOICE[key][1])+.55
	finish=at+.28
	next=0
	score=false
	for record in PLATES:
		var path:String=ROOT+record[0]+".jpg"
		if ResourceLoader.load_threaded_request(path,"Texture2D")==OK: pending.append(path)

func tick(m:Node3D) -> void:
	var t:float=m.age
	if images.size()<PLATES.size():
		var source:String=ROOT+PLATES[images.size()][0]+".jpg"
		if not source in pending:
			images.append(load(source) as Texture2D)
		elif ResourceLoader.load_threaded_get_status(source)!=ResourceLoader.THREAD_LOAD_IN_PROGRESS or t>turn:
			images.append(ResourceLoader.load_threaded_get(source))
			pending.erase(source)
	if next<cues.size() and t>=cues[next]:
		m.cast.speak("".join(VOICE[WORDS[next]][0]))
		next+=1
	if not score and t>=turn:
		score=true
		if t<turn+1.: m.cast._play("kin",-10.7)
	if score and t>=cues[-1] and m.cast.score.playing: m.cast.score.stop()
	if t>=finish:
		m.enter("end")

func draw(b:Control,t:float) -> void:
	var dusk:=smoothstep(turn-1.14,turn+.11,t)
	if dusk>.0: b.draw_rect(b.full,Color(BLACK,dusk))
	if t>=turn and t<=turn+roll_duration:
		for i in images.size():
			var y:float=1080.+STEP*i-(t-turn)*SPEED
			if y>1080. or y+STEP<.0 or not images[i]: continue
			var data:Array=PLATES[i]
			var tex:=images[i]
			var shape:=tex.get_size()
			shape*=minf(1024./shape.x,621./shape.y)
			var mid:=y+310.
			var plate:=Rect2(1210.-shape.x*.5,mid-shape.y*.5,shape.x,shape.y)
			b.draw_texture_rect(tex,plate,false)
			b.right(data[1],600.,mid-68.,29,Color("c6ad81"),b.HEI)
			b.right(data[2],600.,mid-4.,45,Color("ece4d4"))
			b.right(data[3],600.,mid+66.,28,Color("c8c5b9"),b.HEI)
			b.right(data[4],600.,mid+108.,22,Color("a6a69b"),b.HEI)
	# The last words arrive over black, with enough time for the wind
	# to outlive them before the first menu item becomes available.
	if next==0: return
	var segment:Array=VOICE[WORDS[next-1]]
	var dt:=t-cues[next-1]
	var a:=smoothstep(.0,.19,dt)*(1.-smoothstep(segment[1]-.035,segment[1]+.32,dt))
	if next==4:
		b.subtitle("\n".join(segment[0]),568.,a,39)
	else:
		var seam:float=segment[2][0]
		var ix:=0 if dt<seam else 1
		b.subtitle(segment[0][ix],942.,a*smoothstep(.0,.115,absf(seam-dt)),36)
