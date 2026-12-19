extends Node3D
## The red cloth, flying splinter, bowl and pieces are sampled on a common
## timeline. Taking the lamp away removes only the reservoir and its products.
const K = preload("res://world/architecture/study.gd")
const F = preload("res://world/architecture/fabric.gd")
const Fire = preload("res://integration/embers/hearth.gd")
const ORIGIN := Vector3(2.91,.96,.32)
const DRAPE := Vector3(-4.43,0,-1.22)
const Kiln = preload("res://integration/embers/kiln.gd")
var kiln := Kiln.new()
const BRONZE := Color("d1a257")
var lamp: Node3D
var contact: Node3D
var shards: Node3D
var fragments: Array[MeshInstance3D] = []
var splinter: Node3D
var wick: MeshInstance3D
var flame_mat := ShaderMaterial.new()
var pool: OmniLight3D
var flame: Fire
var curtain: Node3D
var desk: StaticBody3D
var hit := 0.
var wall: StaticBody3D
var silk:=ShaderMaterial.new()
var eddies:Array[MeshInstance3D]=[]
const Palette=preload("res://world/materials/palette.gd")

static func table(root: Node3D, p: Vector3, w: float, d: float, h: float, id: String) -> StaticBody3D:
	var g := F.new(root)
	g.box(F.HARDWOOD,p+Vector3.UP*(h-.048),Vector3(w,.096,d),Color("803120"))
	g.box(F.BRASS,p+Vector3.UP*(h-.085),Vector3(w+.008,.009,d+.005),F.GOLD)
	for side in [-1.,1.]:
		var z: float = p.z+side*(d*.5-.09)
		g.box(F.LACQUER,Vector3(p.x,h-.15,z),Vector3(w-.16,.107,.058),F.DARK)
		for s in [-1.,1.]:
			var x: float = p.x+(w*.5-.119)*s
			g.box(F.HARDWOOD,Vector3(x,h*.46,z),Vector3(.091,h*.92,.093),Color("602416"))
			g.box(F.BRASS,Vector3(x,.064,z),Vector3(.101,.043,.107),F.GOLD)
			g.beam(F.LACQUER,Vector3(x,h-.36,z),Vector3(x-.25*s,h-.139,z),.043,.04,F.RED)
		g.box(F.HARDWOOD,Vector3(p.x,.26,z),Vector3(w-.22,.061,.059),F.DARK)
	g.flush()
	K.shadow(root,p+Vector3.UP*.026,Vector2(w*1.3,d*1.43))
	return K.hitbox(root,id,p+Vector3.UP*h*.5,Vector3(w,h,d))

func build() -> void:
	desk = table(self,Vector3(3.23,0,.138),1.232,.826,.96,"OfferingDesk")
	kiln.cast_into(self)
	contact = K.shadow(self,ORIGIN+Vector3.UP*.0028,Vector2(.618,.618))
	wick = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(.389,.462)
	flame_mat.shader = preload("res://integration/embers/wick.gdshader")
	quad.material = flame_mat
	wick.mesh = quad
	wick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wick.position = Kiln.WICK_TIP
	wick.extra_cull_margin = .094
	flame_mat.set_shader_parameter("base_shift",quad.size.y*.18)
	lamp.add_child(wick)
	pool = OmniLight3D.new()
	lamp.add_child(pool)
	pool.position.y = .427
	pool.light_color = Color("ffbf62")
	pool.omni_range = 2.78
	pool.light_volumetric_fog_energy = .36
	var plank := K.new()
	plank.box(Vector3.ZERO,Vector3(.735,.063,.085),Color("45271b"))
	for i in 12:
		var z := .0067*(i-6)
		plank.rod(Vector3(.34,.015*cos(i),z),Vector3(.406+.057*sin(i*8.3),.018*cos(i),z),.009,.001,Color("ca8846"),5)
	splinter = plank.attach(self,"BrokenTimber",K.finish(.06))

	curtain = K.pivot(self,"WestDrape",DRAPE)
	# The partition reaches z=-1.195. Leave an air gap even at the back
	# of the deepest fold, with the fabric attached to a separate rail.
	var fabric:=K.new()
	for j in 59:
		for i in 129:
			var st:=Vector2(i/128.,j/58.)
			var at:=fabric.verts.size()
			fabric.point(Vector3((st.x-.5)*1.84,.107+st.y*4.018,.15),Vector3.BACK,Color.WHITE,st)
			if i>0 and j>0: fabric.indices(at-130,at-129,at,at-1)
	silk.shader=preload("res://integration/embers/grounds/west_silk.gdshader")
	silk.set_shader_parameter("grain",Palette.noise_texture())
	var brocade:=fabric.attach(curtain,"WestSilk",silk)
	brocade.extra_cull_margin=.69
	brocade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	var rail:=K.new()
	rail.rod(Vector3(-1.168,4.183,.15),Vector3(1.168,4.183,.15),.029,.029,Color("553225"),24)
	for side in [-1.,1.]:
		rail.oval(Vector3(side*1.152,4.183,.15),Vector3(.063,.051,.051),BRONZE)
		rail.rod(Vector3(side*1.032,4.183,-.041),Vector3(side*1.032,4.183,.18),.04,.04,BRONZE,12)
	for i in 13:
		rail.ring(Vector3((i-6)*.148,4.143,.15),.056,.009,BRONZE,Basis(Vector3.UP,PI*.5),16)
	rail.attach(curtain,"BronzeSlide",K.finish(.059,.62))
	wall = K.hitbox(self,"Hanging",DRAPE+Vector3(0.,2.,.155),Vector3(1.78,4.,.121))
	for i in 2:
		var puff:=ShaderMaterial.new()
		puff.shader=preload("res://integration/embers/grounds/ash_breath.gdshader")
		puff.set_shader_parameter("weather",Palette.noise_texture())
		puff.set_shader_parameter("phase",.15+1.72*i)
		var r:=MeshInstance3D.new()
		var grid:=QuadMesh.new()
		grid.size=Vector2(3.73+i*.9,3.56+i*.51)
		grid.material=puff
		r.mesh=grid
		r.position=Vector3(.76+.19*i,1.32+.39*i,1.86+.54*i)
		r.extra_cull_margin=2.6
		r.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.sorting_offset=-.21*i
		curtain.add_child(r)
		eddies.append(r)
		r.hide()
	flame = Fire.new()
	add_child(flame)
	flame.position = DRAPE+Vector3(.027,0,.411)
	flame.build(3.39,1.86,1.95,true)

