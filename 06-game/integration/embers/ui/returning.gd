extends RefCounted
## One uninterrupted recollection, including when the text turns.
const INK:=Color("080b0c")
const ASH:=Color("e2d4bf")
const INTRO:=7.12
const HEAD:=.34
const TAIL:=.53
const VOICE:=preload("res://integration/embers/jiashen/narration.gd").TAKES

var b:Control
var m:Node3D
var now:="first"
var span:=.0
var heard:=false

func _init(canvas:Control) -> void:
	b=canvas
	m=canvas.host

func take_for(n:int) -> String:
	match n:
		2:
			if m.ledger.data.woven: return "second_done"
			return "second"
		3:
			if m.ledger.known("shield") or m.ledger.known("covered"): return "third_safe"
			return "third_pair" if m.ledger.known("pat") else "third"
		4: return "fourth"
		5: return "last"
	return "first"

func begin(n:int) -> void:
	now=take_for(n)
	heard=false
	span=HEAD+VOICE[now][1]+TAIL

func expose() -> void:
	var t:float
	if m.state=="unwind": t=m.age
	elif m.state=="rewind" and m.rebuild>=1.: t=m.linger-.25
	else: return
	if not heard and t>=HEAD:
		heard=true
		m.cast.speak("".join(VOICE[now][0]))

func _shade(strength:float) -> void:
	var frame:Rect2=b.full
	var floor_edge:=Vector2(frame.position.x,frame.end.y)
	var across:=Vector2.RIGHT*frame.size.x
	b.grad(floor_edge,floor_edge-Vector2.DOWN*(frame.size.y*.64),across,Color(INK,.965*strength),Color(INK,0.))

func introduction(t:float) -> void:
	var v:=1.-smoothstep(INTRO-.875,INTRO,t)
	_shade(v)
	var a:=smoothstep(.098,.472,t)*(1.-smoothstep(3.21,3.65,t))
	b.subtitle("崇祯十七年（1644）　昌平定陵\n祾恩殿供奉帝后神位。我是守在这里的守陵人。",893.,a,36)
	a=smoothstep(3.49,3.91,t)*(1.-smoothstep(6.66,7.04,t))
	b.subtitle("那天黄昏，火从帷边蹿上了屋梁。\n我只想着，把人带出去，把殿守住。",893.,a,36)
	b.mid("祾恩殿曾遭兵火，后经重建又毁。人物与火灾经过为艺术创作。",960.,1014.,23,Color(ASH,v*.9),b.HEI)

func turn(t:float) -> void:
	# Cover the cut at both ends. The bell and cloth remain audible.
	var v:=1.-smoothstep(span-.47,span,t)
	b.draw_rect(b.full,Color(0.,0.,0.,v))
	var lines:Array=VOICE[now][0]
	var cut:float=HEAD+VOICE[now][2][1]
	var a:=smoothstep(.06,HEAD+.055,t)*(1.-smoothstep(span-.66,span-.17,t))
	var page:=0 if t<cut else 2
	var visibility:=smoothstep(.0,.162,absf(t-cut))
	b.subtitle(lines[page]+"\n"+lines[page+1],538.,a*visibility,40)

func countdown() -> void:
	var seconds:float=-1.
	if m.state=="opening":
		seconds=m.studio.Incident.OPEN_DURATION-m.age
	elif m.state=="day":
		seconds=m.day.until_fall()
	if seconds<=.0 or seconds>5.78: return
	var alpha:=smoothstep(.0,.35,seconds)*(1.-smoothstep(5.32,5.77,seconds))
	var phrase:="主梁将断　%d 秒"%ceili(minf(seconds,5.))
	var sz:int=31 if b.large else 26
	b.luminous(phrase,Vector2(960.-b.width(phrase,sz)*.5,94.),sz,Color(b.FLAKE if seconds<2.2 else b.PEARL,alpha),b.HEI)
