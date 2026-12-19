extends "res://integration/embers/ui/view.gd"
## Survey engraved in metres. Draw only ink, never a second world or camera.
const Map=preload("res://integration/embers/ui/leaves.gd")
const C:=Vector2(1759.,159.)
const R:=106.
const SCALE:=3.78
const DIR:=["北","东","南","西"]
const BRONZE:=Color("ceb988")
const INLAY:=Color("94c1b8")
const WAY:=Color("ffe09a")
const CHAR:=Color("121b1c")
const FLARE:=Color("ff6340")
const LIMIT:=R-3.
var enabled:=true
var weight:=.0
var origin:=Vector2.ZERO
var here:=Vector2.ZERO
var destination:=Vector2.INF
var modern:=false
var heat:=Vector2.INF
var clock:=.0

const SETTINGS:="user://tianyi-view.cfg"
func restore_setting() -> void:
	if not d.writable or not FileAccess.file_exists(SETTINGS): return
	var cfg:=ConfigFile.new()
	if cfg.load(SETTINGS)==OK: enabled=bool(cfg.get_value("display","compass",true))

func toggle() -> void:
	enabled=not enabled
	if not enabled: weight=.0
	if d.writable:
		var cfg:=ConfigFile.new()
		if FileAccess.file_exists(SETTINGS): cfg.load(SETTINGS)
		cfg.set_value("display","compass",enabled)
		cfg.save(SETTINGS)

func tick(dt:float) -> void:
	var show:bool=enabled and not m.minimal and m.modal=="" and m.state in ["day","bearing","after"]
	if show and m.state=="day":
		show=not (m.day.frozen or m.day.backward or m.day.key!="" or m.day.follow_gust)
		show=show and m.day_age>.87 and m.day.pat<.855
	if m.stitches.alpha>.01: show=false
	if show: clock+=dt
	var wanted:=1. if show else .0
	weight=wanted if b.reduce else move_toward(weight,wanted,dt*(2.6 if show else 6.4))

func _pin(v:Vector3) -> Vector2:
	return origin+Vector2(v.x,v.z)*SCALE

func _tint(col:Color,alpha:float) -> Color:
	return Color(col,weight*alpha)

func _span(a:Vector2,z:Vector2,col:Color,w:float) -> void:
	if a.distance_squared_to(C)>LIMIT*LIMIT or z.distance_squared_to(C)>LIMIT*LIMIT:
		var axis:Vector2=(z-a).normalized()
		var length:float=a.distance_to(z)
		var centre:float=(C-a).dot(axis)
		var sq:float=LIMIT*LIMIT-(a-C).length_squared()+centre*centre
		if sq<=.0: return
		var span:=sqrt(sq)
		var start:=maxf(.0,centre-span)
		var finish:=minf(length,centre+span)
		if finish<=start: return
		z=a+axis*finish
		a+=axis*start
	b.line(a,z,col,w)

func _engraving() -> void:
	# The two painted surveys use the same metre registration as the Tab map.
	# Clip the paper to the inside of the brass ring, never the player or route.
	var centre:Vector2=(C-origin)/SCALE
	var far:=not Map.YARD.grow(1.).has_point(centre) or not Map.YARD.grow(1.5).has_point((here-origin)/SCALE)
	var paper:Texture2D=Map.VALLEY if far else Map.COURT
	var dim:Vector2=Map.OUTER_SIZE if far else Map.INNER_SIZE
	var anchor:Vector2=Map.OUTER_CENTRE if far else Map.INNER_CENTRE
	var points:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for i in 80:
		var point:=C+Vector2.RIGHT.rotated(i*TAU/80.)*(R-3.)
		points.append(point)
		uv.append(anchor+(point-origin)/(dim*SCALE))
	b.draw_polygon(points,PackedColorArray([_tint(Color(.84,.86,.82),.95)]),uv,paper)

