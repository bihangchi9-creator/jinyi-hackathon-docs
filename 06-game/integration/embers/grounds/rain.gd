extends Node3D
## The short shower on the last walk has no objective or trigger volume.
## The drops, the stone flags and the roof drip all share this clock.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const WATER=preload("res://integration/embers/grounds/ewer.gdshader")
const THIRD=Color("57432c")
const BRIGHT=Color("ad7d47")
const GREEN=Color("284c45")
const SLOT:=Vector3(-13.362,.0,10.012)
const LANE:=Vector3(-6.92,-3.174,-14.787)
var s: Node3D
var m: Node3D
var overcast:=.0
var spray:=ShaderMaterial.new()
var basin:=ShaderMaterial.new()
var bodies: Array[StaticBody3D]=[]
var water: Array[ShaderMaterial]=[]
var pearls: Array[Node3D]=[]
var petal: Array[Node3D]=[]
var cycle: Array[int]=[-1,-1]
var curtain: MeshInstance3D
var amount:=.0
var now:=.0
var damp:=.0
var prior:=false

func build(stage: Node3D) -> void:
	s=stage
	m=s.m
	basin.shader=WATER
	basin.set_shader_parameter("grain",F.Grain)
	_urn(SLOT)
	_urn(LANE)
	var rng:=RandomNumberGenerator.new()
	rng.seed=1644
	var zone:=K.new()
	for i in 5431:
		var seed:=Vector3(rng.randf(),rng.randf(),rng.randf())
		var c:=Color(rng.randf(),rng.randf(),rng.randf())
		var j:=zone.verts.size()
		for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			zone.point(seed,Vector3.UP,c,uv)
		zone.indices(j,j+1,j+2,j+3)
	spray.shader=preload("res://integration/embers/grounds/sunshower.gdshader")
	curtain=zone.attach(self,"BriefShower",spray)
	curtain.custom_aabb=AABB(Vector3(-61,-9,-51),Vector3(122,36,112))
	curtain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	curtain.ignore_occlusion_culling=true
	curtain.hide()

func _urn(place: Vector3) -> void:
	# A working catchment, not part of the surveyed remains.
	var stand:=StaticBody3D.new()
	add_child(stand)
	stand.position=place
	bodies.append(stand)
	var cylinder:=CylinderShape3D.new()
	cylinder.radius=.501
	cylinder.height=.89
	K.collider(stand,Vector3.UP*.445,cylinder)
	K.shadow(stand,Vector3.UP*.029,Vector2(1.24,1.24))
	var crown:=F.new(stand)
	for pair in [[.374,.0,.376,.069],[.367,.069,.317,.104],[.31,.104,.308,.143]]:
		crown.rod(F.STONE,Vector3.UP*pair[1],Vector3.UP*pair[3],pair[0],pair[2],F.GREY,36)
	crown.flush()
	var k:=K.new()
	var rows: Array=[]
	for point in [[.253,.122],[.301,.141],[.298,.176],[.33,.191],[.415,.254],[.474,.37],[.504,.54],[.491,.65],[.452,.784],[.434,.821],[.449,.837],[.455,.848],[.452,.863],[.434,.872],[.414,.864],[.408,.853],[.412,.815],[.432,.712]]:
		rows.append(Vector3(point[0],point[1],point[0]))
	k.loft(rows,Vector3.ZERO,THIRD,Basis.IDENTITY,.0024,72)
	var flat:=Basis(Vector3.RIGHT,PI*.5)
	for band in [[.314,.186],[.407,.248],[.498,.533],[.496,.612],[.447,.781],[.453,.85]]:
		k.ring(Vector3.UP*band[1],band[0],.008,BRIGHT,flat,72)
	for j in 32:
		var axis:=Basis(Vector3.UP,j*TAU/32.)
		var foot:=axis*Vector3(.0,.576,.509)
		k.oval(foot,Vector3(.011,.012,.004),BRIGHT,axis,8)
		k.rod(foot-Vector3.UP*.024,foot-Vector3.UP*.017,.004,.008,GREEN,8)
	for side in [-1.,1.]:
		var axis:=Basis(Vector3.UP,PI*.5*side)
		var boss:=axis*Vector3(.0,.644,.481)
		k.oval(boss,Vector3(.073,.071,.027),BRIGHT,axis,24)
		for sign_ in [-1.,1.]:
			k.oval(boss+axis*Vector3(.052*sign_,.051,.011),Vector3(.025,.024,.014),BRIGHT,axis)
			k.oval(boss+axis*Vector3(.025*sign_,.02,.025),Vector3(.017,.012,.013),THIRD,axis)
			k.oval(boss+axis*Vector3(.027*sign_,.021,.035),Vector3(.009,.008,.007),BRIGHT,axis)
		k.oval(boss+axis*Vector3(.0,-.013,.031),Vector3(.032,.027,.026),BRIGHT,axis)
		k.ring(boss+axis*Vector3(.0,-.085,.038),.073,.012,BRIGHT,axis)
	k.attach(stand,"WeatheredBronze",basin)
	var ripple:=ShaderMaterial.new()
	ripple.shader=WATER
	ripple.set_shader_parameter("water",true)
	ripple.set_shader_parameter("grain",F.Grain)
	water.append(ripple)
	var surface:=K.new()
	surface.quad(Vector3(-.407,.789,.407),Vector3(.407,.789,.407),Vector3(.407,.789,-.407),Vector3(-.407,.789,-.407),Color.WHITE)
	surface.attach(stand,"SkyInWater",ripple)
	var fall:=K.new()
	fall.oval(Vector3.ZERO,Vector3(.005,.015,.005),Color("e3eeeb"))
	pearls.append(fall.attach(stand,"Pearl",K.finish(.284)))
	var fan:=K.new()
	var ochre:=Color("dca544")
	for i in 18:
		var x:float=-1.+i/9.
		var a:=Vector3(.0,.0,.014).rotated(Vector3.UP,x*1.049)
		var b:=Vector3(.0,.0,.014).rotated(Vector3.UP,(x+.111)*1.049)
		var tip:=Vector3.UP*(.0008+.0008*cos(i*.66))
		fan.quad(a,a*5.+tip,b*5.+tip,b,ochre.darkened(.143*sin(i*1.782)))
	fan.rod(Vector3(.0,.0,-.044),Vector3(.0,.0,.029),.001,.0014,F.GOLD)
	petal.append(fan.attach(stand,"EarlyLeaf",K.finish(.13)))


