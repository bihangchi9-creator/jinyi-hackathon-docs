extends Control
## Coordinates are in the 1920×1080 composition. Only the full-bleed washes
## extend outside the safe frame. Every text coordinate names its baseline.
const Lettering = preload("res://integration/embers/lettering.gd")
const BELL = preload("res://integration/embers/ui/bell.svg")
const BRAND = preload("res://integration/embers/ui/yujin.svg")
const DIE = preload("res://integration/embers/ui/keeper_print.png")
const PAPER = preload("res://integration/embers/ui/laid.png")
const SILK = preload("res://integration/embers/ui/silk.png")
const NIGHT := Color("090f12")
const BLUE := Color("193139")
const GOLD := Color("f2cc88")
const PEARL := Color("fff5df")
const MUTE := Color("dfd8c8")
const GLOW := Color("ffe6af")
const FLAKE := Color("ffad85")
const VERMILION := Color("b43920")
const INK := Color("2d251e")
const FAINT := Color("70573e")
const RED := Color("952d19")
const SONG := 0
const HEI := 1
const MARGIN := 90.
const CENTRE := Vector2(960,540)
const DIGITS := ["零","一","二","三","四","五","六","七","八","九","十"]
const ORDINAL := ["壹","贰","叁"]
var font: Font = Lettering.SONG
var host: Node3D
var book: RefCounted
var zoom := 1.
var origin := Vector2.ZERO
var full := Rect2(0,0,1920,1080)
var regions: Array = []
var choices: Array = []
var nav: Array = []
var cursor := Vector2(-200,-200)
var focused := ""
var hover := ""
var pressed := ""
var warmth := {}
var veil: ImageTexture
var seconds := 0.
var opened := 0.
var incident := 0.
var changing := ""
var tag := ""
var switched := 0.
var large := false
var reduce := false
var seen_move := false
var seen_reel := false
var seen_pause := false
var turn := 0.
var section := 0
var focus_pic := 0
var spread := false
var menu_back := ""
var guide := 0
var pick_age := 0.
var selected_part := -1
var noise := AudioStreamPlayer.new()
var last_sound := -1.
var last_mark := 0