func _rim() -> void:
	b.draw_circle(C,R+2.,_tint(CHAR,.55),true,-1.,true)
	b.draw_arc(C,R+1.,0.,TAU,112,_tint(BRONZE,.57),1.28,true)
	for i in 4:
		var a:=i*PI*.5-PI*.5
		var side:=Vector2.RIGHT.rotated(a)
		b.draw_arc(C,R-2.,a+.109,a+PI*.5-.109,32,_tint(BRONZE,.69),1.05,true)
		for j in range(-2,3):
			var direction:=side.rotated(j*PI/36.)
			b.line(C+direction*(R-6. if j==0 else R-2.),C+direction*(R+5. if j==0 else R+1.),_tint(GOLD,.81 if j==0 else .51),1.39)
		var q:=C+side*(R+18.)
		var col:=GLOW if i==0 else PEARL
		var sz:=24 if b.large else 21
		b.luminous(DIR[i],q+Vector2(-.5,.34)*float(sz),sz,_tint(col,.98))

func _needle() -> void:
	var heading:Vector2=Map.north_arrow(m.orbit.yaw)
	var wing:=heading.orthogonal()
	var nose:=here+heading*11.5
	var tip:=here-heading*2.6
	var left:=here-heading*6.3-wing*6.62
	var right:=here-heading*6.3+wing*6.62
	b.draw_circle(here,9.74,_tint(CHAR,.68),true,-1.,true)
	b.draw_colored_polygon(PackedVector2Array([nose,left,tip]),_tint(PEARL,1.))
	b.draw_colored_polygon(PackedVector2Array([nose,right,tip]),_tint(Color("a2efe1"),1.))
	b.stroke([left,nose,right,tip,left],_tint(CHAR,.96),1.)

func draw() -> void:
	if weight<.003 or not enabled or m.minimal or m.modal!="": return
	if m.state in ["history","title","truth","siege","restore","letgo","unwind","rewind","collapse","today","end"]: return
	var p:Vector3=m.to_local(m.player.global_position)
	var xz:=Vector2(p.x,p.z)
	var centre:=Map.YARD.get_center()
	var rel:=xz-centre
	# Pan only at the edge. The compass never rotates or changes scale.
	if not Map.YARD.grow(1.5).has_point(xz): centre=xz
	else: centre+=rel-rel.limit_length(21.4)
	origin=C-centre*SCALE
	here=origin+xz*SCALE
	modern=m.state in ["today","protect","after"]
	destination=Vector2.INF
	heat=Vector2.INF
	var k:String=b.field.goal()
	if k!="" and m.inquiry.spots.has(k) and m.inquiry.can_track(k):
		destination=_pin(b.field.SOUTH_SKY if k=="vista" and p.z>6.7 else m.inquiry.spots[k])
		destination=C+(destination-C).limit_length(95.)
	if m.state=="day" and not m.day.backward:
		if d.data.n==3 and m.studio.siege.strength>.24 and m.day.impact_blocked:
			heat=origin+Map.GATES[0]*SCALE
		elif d.data.n<=2 and m.day.time>125.33:
			heat=_pin(m.studio.rafter.END if m.day.impact_blocked else m.studio.Offering.DRAPE)
		elif not m.day.impact_blocked and not m.day.hooded and m.day.time>123.39:
			heat=_pin(m.studio.West.WINDOW)
	_rim()
	_engraving()
	var pulse:=.5 if b.reduce else .5+.5*sin(clock*3.3)
	if destination.is_finite():
		if m.route.dest==k and m.route.trail.size()>1:
			for i in range(1,m.route.trail.size()):
				var a:Vector2=origin+m.route.trail[i-1]*SCALE
				var z:Vector2=origin+m.route.trail[i]*SCALE
				_span(a,z,_tint(WAY,.47),1.3)
		var v:=destination
		if v.distance_to(here)<11.5:
			# Inside the last few steps, keep the needle and the waymark distinct.
			b.draw_circle(v,13.2+1.8*pulse,_tint(WAY,.84),false,1.84,true)
		else:
			b.draw_circle(v,6.7,_tint(CHAR,.81),true,-1.,true)
			b.draw_circle(v,7.2+1.6*pulse,_tint(WAY,.69),false,1.44,true)
			b.gem(v,5.76,_tint(WAY,.99),.78)
	if heat.distance_to(C)<97.:
		b.draw_circle(heat,7.+6.6*pulse,_tint(FLARE,.66-.35*pulse),false,1.94,true)
		b.draw_circle(heat,3.84,_tint(FLARE,.97),true,-1.,true)
	_needle()