func wind(seconds:float,clock:float,threat:bool,early:bool) -> void:
	var gust:=smoothstep(-11.,1.42,seconds)*(1.-.536*smoothstep(5.,10.,seconds))
	var caught:=smoothstep(5.41,12.79,seconds) if threat else .0
	silk.set_shader_parameter("gust",gust)
	silk.set_shader_parameter("clock",clock)
	silk.set_shader_parameter("caught",caught)
	silk.set_shader_parameter("heat",1.-smoothstep(11.1,14.4,seconds))
	for i in eddies.size():
		var puff:=eddies[i]
		var wave:=seconds-.31*i
		var density:float=smoothstep(8.96,11.411,wave)*(1.-smoothstep(14.47,16.39,wave)) if threat else .0
		puff.visible=density>.004
		if not puff.visible: continue
		# A gust catches the ash as the cloth comes down. Keep a glimpse
		# of the red fold on the first morning, without losing her hands.
		var lift:=smoothstep(9.38,13.28,wave)
		puff.position.x=.94+.49*i+.234*(wave-11.86)
		puff.position.y=1.46+.44*i+1.58*lift
		var ink:ShaderMaterial=puff.mesh.material
		ink.set_shader_parameter("density",density*(.712 if early else .212))
		ink.set_shader_parameter("clock",seconds)

func sample(t: float, burn: float, falling: bool, remove: bool, seconds: float, ignition := .05,air:=.0) -> void:
	flame.sample(seconds,burn,ignition,air)
	seconds+=air
	kiln.sample(self,t,falling,remove)
	contact.position=ORIGIN+Vector3.UP*.0028
	pool.omni_range=2.78
	contact.visible = lamp.visible and hit<.28
	contact.scale = Vector3.ONE*Kiln.SIZE*(1.-smoothstep(.05,.28,hit)*.99)
	wick.visible = lamp.visible and hit<.42
	pool.visible = wick.visible
	flame_mat.set_shader_parameter("clock",seconds)
	var life := 1.-smoothstep(.17,.42,hit)
	flame_mat.set_shader_parameter("life",life)
	pool.position = Kiln.WICK_TIP+lamp.basis.inverse()*Vector3.UP*(.017+.052*life)
	pool.light_energy = (1.37+.095*sin(22.*seconds))*life if wick.visible else 0.
	splinter.visible = falling
	var crash := smoothstep(.51,.742,t)
	splinter.position = Vector3(2.91+.46*hit,4.78-3.62*crash-.168*hit,.347-.17*hit)
	splinter.rotation = Vector3(.11,.16,.36*sin(t*12.)*(1.-hit))

# Only the vessel moves. The timber still falls on the now empty table.
# The wick and its pool of light are children of the vessel.
func lift(u: float) -> void:
	var high := smoothstep(.34,.65,u)
	var side := smoothstep(.56,1.,u)
	var close := smoothstep(.39,.79,u)
	lamp.position = ORIGIN + Vector3(.047,0.,.322)*side
	lamp.position += Vector3(.012,0.,.079)*close
	lamp.position.y += .122*high+.016*sin(PI*side)-.132*smoothstep(.79,.999,u)
	lamp.rotation.z = .033*sin(PI*high)-.026*sin(PI*side)
	contact.scale = Vector3.ONE*Kiln.SIZE*(1.-smoothstep(.34,.605,u)*.99)
	pool.light_energy *= (1.-.36*smoothstep(.0,.265,u))
