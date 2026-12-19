extends StaticBody3D
## A single dressing frame. Y is up on the stand, and points out of the
## silk on the inclined roller. Nothing about its light belongs to a neighbour.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const Letter=preload("res://integration/embers/lettering.gd")
const Robe=preload("res://integration/embers/brocade/robe.gd")
const Fittings=preload("res://integration/embers/craft/fittings.gd")
const WOOD:=Color("4e2b20")
const EDGE:=Color("6e3921")
const INK:=Color("30211e")
const BRASS:=Color("b38c51")
const SILK:=Color("c09863")
const CORD:=Color("923c27")
const DATUM:=1.183
const TITLES:=["黄地十二章衮服","朱地十二章衮服","墨绿通袖夹衣","玉兔万寿女衣"]
const NOTES:=[
	"黄地衮服　两肩的金乌、玉兔象征日月，取其照临。",
	"朱地衮服　团龙旁的火章用朱纬分枝，取其光明。",
	"墨绿通袖　双龙沿襟相向。翻到背面，龙纹横贯两袖。",
	"玉兔万寿　对兔伏在寿字下。花枝不断，双兔相望，寄意长寿团圆。"]
const TIP:=["日月同辉","朱地织金","双龙通袖","双兔缠枝"]
var board:=Node3D.new()
var robe:=Robe.new()
var lamp:=SpotLight3D.new()
var touch:=Vector3.ZERO
var turn:=Vector3.ZERO
var home:=.0
var angle:=.0
var rise:=1.46
var tilt:=1.435

func build(tag:String,index:int,place:Vector4) -> void:
	name="Robeframe_"+Robe.NAMES[index]
	collision_layer=4
	collision_mask=0
	set_meta("witness",tag)
	position=Vector3(place.x,0,place.z)
	rotation.y=deg_to_rad(place.w)
	rise=place.y
	tilt=[1.425,1.461,1.401,1.45][index]
	board.name="ShoulderPole"
	add_child(board)
	board.position=Vector3.UP*rise
	board.rotation.x=tilt
	robe.style=index
	board.add_child(robe)
	touch=board.transform*Vector3(.0,.047,-.078)
	home=[-.073,.342,-.33,.117][index]
	angle=home
	_mount(index)
	lamp.name="RakingLight"
	lamp.light_color=[Color("ffe5c0"),Color("ffebd2"),Color("ffe6c9"),Color("fff1d5")][index]
	lamp.light_energy=.0
	lamp.spot_angle=41.5
	lamp.spot_angle_attenuation=1.05
	lamp.spot_range=2.19
	lamp.spot_attenuation=1.35
	lamp.light_volumetric_fog_energy=0.
	lamp.shadow_bias=.014
	lamp.shadow_normal_bias=.263
	board.add_child(lamp)
	illuminate(angle)

func illuminate(f:float) -> void:
	angle=f
	lamp.position=robe.lamp_position(f)
	lamp.look_at(board.to_global(robe.lamp_target(f)))
	robe.set_glance(f)

func _letter(holder:Node3D,words:String,p:Vector3,height:float,tint:Color) -> void:
	var script:=Label3D.new()
	script.name="Inscription"
	script.text=words
	script.font=Letter.SONG
	script.font_size=76
	script.line_spacing=-8
	script.pixel_size=height/76.
	script.modulate=tint
	script.outline_size=0
	script.position=p
	script.shaded=true
	script.alpha_cut=Label3D.ALPHA_CUT_OPAQUE_PREPASS
	script.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	script.visibility_range_end=9.3
	script.visibility_range_end_margin=2.
	holder.add_child(script)