func tick(state:String,dt:float) -> void:
	for actor in bodies: actor.collision_layer=4 if s.room.visible else 0
	var last:bool=m.ledger.data.n==5 and state not in ["today","placing","secure","protect","tomorrow","end","after","title","letgo"]
	if last:
		now=m.day_age
		var lap:=fposmod(now,127.8)
		# Shade the entire valley before a drop can reach the flags.
		# Clear the sky last, after the eaves have stopped dripping.
		overcast=smoothstep(2.18,9.04,lap)*(1.-smoothstep(45.7,61.86,lap))
		var cloud:=smoothstep(9.71,15.22,lap)*(1.-smoothstep(34.62,44.82,lap))
		if state=="restore":
			cloud*=1.-smoothstep(.0,1.53,m.age)
			overcast*=1.-smoothstep(1.72,5.91,m.age)
		amount=cloud*(.864+.092*sin(now*.517)+.042*sin(now*1.349))
		damp=maxf(amount,smoothstep(9.94,19.6,lap)*(1.-smoothstep(47.,87.,lap))*.87)
		if state=="restore": damp*=1.-smoothstep(.53,4.6,m.age)
		if overcast>.001:
			var sky:WorldEnvironment=s.eras.sky
			var sun:=sky.get_node("Sun") as DirectionalLight3D
			var env:=sky.environment
			var k:=overcast
			sun.light_color=sun.light_color.lerp(Color("c4d1db"),k)
			sun.light_energy*=1.-.973*k
			s.sunbeam.shaft.light_energy*=1.-.993*k
			s.sunbeam.spill.light_energy*=1.-.84*k
			s.light.light_energy*=1.-.23*k
			env.ambient_light_color=env.ambient_light_color.lerp(Color("c4cfd3"),k)
			env.ambient_light_energy=lerpf(env.ambient_light_energy,.953,k)
			env.tonemap_exposure*=1.+.037*k
			env.adjustment_saturation=lerpf(env.adjustment_saturation,.803,k)
			env.fog_light_color=env.fog_light_color.lerp(Color("a3b5c1"),k)
			env.fog_density+=.0044*k+.0031*amount
			env.volumetric_fog_density+=.0027*k
			sky.sky_mat.set_shader_parameter("brightness",lerpf(1.,.787,k))
			sky.sky_mat.set_shader_parameter("horizon",Color("d9d6c9").lerp(Color("bdcbd0"),k))
			sky.sky_mat.set_shader_parameter("zenith",Color("416c9f").lerp(Color("50616f"),k))
			sky.sky_mat.set_shader_parameter("glare",sun.light_color)
	elif not prior and not s.room.visible:
		return
	else:
		overcast=.0
		damp=.0
		amount=.0
		now=m.day.time
	if last or prior: s.eras.sky.sky_mat.set_shader_parameter("nimbus",overcast)
	curtain.visible=amount>.006
	if curtain.visible:
		spray.set_shader_parameter("now",now)
		spray.set_shader_parameter("shower",amount)
	if last or prior:
		var mark:=global_position
		RenderingServer.global_shader_parameter_set(&"morning_shower",Vector4(mark.x,mark.z,damp,now))
	prior=last
	for i in water.size():
		var span:=1.83 if i==0 else 1.69
		var t:=now+i*.818
		var phase:=fposmod(t,span)
		var elapsed:=floori(t/span)
		var falling:=1.043 if i==0 else .757
		var up:=maxf(.0,phase-(span-falling))
		pearls[i].visible=up>.0 and amount>.173
		pearls[i].position=Vector3(-.078,.791+4.905*(falling*falling-up*up),.052)
		var pos:=to_local(m.eye.global_position)
		if cycle[i]!=elapsed:
			cycle[i]=elapsed
			if amount>.133 and dt>.0 and pos.distance_to(bodies[i].position)<9.:
				m.sound(&"pearl",bodies[i].global_position+Vector3.UP*.79,.37*amount)
		water[i].set_shader_parameter("now",t)
		water[i].set_shader_parameter("drops",amount)
		water[i].set_shader_parameter("strike",phase if amount>.111 else 2.)
		petal[i].position=Vector3(.157+.06*cos(t*.35),.792+.00074*sin(t*2.13),.019+.098*sin(.18*t))
		petal[i].rotation=Vector3(.017*cos(t*2.76),t*.117,.026*sin(t*.71))
