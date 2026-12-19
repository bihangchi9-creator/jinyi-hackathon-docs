extends Node3D
## One timber, visible up among the painted coffers before the first crack.
## Material, hanging splinters, local illumination and sparks share its frame.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const Palette=preload("res://world/materials/palette.gd")
const FIRE=preload("res://world/sky/cinders.gdshader")
const Iron=Color("694832")
const GREEN=Color("3f5548")
const Wood=Color("331b13")
var iron:=ShaderMaterial.new()
var glow:=ShaderMaterial.new()
var sheaves:Array[ShaderMaterial]=[]
var shower:=ShaderMaterial.new()
var incandescent:Node3D
var cast:OmniLight3D
var underside:OmniLight3D
var strip:MeshInstance3D

# A split ends in long fibres that tear with the grain. Steel straps
# sit over the four bevels, with the short broken tenons beyond them.
func _timber(k:K) -> void:
	var face:=[Vector2(-.209,-.191),Vector2(.209,-.191),Vector2(.226,-.174),
		Vector2(.226,.174),Vector2(.209,.191),Vector2(-.209,.191),Vector2(-.226,.174),Vector2(-.226,-.174)]
	for i in face.size():
		var a:Vector2=face[i]
		var b:Vector2=face[(i+1)%face.size()]
		var v:=Vector3(.0,a.x,a.y)
		var w:=Vector3(.0,b.x,b.y)
		k.quad(v-Vector3.RIGHT*3.603,w-Vector3.RIGHT*3.603,w+Vector3.RIGHT*3.603,v+Vector3.RIGHT*3.603,Wood)
	for side in [-1.,1.]:
		# End grain and an irregular, tapering mortise remnant.
		k.box(Vector3(side*3.59,0,0),Vector3(.036,.417,.348),Wood)
		k.box(Vector3(side*3.656,-.015,.0),Vector3(.169,.232,.14),Wood)
		for j in 19:
			var y:=.19*sin(j*6.688+side)
			var z:=.144*cos(j*1.69)
			var reach:=.098+.136*absf(sin(1.63*j))
			var a:=Vector3(3.575*side,y,z)
			var h:=.014+.028*absf(cos(j*1.503))
			k.rod(a,a+Vector3(reach*side,.027*sin(j),.018*cos(j)),h,.002,Wood,5)

