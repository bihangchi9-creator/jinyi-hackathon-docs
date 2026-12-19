extends Node3D
## A trace is cast from the original furniture and articulated poses. These
## surfaces never supply a body, a route, a photo, or evidence of a find.
const K=preload("res://world/architecture/study.gd")
const SHADE=preload("res://integration/embers/grounds/threadlight.gdshader")
const LINES:={
	"echo_lamp":"我记得这盏灯。端走时，瓷足还有点烫。",
	"echo_hand":"我曾经以为，她一抬手，火就着了。其实她的袖子也烧坏了。",
	"echo_screen":"这面窗朝北。那天的风，把一粒火星送到了这里。",
	"echo_loom":"少一梭的地方，我记得。到色界，要把红线折回来。"}
const AFTER:={
	"echo_lamp":"那只移开的灯盏，我还记得它有多重。",
	"echo_hand":"以后再有人问起，我会说，她在救火。",
	"echo_screen":"北风绕过柱础。这里，曾经有一扇窗。",
	"echo_loom":"那一梭接上了。红线又走回了布里。"}
const SOUNDS:={"echo_lamp":&"lamp","echo_hand":&"silk_long","echo_screen":&"hinge","echo_loom":&"shuttle"}
const COLOUR:={"echo_lamp":"429e9c","echo_hand":"de5b38","echo_screen":"bb8650","echo_loom":"52888d"}
const HEIGHT:={"echo_lamp":1.47,"echo_hand":1.91,"echo_screen":3.62,"echo_loom":2.03}
var m:Node3D
var world:Node3D
var loci:={}
var forms:={}
var shades:={}
var rising:={}
var lit:=false
var pulse:=""
var linger:=0.
var warm:=OmniLight3D.new()
var prepared:=false

func build(host:Node3D,stage:Node3D) -> void:
	m=host
	world=stage
	loci={
		"echo_lamp":stage.LAMP,
		"echo_hand":Vector3(-3.216,1.21,-.392),
		"echo_screen":stage.West.WINDOW,
		"echo_loom":stage.LOOM+Vector3.UP*.94}
	add_child(warm)
	warm.position=stage.LAMP+Vector3.UP*.15
	warm.light_color=Color("ffa546")
	warm.light_specular=.44
	warm.omni_range=2.29
	warm.light_energy=0.
	hide()

func _form(key:String) -> void:
	var mat:=ShaderMaterial.new()
	mat.shader=SHADE
	mat.set_shader_parameter("dye",Color(COLOUR[key]))
	mat.set_shader_parameter("span",HEIGHT[key])
	mat.set_shader_parameter("floor_y",global_position.y+(-3.162 if key=="echo_loom" else .0))
	forms[key]=K.pivot(self,key)
	shades[key]=mat
	rising[key]=.0

func _copy(source:Node3D,key:String,root:=true) -> void:
	if (not source.visible and not root) or source.name in ["FootShadow","Collision","Aim","Sound"]: return
	if source is MeshInstance3D and source.mesh and not source.mesh is QuadMesh and not source.mesh is PlaneMesh:
		var cast:=MeshInstance3D.new()
		cast.mesh=source.mesh
		cast.material_override=shades[key]
		cast.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		forms[key].add_child(cast)
		cast.global_transform=source.global_transform
	for child in source.get_children():
		if child is Node3D: _copy(child,key,false)

func _cloth() -> void:
	# The cloth is driven by the original two finger anchor points. Give
	# the hanging end the ripples of a swatch held unevenly at the top.
	var cloth:=K.new()
	for j in 31:
		for i in 23:
			var u:=i/22.
			var v:=j/30.
			var point:Vector3=world.panel.dominant.lerp(world.panel.other,u)
			point+=Vector3(.023*sin(v*4.3),-.864*v+.081*v*u,.031*cos(u*23.)+.164*v)*v
			cloth.point(point,Vector3.BACK,Color.WHITE,Vector2(u,v))
			if j*i>0:
				var k:=cloth.verts.size()-1
				cloth.indices(k-1,k,k-23,k-24)
	# Normals matter on the stitched selvedge but the plane is double sided.
	var piece:=cloth.attach(forms.echo_hand,"HalfLength",shades.echo_hand)
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func prepare() -> void:
	if prepared: return
	prepared=true
	for k in loci: _form(k)
	world.offering.sample(0.,0.,false,false,0.)
	_copy(world.offering.desk,"echo_lamp")
	_copy(world.offering.lamp,"echo_lamp")
	_copy(world.shop.loom,"echo_loom")
	for mesh in world.west.screen_parts: _copy(mesh,"echo_screen")
	world._people("gesture",.468,0.,0.)
	_copy(world.woman,"echo_hand")
	_cloth()

func enter() -> void:
	prepare()
	visible=true
	pulse=""
	linger=0.
	lit=false
	for key in rising: rising[key]=0.

func recall(key:String) -> void:
	if key not in LINES: return
	pulse=key
	linger=6.18
	if m.ledger.data.modern<3: m.ledger.data.keepsake=key
	m.ledger.visit(key)
	m.ledger.note("遗址　"+LINES[key])
	m.ledger.save()
	m.sound(SOUNDS[key],m.to_global(loci[key]),.58)
	m.say(LINES[key],4.9)

func unveil() -> void:
	lit=not lit
	m.cue(&"string" if lit else &"weft",.28)
	m.tell("循着旧日的位置，走近听一听。" if lit else "今日　·　石阶还在原处。",2.7)

func tick(enabled:bool,dt:float) -> void:
	visible=enabled
	if not visible or not prepared: return
	if linger>0.:
		linger-=dt
		if linger<=0.: pulse=""
	var p:Vector3=m.to_local(m.player.global_position)
	for key in loci:
		var distance:=Vector2(p.x-loci[key].x,p.z-loci[key].z).length()
		var requested:float=1.-smoothstep(2.34,4.41,distance)
		if key==pulse or lit: requested=1.
		if distance<.28: requested*=smoothstep(.04,.28,distance)
		var level:=move_toward(float(rising[key]),requested,dt*(.72 if requested>rising[key] else 1.08))
		rising[key]=level
		forms[key].visible=level>.037
		if forms[key].visible:
			shades[key].set_shader_parameter("weight",level)
			shades[key].set_shader_parameter("clock",m.clock)
	warm.light_energy=rising.echo_lamp*(.71+.029*sin(m.clock*33.1))