func prepare() -> void:
	# The desk remains audible when the 3D world is suspended. Reuse
	# the same recordings as the world and respect global mute.
	noise.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(noise)
	host.game.mute_changed.connect(_muted)
	var brush := Image.create(256,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 256:
			var point := Vector2(x/127.5-1.,y/63.5-1.)
			var a := 1.-smoothstep(.06,1.,point.length())
			brush.set_pixel(x,y,Color(1,1,1,a*a))
	veil = ImageTexture.create_from_image(brush)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _muted(off: bool) -> void:
	if off:
		noise.stop()

func _exit_tree() -> void:
	noise.stop()
	noise.stream=null

func rustle(voice: StringName,volume := -19.) -> void:
	if not host.audio or host.game.muted or not host.audio.samples.has(voice):
		return
	if voice==&"weft" and seconds-last_sound<.084:
		return
	last_sound=seconds
	noise.stream=host.audio.samples[voice]
	noise.volume_db=volume
	noise.pitch_scale=.89 if voice==&"paper" else 1.
	noise.play()

func layout() -> void:
	zoom = maxf(.001,minf(size.x/1920.,size.y/1080.))
	origin = (size-Vector2(1920,1080)*zoom)*.5
	full = Rect2(-origin/zoom,size/zoom)
	draw_set_transform(origin,0.,Vector2.ONE*zoom)
	choices.clear()
	regions.clear()
	nav.clear()

func project(point: Vector3) -> Vector2:
	return (host.eye.unproject_position(point)-origin)/zoom

static func number(i: int) -> String:
	return DIGITS[i] if i>=0 and i<DIGITS.size() else str(i)

func face(kind: int) -> Font:
	return Lettering.HEI if kind==HEI else font

func width(t: String, sz: int, kind := SONG) -> float:
	return face(kind).get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x

func write(t: String,x: float,y: float,sz: int,color := PEARL,kind := SONG,shade := true) -> void:
	if t.is_empty() or color.a<=.002:
		return
	var f := face(kind)
	var p := Vector2(roundf(x),roundf(y))
	if shade and color.get_luminance()>.39:
		draw_string(f,p+Vector2(0,2),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(NIGHT,.79*color.a))
	draw_string(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)

func mid(t: String,x: float,y: float,sz: int,color := PEARL,kind := SONG,shade := true) -> void:
	write(t,x-width(t,sz,kind)*.5,y,sz,color,kind,shade)

func right(t: String,x: float,y: float,sz: int,color := PEARL,kind := SONG) -> void:
	write(t,x-width(t,sz,kind),y,sz,color,kind)

func tracked(t: String,x: float,y: float,sz: int,gap: float,col := PEARL,kind := SONG) -> void:
	for c in t:
		write(c,x,y,sz,col,kind)
		x+=width(c,sz,kind)+gap

func rows(body: String,max_width: float,sz: int,kind := SONG) -> PackedStringArray:
	# Keep opening marks with the next ideograph. Never strand closing marks
	# or half of a short key name on the next baseline.
	var result := PackedStringArray()
	for paragraph in body.split("\n"):
		if width(paragraph,sz,kind)<=max_width:
			result.append(paragraph)
			continue
		var row := ""
		var i := 0
		while i<paragraph.length():
			var cluster := paragraph[i]
			i+=1
			if cluster in "「『《（【“" and i<paragraph.length():
				cluster+=paragraph[i]
				i+=1
			while i<paragraph.length() and (paragraph[i] in "，。、？！：；」』）》】”％…·" or (cluster[-1].unicode_at(0)<128 and paragraph[i].unicode_at(0)<128 and paragraph[i]!=" ")):
				cluster+=paragraph[i]
				i+=1
			if row!="" and width(row+cluster,sz,kind)>max_width:
				result.append(row)
				row=""
			row+=cluster
		result.append(row)
	return result

func block(t: String,x: float,y: float,span: float,sz: int,color := PEARL,leading := 46.,kind := SONG,center := false) -> float:
	for r in rows(t,span,sz,kind):
		if center:
			mid(r,x,y,sz,color,kind)
		else:
			write(r,x,y,sz,color,kind)
		y+=leading
	return y

func fog(p: Vector2,radius: Vector2,alpha := .78,col := NIGHT) -> void:
	draw_texture_rect(veil,Rect2(p-radius,2.*radius),false,Color(col,alpha))

func grad(a: Vector2,b: Vector2,span: Vector2,first: Color,last: Color) -> void:
	draw_polygon(PackedVector2Array([a,b,b+span,a+span]),PackedColorArray([first,last,last,first]))

func shade_left(reach := 1160.,opacity := .97) -> void:
	var span := Vector2.DOWN*full.size.y
	if full.position.x<-.1:
		grad(full.position,Vector2(0,full.position.y),span,Color(NIGHT,opacity),Color(NIGHT,opacity))
	var at := Vector2(0,full.position.y)
	var end := Vector2(reach,full.position.y)
	var bend := at.lerp(end,.44)
	grad(at,bend,span,Color(NIGHT,opacity),Color(NIGHT,opacity*.85))
	grad(bend,end,span,Color(NIGHT,opacity*.85),Color(NIGHT,0.))

func foot(top := 728.,opacity := .93) -> void:
	var span := Vector2.RIGHT*full.size.x
	var a := Vector2(full.position.x,top)
	var b := Vector2(full.position.x,1080)
	var c := a.lerp(b,.32)
	grad(a,c,span,Color(NIGHT,0.),Color(NIGHT,.178*opacity))
	grad(c,b,span,Color(NIGHT,.178*opacity),Color(NIGHT,opacity))
	if full.end.y>1080.:
		draw_rect(Rect2(full.position.x,1080,full.size.x,full.end.y-1080.),Color(NIGHT,opacity))

func stroke(points: Array,col: Color,w := 1.6) -> void:
	draw_polyline(PackedVector2Array(points),col,w,true)

func line(a: Vector2,b: Vector2,col: Color,w := 1.5) -> void:
	draw_line(a,b,col,w,true)

func gem(p: Vector2,r: float,col: Color,aspect := .71) -> void:
	var a := Vector2(0,r)
	var b := Vector2(r*aspect,0)
	draw_colored_polygon(PackedVector2Array([p-a,p+b,p+a,p-b]),col)

func rule(x: float,y: float,length_: float,col := GOLD,weight := 1.5) -> void:
	var p := Vector2(x,y)
	var q := p+Vector2(length_,0.)
	grad(p,q,Vector2(0.,weight),col,Color(col,0.))

func needle(p: Vector2,col := GOLD,size_ := 1.) -> void:
	var a := 6.*size_
	var b := 16.*size_
	var x := Vector2(b,0)
	var y := Vector2(0,a)
	stroke([p-x,p-y,p+x,p+y,p-x],col,1.65*size_)
	gem(p,3.2*size_,col,1.65)
	rule(p.x-b,p.y,-36.*size_,col)
	line(p+x,p+x*1.6,col,1.3)

func signet(p: Vector2,sz := 64.,col := VERMILION,slant := -.068) -> void:
	draw_set_transform(origin+p*zoom,slant,Vector2.ONE*zoom)
	draw_texture_rect(DIE,Rect2(-.36*sz,-.5*sz,.72*sz,sz),false,col)
	draw_set_transform(origin,0.,Vector2.ONE*zoom)

func bell(p: Vector2,h := 54.,col := GOLD,angle := 0.) -> void:
	draw_set_transform(origin+p*zoom,angle,Vector2.ONE*zoom)
	draw_texture_rect(BELL,Rect2(-.38*h,-h*.5,.76*h,h),false,col)
	draw_set_transform(origin,0.,Vector2.ONE*zoom)

func ticket(x: float,y: float,size_: float,progress: float,color := GOLD) -> void:
	var p := Vector2(x,y)
	draw_arc(p,size_,0.,TAU,72,Color(color,.28),1.8,true)
	if progress>0.:
		draw_arc(p,size_,-PI*.5,TAU*minf(progress,1.)-PI*.5,72,color,3.,true)
		gem(p+Vector2.UP.rotated(TAU*progress)*size_,5.,color)

func hit(id: String,area: Rect2,keyboard := false) -> bool:
	regions.append([area,id])
	if keyboard:
		nav.append(id)
	return selected(id)

func selected(id: String) -> bool:
	return id!="" and (id==hover or id==focused)

func energy(id: String) -> float:
	if selected(id):
		return .61+.39*float(warmth.get(id,0.))
	return .47*float(warmth.get(id,0.))

func key_width(key: String,sz: int) -> float:
	return maxf(sz+19.,width(key,sz,HEI)+23.)

func keycap(key: String,cx: float,cy: float,sz := 24,hot := false,paper := false,opacity := 1.) -> void:
	var w := key_width(key,sz)
	var h := sz+16.
	var r := Rect2(cx-w*.5,cy-h*.5,w,h)
	var col := (RED if hot else FAINT) if paper else (GOLD if hot else MUTE)
	var base := INK if paper else NIGHT
	var fill := Color(base,.05 if paper else .51)
	if hot:
		fill = col
	var corners := PackedVector2Array()
	for i in 4:
		var a := 5.
		var start := (i+2)*PI*.5
		var p := r.get_center()+Vector2(signf(cos(start+.6)),signf(sin(start+.6)))*(r.size*.5-Vector2.ONE*a)
		for j in 6:
			corners.append(p+a*Vector2.from_angle(start+PI*.1*j))
	corners.append(corners[0])
	fill.a*=opacity
	draw_colored_polygon(corners,fill)
	draw_polyline(corners,Color(col,.86*opacity),1.45,true)
	var letter:Color=(PEARL if paper else NIGHT) if hot else (INK if paper else PEARL)
	mid(key,cx,cy+sz*.36,sz,Color(letter,opacity),HEI,false)

func prompt(id: String,key: String,t: String,cx: float,y: float,sz := 27,accent := false,paper := false,enabled := true) -> Rect2:
	var ks := 22 if sz<29 else 24
	var kw := key_width(key,ks) if key!="" else 0.
	var w := width(t,sz,HEI)+kw+(15. if kw else 0.)
	var box := Rect2(cx-w*.5-14.,y-33.,w+28.,66.)
	var active := id!="" and enabled and hit(id,box)
	var down := id!="" and id==pressed
	if down:
		y+=1.
		accent=true
	var col := (RED if accent or active else INK) if paper else (GOLD if accent or active else PEARL)
	if not enabled:
		col = Color(FAINT if paper else MUTE,.62)
	if key!="":
		keycap(key,cx-w*.5+kw*.5,y,ks,active or accent and enabled,paper)
	write(t,cx-w*.5+kw+(15. if kw else 0.),y+sz*.36,sz,col,HEI)
	if active:
		rule(box.position.x+14.,y+27.,w*energy(id),col,1.8)
	return box

func option(cmd: String,t: String,cx: float,y: float,w: float,sz := 32,paper := false) -> void:
	choices.append(cmd)
	var hot := hit(cmd,Rect2(cx-w*.5,y-34,w,68),true)
	var tint := (RED if hot else INK) if paper else (GOLD if hot else PEARL)
	var a := energy(cmd)
	var edge := width(t,sz)*.5
	if a>.01:
		needle(Vector2(cx-edge-34,y),Color(tint,a),.79)
		rule(cx-edge,y+sz*.82,edge*2.4,Color(tint,a*.85))
	mid(t,cx,y+sz*.36,sz,tint)
	if hot and hover=="" and edge+94.<w*.5:
		keycap("Enter",cx+edge+52.,y,21,false,paper)

func options(list: Array,cy: float,w := 356.,paper := false,sz := 32) -> void:
	for i in list.size():
		option(list[i][0],list[i][1],960.+(i+.5-list.size()*.5)*w,cy,w,sz,paper)

func heading(title: String,sub := "",mark := true) -> void:
	var x := MARGIN+(69. if mark else 0.)
	var y := 107.
	var sz := 39
	fog(Vector2(188,72),Vector2(maxf(848.,width(title,sz)*1.56+310.),284.),.86)
	if mark:
		line(Vector2(109,full.position.y),Vector2(109,70),Color(GOLD,.73))
		gem(Vector2(109,57),7.,VERMILION)
		var sway := sin(seconds*1.94)*.069
		if host.state=="day":
			sway=sin(host.day.time*1.975)*.114
		bell(Vector2(109,95),53.,GOLD,.055 if reduce else sway)
	write(title,x,y,sz)
	if sub!="":
		write(sub,x+2,y+51.,27,GOLD,HEI)

# Captions keep the same baseline across sunlight, the loom and the fire.
# Only the contours receive ink. The 3D image stays at its actual exposure.
func luminous(t:String,p:Vector2,sz:int,col:Color,kind:=SONG) -> void:
	if t=="" or col.a<.004: return
	p=p.round()
	var f:=face(kind)
	draw_string_outline(f,p+Vector2(0,2),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,6,Color(NIGHT,col.a*.49))
	draw_string_outline(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,3,Color(NIGHT,col.a*.92))
	if kind==SONG:
		# Keep the fine horizontals legible against sunlit balustrades.
		draw_string_outline(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,1,Color(col,col.a*.35))
	draw_string(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func subtitle(t:String,y:=935.,alpha:=1.,size_:=35) -> void:
	if t=="" or alpha<.005: return
	var sz:=size_+(6 if large else 0)
	var text:=rows(t,1376.,sz)
	for i in mini(2,text.size()):
		var pos:=Vector2(960.-.5*width(text[i],sz),y-(mini(2,text.size())-1-i)*(sz+14.))
		luminous(text[i],pos,sz,Color(PEARL,alpha))

func speak(t:String,key:String,progress:=-1.,y:=1002.,active:=false,opacity:=1.) -> void:
	if t=="" or opacity<.005: return
	var sz:=31 if large else 26
	var ks:=24 if large else 21
	var kw:=key_width(key,ks)
	var start:=960.-(width(t,sz,HEI)+kw+14.)*.5
	if progress>=0.: ticket(start+kw*.5,y,32.,progress)
	keycap(key,start+kw*.5,y,ks,active,false,opacity)
	luminous(t,Vector2(start+kw+14.,y+sz*.36),sz,Color(PEARL,opacity),HEI)