func make() -> void:
	var g:=F.new(self)
	var k:=K.new()
	_timber(k)
	for x in [-3.39,-2.44,-1.04,.953,2.56,3.39]:
		g.box(F.BRASS,Vector3(x,0,0),Vector3(.089,.462,.393),Iron)
		for dx in [-.038,.038]:
			g.box(F.BRASS,Vector3(x+dx,0.,0.),Vector3(.009,.469,.402),Color("8c623e"))
		for sign_z in [-1.,1.]:
			for h in [-.128,.0,.128]:
				g.rod(F.BRASS,Vector3(x,h,.195*sign_z),Vector3(x,h,.215*sign_z),.018,.013,Color("925d34"),9)
			g.rod(F.BRASS,Vector3(x,-.232,.118*sign_z),Vector3(x,-.244,.118*sign_z),.015,.011,Color("ab7042"),9)
	for side in [-1.,1.]:
		g.box(F.LACQUER,Vector3(side*3.144,.0,.0),Vector3(.84,.454,.386),Color("4d241b"))
		for z in [-.197,.197]:
			g.box(F.POLYCHROME,Vector3(side*3.133,.0,z),Vector3(.631,.337,.018),GREEN)
			g.box(F.BRASS,Vector3(side*3.13,.0,z*1.047),Vector3(.191,.191,.021),Iron,Basis(Vector3.BACK,.785))
	g.flush()
	iron.shader=preload("res://integration/embers/jiashen/charred.gdshader")
	iron.set_shader_parameter("grain",Palette.noise_texture())
	k.attach(self,"Cedar",iron)
	incandescent=K.pivot(self,"Burning")
	var rng:=RandomNumberGenerator.new()
	rng.seed=2851
	var coal:=K.new()
	var flakes:=K.new()
	var points:=K.new()
	for i in 67:
		var x:=rng.randf_range(-3.58,3.58)
		var side:float=1. if i%3!=0 else -1.
		var p:=Vector3(x,side*.216,rng.randf_range(-.142,.162))
		var axis:=Basis(Vector3.FORWARD,rng.randf_range(-.32,.32))*Basis(Vector3.UP,rng.randf_range(-.23,.23))
		var line:=rng.randf_range(.084,.416)
		coal.box(p,Vector3(line,.031,.033),Wood.darkened(rng.randf()*.71),axis)
		flakes.box(p+Vector3(.0,.017*side,.017),Vector3(line*.76,.015,.021),Color("cb4416"),axis)
		for j in 2:
			var start:=p+Vector3(rng.randf_range(-.047,.047),-.031,.0)
			points.rod(start,start+Vector3(.008,-rng.randf_range(.016,.074),.003),.007,.003,Color(rng.randf(),rng.randf(),rng.randf()),3,false)
	coal.attach(incandescent,"Charcoal",K.finish(.07))
	glow=K.finish(1.83)
	flakes.attach(incandescent,"Fissures",glow)
	shower.shader=preload("res://integration/embers/jiashen/falling.gdshader")
	strip=points.attach(incandescent,"Spindrift",shower)
	strip.extra_cull_margin=8.
	strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 28:
		var material:=ShaderMaterial.new()
		material.shader=FIRE
		material.set_shader_parameter("weather",Palette.noise_texture())
		material.set_shader_parameter("phase",rng.randf_range(.1,9.71))
		var haze:=i%4==0
		material.set_shader_parameter("smoke",haze)
		material.set_shader_parameter("drape",i%3!=1 and not haze)
		var h:=2.94 if haze else rng.randf_range(.558,1.67)
		var size:=Vector2(2.72 if haze else rng.randf_range(.4,1.36),h)
		var pane:=QuadMesh.new()
		pane.size=size
		pane.material=material
		material.set_shader_parameter("base_offset",h*.5)
		var sheet:=MeshInstance3D.new()
		sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sheet.mesh=pane
		incandescent.add_child(sheet)
		var x:=rng.randf_range(-3.2,3.2) if i<19 else rng.randf_range(-.34,2.)
		var bottom:bool=(i%3==0 or i>20) and not haze
		sheet.position=Vector3(x,(-.301 if bottom else .163)+h*.5,.17 if bottom else -.072)
		sheet.extra_cull_margin=2.84
		sheaves.append(material)
	cast=OmniLight3D.new()
	cast.position=Vector3(-1.,.51,.26)
	cast.light_color=Color("ff853b")
	cast.omni_range=5.51
	cast.light_volumetric_fog_energy=.84
	incandescent.add_child(cast)
	underside=OmniLight3D.new()
	incandescent.add_child(underside)
	underside.light_color=Color("ffad56")
	underside.omni_range=3.32
	underside.position=Vector3(.41,-.49,.43)
	underside.light_volumetric_fog_energy=.26
	incandescent.hide()

func light(t:float,power:float) -> void:
	incandescent.visible=power>.001
	iron.set_shader_parameter("glow",power)
	if not incandescent.visible: return
	iron.set_shader_parameter("clock",t)
	shower.set_shader_parameter("clock",t)
	shower.set_shader_parameter("heat",power)
	var flutter:=1.+.19*sin(t*7.09)+.179*cos(t*12.5)
	glow.set_shader_parameter("glow",2.26*power*flutter)
	cast.light_energy=power*(4.4+flutter)
	underside.light_energy=power*(1.21+.88*flutter)
	for i in sheaves.size():
		var heat:=power*(.875+.114*sin(i*8.329+t*4.1))
		sheaves[i].set_shader_parameter("burn",heat)
		sheaves[i].set_shader_parameter("clock",t*.91)
		sheaves[i].set_shader_parameter("height_factor",.18+.82*heat)