func _mount(index:int) -> void:
	var cut:Vector4=Robe.CUTS[index]
	var top:=rise-sin(tilt)*cut.z+.054
	var bar_z:=cos(tilt)*cut.z-.036
	var rack:=Fittings.make(Fittings.RACK)
	rack.scale.y=top/2.10
	rack.position.z=bar_z
	add_child(rack)
	K.solid(self,Vector3(0,top*.5,bar_z+.056),Vector3(2.47,top+.058,.487))
	var beam:=F.new(self)
	var lathe:=K.new()
	var cord:=K.new()
	K.shadow(self,Vector3(0,.008,.0),Vector2(3.3,1.13))
	for side in [-1.,1.]:
		var x:float=side*DATUM
		K.shadow(self,Vector3(x,.009,bar_z),Vector2(.558,1.069))
		K.solid(self,Vector3(x,.057,bar_z),Vector3(.135,.114,.668))
		# Flat ties go over the rod, carrying the shoulders, not the hem.
		for dx in [.18,.5,cut.x-.17]:
			var tx:float=side*dx
			for n in 4:
				var a:float=tx+(n-1.5)*.004
				# Both legs of a loop end inside the sleeve lining. A short tail
				# at the former flat shoulder height would float above the cuff.
				var anchor_y:=top-.195-.114*absf(a)
				cord.cord([Vector3(a,anchor_y,bar_z+.096),Vector3(a,top-.032,bar_z-.034),
					Vector3(a,top+.012,bar_z-.031),Vector3(a,top+.035,bar_z),
					Vector3(a,top+.027,bar_z+.029),Vector3(a,top-.039,bar_z+.047),
					Vector3(a,anchor_y,bar_z+.117)],.0024,SILK,6)
	# A stretcher across the empty lower bay carries the sloped inscription.
	beam.box(F.HARDWOOD,Vector3(0,.419,bar_z),Vector3(2.369,.066,.053),WOOD)
	if index!=3:
		# This hanging tag is the physical handle for turning one robe.
		turn=Vector3(-1.167,rise-.222,.128)
		cord.cord([Vector3(-DATUM,top-.029,bar_z),Vector3(-1.144,top-.122,.089),turn+Vector3.UP*.098,Vector3(-1.196,top-.12,.089),Vector3(-DATUM,top-.029,bar_z)],.0037,CORD,7)
		beam.box(F.HARDWOOD,turn,Vector3(.092,.186,.018),EDGE)
		beam.box(F.LACQUER,turn+Vector3.BACK*.01,Vector3(.08,.173,.009),INK)
		for mark in [-1.,1.]:
			beam.box(F.BRASS,turn+Vector3(0,.088*mark,.009),Vector3(.085,.006,.009),BRASS)
		_letter(self,"翻\n面",turn+Vector3(0,0,.016),.049,Color("ffdda6"))
		lathe.oval(turn-Vector3.UP*.109,Vector3(.016,.022,.016),BRASS)
		for j in 9:
			var q:=turn+Vector3(cos(j*2.4)*.007,-.131,sin(j*2.4)*.008)
			cord.cord([q,q-Vector3.UP*.026,q+Vector3(cos(j)*.013,-.103+.01*cos(j*2.),.014*sin(j))],.0035,CORD,6)
	var y:=.55 if index<2 else .67
	var plaque:=K.pivot(self,"PatternBook",Vector3(0.,y,.214))
	plaque.rotation.x=-.64
	beam.beam(F.HARDWOOD,Vector3(0,.417,bar_z+.008),Vector3(0,y,.194),.073,.067,WOOD)
	var label:=F.new(plaque)
	label.box(F.HARDWOOD,Vector3.ZERO,Vector3(.76,.153,.036),WOOD)
	label.box(F.LACQUER,Vector3(0,0,.019),Vector3(.729,.139,.006),Color("342823"))
	for side in [-1.,1.]:
		label.box(F.BRASS,Vector3(side*.372,0,.011),Vector3(.012,.142,.021),BRASS)
	_letter(plaque,TITLES[index],Vector3(0,.022,.024),.054,Color("ffe0aa"))
	_letter(plaque,TIP[index]+"　·　创作复原",Vector3(0,-.04,.024),.026,Color("d8b78c"))
	label.flush()
	beam.flush()
	if index!=3: lathe.attach(self,"BrassPegs",K.finish(.028,.58))
	cord.attach(self,"ShoulderTies",K.finish(.013))

func local_hit(camera:Camera3D,pos:Vector2) -> Vector3:
	var origin:=board.to_local(camera.project_ray_origin(pos))
	var ray:=board.global_basis.inverse()*camera.project_ray_normal(pos)
	if ray.y>-.02: return Vector3.INF
	var at:=origin+ray*((.168-origin.y)/ray.y)
	var shell:=lerpf(.179,.124,smoothstep(.13,.57,absf(at.x)))
	return origin+ray*((shell-origin.y)/ray.y)

func turns_at(camera:Camera3D,pos:Vector2) -> bool:
	if robe.style==3: return false
	var origin:=to_local(camera.project_ray_origin(pos))
	var ray:=global_basis.inverse()*camera.project_ray_normal(pos)
	if ray.z>-.032: return false
	var p:=origin+ray*((turn.z-origin.z)/ray.z)
	return absf(p.x-turn.x)<.124 and absf(p.y-turn.y)<.191
