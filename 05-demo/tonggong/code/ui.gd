extends "res://code/guide.gd"

const FACE:Font=preload("res://art/LXGWWenKai-Regular.ttf")
const BRUSH:Font=preload("res://art/MaShanZheng-Regular.ttf")
const WHITE:Color=Color("fff1d4")
const GOLD:Color=Color("efc787")
const SOFT:Color=Color("dbd7c6")
var fx:ShaderMaterial=ShaderMaterial.new()

func _ready()->void:
	var layer:ColorRect=ColorRect.new()
	layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fx.shader=preload("res://shaders/film.gdshader")
	layer.material=fx
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.show_behind_parent=true
	add_child(layer)

func word(s:String,x:float,y:float,h:int=25,c:Color=WHITE,f:Font=FACE,shadow:bool=true)->void:
	var pt:Vector2=Vector2(x-f.get_string_size(s,0,-1,h).x*.5,y+h*.31)
	if shadow:
		draw_string_outline(f,pt+Vector2.DOWN*1.4,s,0,-1,h,7,Color(.016,.014,.01,c.a*.53))
		draw_string_outline(f,pt,s,0,-1,h,2,Color(.02,.011,.007,c.a*.62))
	draw_string(f,pt,s,0,-1,h,c)

func line(x:float,y:float,w:float,c:Color)->void:
	draw_line(Vector2(x,y),Vector2(x+w,y),c,1.25,true)

func diamond(p:Vector2,r:float,c:Color)->void:
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r*.73,p+Vector2.DOWN*r,p+Vector2.LEFT*r*.73]),c)

func _header()->void:
	word("归安",104,72,57,WHITE,BRUSH)
	draw_rect(Rect2(174,47,27,52),Color("a03825"))
	draw_rect(Rect2(176,49,23,48),Color("f2c892"),false,1.)
	word("景",187,61,18,WHITE,BRUSH,false)
	word("陵",187,83,18,WHITE,BRUSH,false)
	word("隔 世 同 工",122,121,20,GOLD)
	var tip:String="H  手记      F  全屏      M  "+("开声" if g.muted else "静音")
	word(tip,1391,54,19,SOFT)
	if g.phase==0 and g.knocks.is_empty() and FileAccess.file_exists(g.checkpoint):
		word("C  接续上次勘察",1452,89,20,GOLD)

func _pins()->void:
	var pulse:float=.5+.5*sin(g.clock*3.2)
	var ids:Array=targets()
	if not g.hovered.is_empty() and g.hovered!="water" and not g.hovered in ids:ids.append(g.hovered)
	for id:String in ids:
		var b:StaticBody3D=g.item[id]
		if not b.is_visible_in_tree() or g.cam.is_position_behind(b.global_position):continue
		var p:Vector2=g.cam.unproject_position(b.global_position)
		var hot:bool=id==g.hovered or id==g.pressing
		var r:float=19.+pulse*3.2 if hot else 13.+pulse*3.
		var col:Color=WHITE if hot else Color(1.,.849,.55,.7+pulse*.26)
		if not Rect2(12,16,1576,868).has_point(p):continue
		draw_circle(p,r+1,Color(.026,.018,.009,.22))
		draw_arc(p,r,0.,TAU,48,Color(0,0,0,.48),3.6,true)
		draw_arc(p,r,0.,TAU,48,col,1.36,true)
		draw_arc(p,r+5.,-.8+.7*pulse,1.06+.7*pulse,21,col,1.5,true)
		diamond(p,5.,col)
		if hot or (g.idle>7. and g.hold=="" and id!="pad"):
			word(LABELS.get(id,""),clampf(p.x,150.,1450.),p.y-45.,23,col)
		if id in ["bar","rule","rail","lamp"] and (id!="lamp" or g.phase in [1,9]):
			var v:Vector2=Vector2.DOWN if id in ["rule","lamp"] else Vector2.RIGHT
			var q:Vector2=p+v*(42.+pulse*8.)
			var side:Vector2=v.orthogonal()
			draw_polyline(PackedVector2Array([q+side*7.-v*6.,q,q-side*7.-v*6.]),col,2.2,true)

func _draw()->void:
	if not is_instance_valid(g) or not g.is_node_ready():return
	fx.set_shader_parameter("washed",g.sky)
	fx.set_shader_parameter("black",0. if g.phase>=10 or g.ui_off else 1.)
	fx.set_shader_parameter("hush",1. if g.show_help else 0.)
	if g.show_help:
		_journal()
		return
	if g.ui_off:return
	if g.phase>=10:
		if g.phase==11:
			var alpha:float=smoothstep(.0,2.,g.elapsed)
			word("归 安",800,95,78,Color(WHITE,alpha),BRUSH)
			word("他 没 有 留 下 名 字， 却 认 得 你 的 三 声。",800,173,24,Color(WHITE,alpha))
			word("划水回看     ·     H  出处     ·     V  隐字     ·     R  重来",800,848,21,Color(GOLD,alpha))
		return
	_header()
	_pins()
	var text:Array=prompt()
	if g.hint_time>0.:
		text[0]=g.hint
		if g.lock>0.:text[1]=""
	var tag:String=TITLE[g.phase]
	if g.phase==0:
		for i:int in 3:
			var p:Vector2=Vector2(769+i*31,749)
			draw_circle(p,7,Color(.08,.04,.016,.48))
			draw_arc(p,7.,0.,TAU,32,GOLD,1.25,true)
			if i<g.knocks.size():diamond(p,6.,WHITE)
	else:
		word(tag,800,747,23,GOLD)
	for side:int in [-1,1]:
		line(800+side*67,748,side*92,Color(GOLD,.6))
		diamond(Vector2(800+side*65,748),3.8,GOLD)
	word(text[0],800,796,34,WHITE)
	word(text[1],800,849,23,SOFT)
	if g.phase==1 or (g.phase==7 and g.memory>.31):
		word("绢屏展陈   ·   殿影推想",1380,111,21,GOLD)

func _journal()->void:
	var paper:Color=Color("e4cca3")
	var ink:Color=Color("36271c")
	var cinnabar:Color=Color("8f3726")
	draw_rect(Rect2(268,135,1064,630),Color("110d0ad8"))
	draw_rect(Rect2(260,126,1064,630),paper)
	draw_rect(Rect2(275,141,1034,600),cinnabar,false,1.3)
	draw_rect(Rect2(280,146,1024,590),cinnabar,false,.7)
	var body:Array=notes()
	word(body[0],790,222,55,cinnabar,BRUSH,false)
	line(353,279,881,cinnabar)
	for i:int in 4:word(body[i+1],790,330+61*i,26,ink,FACE,false)
	line(353,575,881,cinnabar)
	word("拖动或点取再点放   ·   滚轮缩放   ·   空处拖动环看   ·   Esc 放手与回正",790,620,22,ink,FACE,false)
	word("H  收起手记     /     V  隐字     /     R  从头再来",790,684,24,cinnabar,FACE,false)
