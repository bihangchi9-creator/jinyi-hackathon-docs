extends Node3D
## Life-size studies. +Y points out of the silk and -Z towards the collar.
## The raking light and the viewer both stay in the weaving room.
const SILK:=preload("res://integration/embers/brocade/silk.gdshader")
const WEAVE:=preload("res://integration/embers/brocade/brocade.png")
const INLAY:=preload("res://integration/embers/brocade/sun_moon.png")
const EMBLEM:=preload("res://integration/embers/brocade/fire.svg")
const COILS:=preload("res://integration/embers/brocade/tuanlong.png")
const MARKS:=preload("res://integration/embers/brocade/seal.png")
const SAFFRON:=preload("res://integration/embers/brocade/saffron.png")
const RED:=preload("res://integration/embers/brocade/vermilion.png")
const DESCENDING:=preload("res://integration/embers/brocade/jianglong.png")
const FULL_FACE:=preload("res://integration/embers/brocade/panlong.png")
const FLOWERS:=preload("res://integration/embers/brocade/tongxiu.png")
const CLOUD:=preload("res://integration/embers/brocade/wind.png")
const COMPANIONS:=preload("res://integration/embers/brocade/pair.png")
const PEONY:=preload("res://integration/embers/brocade/blossom.png")
const CUTS=preload("res://integration/embers/brocade/pattern.gd").CUTS
const STUDIES:=[preload("res://integration/embers/brocade/spread.res"),
	preload("res://integration/embers/brocade/crimson.res"),
	preload("res://integration/embers/brocade/pine.res"),
	preload("res://integration/embers/brocade/rabbit.res")]
const BACK:=preload("res://integration/embers/brocade/pine_back.res")
const NAMES:=["gold","red","jade","bunny"]
const TITLES:=["日月同辉","朱地十二章","墨绿通袖","玉兔万寿"]
const TAGS:=["robe","robe_red","robe_jade","robe_bunny"]
var piece:=MeshInstance3D.new()
var fabric:=ShaderMaterial.new()
var style:=0
var back:=false

func _ready() -> void:
	fabric.shader=SILK
	fabric.set_shader_parameter("weave",WEAVE)
	fabric.set_shader_parameter("inlay",INLAY)
	fabric.set_shader_parameter("emblem",EMBLEM)
	fabric.set_shader_parameter("coils",COILS)
	fabric.set_shader_parameter("signs",MARKS)
	fabric.set_shader_parameter("flowers",FLOWERS)
	fabric.set_shader_parameter("companions",COMPANIONS)
	fabric.set_shader_parameter("breeze",CLOUD)
	piece.name=&"WeftAndBinding"
	piece.material_override=fabric
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	piece.lod_bias=2.13
	piece.extra_cull_margin=.142
	add_child(piece)
	study(style,false)

func study(index:int,flip:bool) -> void:
	style=index
	back=flip
	piece.mesh=BACK if flip and index==2 else STUDIES[index]
	fabric.set_shader_parameter("style",index)
	fabric.set_shader_parameter("verso",flip)
	fabric.set_shader_parameter("field",[SAFFRON,RED,PEONY,PEONY][index])
	fabric.set_shader_parameter("descent",FULL_FACE if flip else DESCENDING)
	fabric.set_shader_parameter("cut",CUTS[index])

func set_glance(value:float) -> void:
	fabric.set_shader_parameter("glance",clampf(value,-1.,1.))

## All stops are on the actual cut. Follow the warp from the breast
## roundel to the fire and the shoulder, then along to the far sleeve.
func point(value:float) -> Vector3:
	var u:=absf(value)
	var side:=signf(value)
	var c:Vector4=CUTS[style]
	var centre:=Vector3(0.,.023,lerpf(c.z,c.w,.305 if not back else .107))
	var flame:=Vector3(.239*side,.029,lerpf(c.z,c.w,.492))
	var shoulder:=Vector3(.149*side,.024,c.z+.055)
	if back: shoulder=Vector3(.647*side*c.x/1.106,.02,c.z+.081)
	var end:=Vector3(.332*side*c.x/1.106,.029,c.z+.069)
	if back: end=Vector3(.93*side,.019,c.z+.214)
	if style==2:
		centre=Vector3(0.,.027,-.139)
		flame=Vector3((.127 if not back else .092)*side,.023,-.137)
		shoulder=Vector3(.729*side,.024,-.305)
		end=Vector3(.973*side,.016,-.228)
	elif style==3:
		centre=Vector3(0.,.028,-.203)
		flame=Vector3(.056*side,.026,.012)
		shoulder=Vector3(.479*side,.034,-.147)
		end=Vector3(.907*side,.027,-.185)
	var anchor:=centre.lerp(flame,smoothstep(.032,.351,u))
	anchor=anchor.lerp(shoulder,smoothstep(.464,.707,u))
	var q:=anchor.lerp(end,smoothstep(.818,.984,u))
	var reach:=smoothstep(.18,c.x,absf(q.x))
	q.z+=.046*smoothstep(.067,.37,absf(q.x))+.155*reach
	q.x*=1.-.078*reach
	q.y+=lerpf(.166,.089,absf(value))+.017*reach
	return q

func lamp_position(value:float) -> Vector3:
	var u:=clampf(value,-1.,1.)
	return Vector3(1.1*u-.129,.765,-.688+.76*absf(u))

func lamp_target(value:float) -> Vector3:
	return point(value).lerp(Vector3(.51*value,.151,-.209-.143*absf(value)),.233)
