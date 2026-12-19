extends RefCounted
## The event itself is the acquisition. Remember only whether its thread
## has already been shown and which piece it has been worked back into.
const FIRE=preload("res://integration/embers/brocade/fire.svg")
const GILT=preload("res://integration/embers/brocade/token.gdshader")
const SKY=preload("res://integration/embers/brocade/sun_moon.png")
const CLOUD=preload("res://integration/embers/brocade/wind.png")
const HARES=preload("res://integration/embers/brocade/pair.png")
const EVENTS:=["weave","pat","moon","sun","wind","tea"]
const PLATES:={"weave":FIRE,"pat":FIRE,"moon":SKY,"sun":SKY,"wind":CLOUD,"tea":HARES}
const DURATION:=2.26
var m:Node3D
var loose:=TextureRect.new()
var shine:=ShaderMaterial.new()
var which:=""
var age:=0.
var alpha:=0.
var site:=Vector2.ZERO
var at_left:=false
var sewn:={}
var returned:=""
var sheen:=.0
var glint:=.0
var marks:=PackedStringArray()
var summary:=""

func mount(host:Node3D) -> void:
	m=host
	loose.name="LooseSilk"
	loose.mouse_filter=Control.MOUSE_FILTER_IGNORE
	loose.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	loose.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	loose.hide()
	shine.shader=GILT
	shine.set_shader_parameter("flax",preload("res://integration/embers/kesi/kesi_dye.png"))
	loose.material=shine
	m.hud.add_child(loose)
	reset()

func reset() -> void:
	alpha=.0
	glint=.0
	marks=m.ledger.emblems()
	summary=""
	which=""
	age=.0
	loose.hide()
	sewn.clear()
	returned=""
	sheen=.0

func owns(k:String) -> bool:
	if k=="weave": return m.ledger.data.woven
	if k=="wind": return m.ledger.known("wind") or m.ledger.known("shield") or m.ledger.known("covered")
	return m.ledger.known(k)

func _store(k:String) -> void:
	m.ledger.data.silk.append(k)
	m.ledger.save()

func _pick() -> String:
	for k in EVENTS:
		if k in m.ledger.data.silk or not owns(k): continue
		if m.state=="thread" and (k!="weave" or m.studio.shop.loom.return_age<1.03): continue
		if m.state=="day" and m.ledger.data.n==5 and m.line!="": continue
		return k
	return ""

func tick(dt:float) -> void:
	glint=maxf(.0,glint-dt)
	# A count is a consequence of seeing a motif, never of closing a menu.
	# Keep the text by the cloth and show the updated total after a sweep.
	if m.state=="brocade" or m.state=="thread" and m.studio.shop.loom.return_age>1.02:
		var now:PackedStringArray=m.ledger.emblems()
		if marks!=now:
			var seen:=PackedStringArray()
			for name_ in now:
				if name_ not in marks: seen.append(name_)
			if not seen.is_empty():
				glint=2.87
				summary="、".join(seen)
			marks=now
	sheen=maxf(.0,sheen-dt)
	var calm:bool=m.state in ["thread","brocade"] or (m.state=="day" and m.day.time<112. and m.day_age>3.92 and not m.day.frozen)
	if not calm or (m.state=="thread" and which!="" and which!="weave"):
		loose.hide()
		alpha=.0
		if which!="": which=""
		return
	if which=="":
		which=_pick()
		if which=="": return
		_store(which)
		at_left=m.state=="brocade" and m.studio.silk.u>.32
		age=0.
		loose.texture=PLATES[which]
		shine.set_shader_parameter("design",EVENTS.find(which))
		m.cue(&"spun",.237)
	age+=dt
	if age>DURATION:
		alpha=.0
		loose.hide()
		which=""
		return
	var f:=age/DURATION
	alpha=smoothstep(.0,.094,f)*(1.-smoothstep(.795,1.,f))
	var still:bool=m.hud.reduce
	var floating:=.0 if still else 1.-smoothstep(.0,.232,f)
	var tuck:=.0 if still else smoothstep(.706,1.,f)
	site=Vector2(1538.-83.*floating+91.*tuck,344.+75.*floating-79.*tuck)
	if m.state=="thread":
		site=Vector2(1658.-167.*floating+44.*tuck,536.+73.*floating-89.*tuck)
	if m.state=="brocade":
		site+=Vector2(135.,.0)
		if at_left: site.x=265.+32.*floating-106.*tuck
	var side:=.0 if still else .053*sin(f*PI)
	loose.rotation=side
	loose.visible=m.modal=="" and not m.minimal
	var size:float=139.*(1.-.23*floating-.66*tuck)*m.hud.zoom
	loose.size=Vector2(size,size)
	loose.pivot_offset=loose.size*.5
	loose.position=m.hud.origin+m.hud.zoom*site-loose.size*.5
	shine.set_shader_parameter("phase",f)
	shine.set_shader_parameter("strength",alpha)
	shine.set_shader_parameter("still",still)

func display_progress(b:Control) -> void:
	if m.minimal: return
	var sz:=29 if b.large else 25
	if m.state=="thread" and which=="weave" and loose.visible:
		var text:String=m.ledger.tally()
		b.mid("火章",site.x,site.y+108.,sz+2,Color(b.GLOW,alpha))
		b.luminous(text,Vector2(site.x-b.width(text,sz,b.HEI)*.5,site.y+151.),sz,Color(b.PEARL,alpha),b.HEI)
	elif m.state=="brocade" and m.studio.silk.fabric.style<2:
		var showing:bool=glint>.0 and summary!=""
		var first:=1.-smoothstep(3.5,4.16,m.age)
		var opacity:=maxf(first,smoothstep(.0,.56,glint))*smoothstep(.31,.66,m.age)
		if opacity<=.0: return
		var t:String=m.ledger.tally()
		if showing: t="照见 "+summary+"　　"+t
		var font_size:=sz+3
		b.luminous(t,Vector2(960.-b.width(t,font_size,b.HEI)*.5,82.),font_size,Color(b.PEARL,opacity),b.HEI)

func draw(b:Control) -> void:
	display_progress(b)
	if which=="" or not loose.visible: return
	var f:=age/DURATION
	if b.reduce or f>.64: return
	# One loose silk strand, drawn into the motif rather than a badge.
	var silk:=PackedVector2Array()
	var start:=smoothstep(.0,.54,f)
	var end:=smoothstep(.22,.64,f)
	if end>=start: return
	for i in 36:
		var t:=lerpf(end,start,float(i)/35.)
		var x:=(1.-t)*(-121. if not at_left else 121.)
		silk.append(site+Vector2(x,(1.-t)*(95.+29.*sin(t*TAU+f*4.))))
	b.draw_polyline(silk,Color(b.GLOW,alpha*.81),1.64,true)

# Progress is evaluated in the cloth shader. The moment the light crosses
# the right warp the stitch is secure, even if we step away during the glint.
func sew(k:String,garment:String,lit:bool) -> float:
	if k=="": return 1.
	var thread:=garment+"/"+k
	var given:bool=owns(k)
	if thread not in m.ledger.data.silk:
		if not given or not lit: return -.5 if given else -1.
		sewn[thread]=m.clock
		returned=k
		sheen=1.785
		_store(thread)
		if k not in ["sun","moon"]: m.cue(&"weft",.36)
		m.cue(&"string",.19)
	if m.hud.reduce or not sewn.has(thread): return 1.
	var t:float=(m.clock-sewn[thread])/1.216
	if t>=1.: sewn.erase(thread)
	return clampf(t,.0,1.)
