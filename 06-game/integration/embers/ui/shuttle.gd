extends "res://integration/embers/ui/view.gd"
## Every brocade silhouette is filled by individual returns of the weft.
## Fire uses exactly the same contour as the physical woven sample.
const Fire = preload("res://integration/doorway/fire_pattern.gd")
var swatches: Array[PackedVector2Array] = []

func _init(canvas: Brush) -> void:
	super(canvas)
	var mount := PackedVector2Array([Vector2(-51,30),Vector2(-45,13),Vector2(-37,8),Vector2(-33,-14),
		Vector2(-23,-5),Vector2(-18,10),Vector2(-11,-22),Vector2(-1,-39),Vector2(11,-22),
		Vector2(20,5),Vector2(31,-19),Vector2(39,-5),Vector2(42,15),Vector2(52,30),
		Vector2(26,27),Vector2(12,35),Vector2(-13,35),Vector2(-28,26),Vector2(-51,30)])
	var fire := PackedVector2Array()
	var sun := PackedVector2Array()
	for i in 97:
		fire.append(Fire.pos(float(i)/96.)*Vector2(116,-116)+Vector2(2,5))
		sun.append(Vector2.from_angle(i*TAU/96.)*39.)
	swatches=[mount,fire,sun]

func stitch(p: Vector2,contour: PackedVector2Array,base: Color,hem: Color) -> void:
	for i in 43:
		var y := -43.+i*2.06
		var edges := PackedFloat32Array()
		for n in range(1,contour.size()):
			var a := contour[n-1]
			var c := contour[n]
			if (a.y>y)!=(c.y>y):
				edges.append(lerpf(a.x,c.x,(y-a.y)/(c.y-a.y)))
		edges.sort()
		for j in range(1,edges.size(),2):
			b.line(p+Vector2(edges[j-1],y),p+Vector2(edges[j],y),base.lerp(hem,.14 if i%3==1 else .36),1.82)
	var rim := PackedVector2Array()
	for v in contour:
		rim.append(p+v)
	b.draw_polyline(rim,hem,2.,true)

func swatch(i: int,at: Vector2) -> void:
	var id := "motif:"+str(i)
	b.choices.append(id)
	var active := b.hit(id,Rect2(at-Vector2(105,91),Vector2(210,237)),true)
	var intensity := b.energy(id)
	var home := at-Vector2(0,7.*intensity)
	b.draw_set_transform(b.origin+home*b.zoom,(i-1)*.047,Vector2.ONE*b.zoom)
	# Warp ends and folded selvedge of each cut piece. No button surrounds.
	var shade := Color("366163").lerp(Color("476f6e"),intensity)
	var cloth := Rect2(-79,-73,158,146)
	b.draw_rect(Rect2(-76,-66,158,146),Color(NIGHT,.72))
	b.draw_texture_rect(Brush.SILK,cloth,false,shade)
	for j in 62:
		var a := Vector2(-77+j*2.48,73)
		var edge := Vector2(-.98-sin(j),5.+sin(j*1.78)*3.)
		b.line(a,a+edge,Color("73918a",.75),1.7)
		b.line(a-Vector2(0,146),a-Vector2(0,146)-edge*.44,Color("8a937b",.67),1.65)
	for sign_ in [-1.,1.]:
		var x: float = sign_*68.
		b.line(Vector2(x,-73),Vector2(x,73),Color("132a31"),8.)
		b.line(Vector2(x,-73),Vector2(x,73),Color(GOLD,.72),2.6)
		for j in 18:
			var p := Vector2(x-2,-72+j*8)
			b.line(p,p+Vector2(4,5),GLOW,1.53)
		var y: float = 61.*sign_
		b.line(Vector2(-65,y),Vector2(65,y),Color(GOLD,.73),1.4)
		b.line(Vector2(-78,y+sign_*5.),Vector2(78,y+sign_*5.),Color("18262b"),4.)
	var dye: Color = [Color("8db6ac"),Color("c74322"),Color("b92f1d")][i]
	stitch(Vector2.ZERO,swatches[i],dye,Color("f7ce8b"))
	if i==0:
		b.stroke([Vector2(-33,11),Vector2(-26,19),Vector2(-7,12),Vector2(-1,-19),Vector2(8,17),Vector2(17,24),Vector2(33,11)],BLUE,3.)
		b.stroke([Vector2(-32,21),Vector2(-22,23),Vector2(-3,18),Vector2(12,25)],BLUE,1.6)
	if i==2:
		# A small stitched bird inside the sun disc.
		b.stroke([Vector2(-28,-12),Vector2(-13,-10),Vector2(-4,-3),Vector2(4,-12),Vector2(10,-11),Vector2(18,-9),Vector2(9,-6),Vector2(10,1),Vector2(3,7),Vector2(-9,6),Vector2(-21,17)],BLUE,4.)
		b.stroke([Vector2(-22,-6),Vector2(-12,1),Vector2(-7,1),Vector2(3,-6)],BLUE,3.)
		for j in 3:
			b.line(Vector2(j*4-5,6),Vector2(j*8-9,16),BLUE,2.4)
		b.draw_arc(Vector2.ZERO,33.,0.,TAU,65,Color(GOLD,.86),1.6,true)
	b.draw_set_transform(b.origin,0.,Vector2.ONE*b.zoom)
	b.keycap(str(i+1),at.x-30,at.y+120,23,active)
	b.mid(["山","火","日"][i],at.x+22,at.y+132,32,GOLD if active else PEARL)
	if active:
		b.needle(home+Vector2(0,-93),GOLD)

func draw() -> void:
	if m.state=="motif":
		b.foot(566.,.95)
		b.heading("辨认章纹","织机旁的三块织样")
		b.subtitle(m.tip if m.tip!="" else "她举起的织物上，是哪一种纹样？",735.,1.,33)
		for i in 3:
			swatch(i,Vector2(960+(i-1)*274,891))
		b.prompt("exit","Esc","离开",187,992,25)
		return
	var down: bool = m.grip!=""
	var hot: bool = m.inquiry.hot and down
	var missed: bool = m.inquiry.weave_x<.55
	var loom: Node3D = m.studio.shop.loom
	var at := b.project(loom.marker.global_position)
	var key := "左键" if m.grip=="mouse" else "E"
	b.foot(769.,.93)
	if not down:
		b.heading("补上最后一梭","缂丝要在色界处回梭")
		b.subtitle(m.tip if m.tip!="" else "看梭尖。两道金弧合成一圈时，松手。",895.,1.,32)
		b.prompt("hold","E","按住回梭",960,986,31,true)
		b.prompt("exit","Esc","返回",213,991,25)
		b.prompt("assist","G","辅助已开" if m.assist else "辅助已关",1674,991,25)
		if m.tip=="":
			b.fog(at+Vector2(0,-94),Vector2(159,68),.85)
			b.mid("色界",at.x,at.y-85,25,GOLD,HEI)
			b.line(at+Vector2.UP*71,at+Vector2.UP*46,GOLD)
	else:
		if hot:
			b.fog(at,Vector2(140,105),.20,GOLD)
			for dir in [-1.,1.]:
				b.gem(at+Vector2(dir*55.,0),6.,GOLD)
				b.rule(at.x+dir*60.,at.y,dir*48.,GOLD)
		b.speak("松手，收住红纬" if hot else ("越过色界，松手重来" if missed else "继续回梭，等金弧合拢"),key,-1.,964.,hot)
