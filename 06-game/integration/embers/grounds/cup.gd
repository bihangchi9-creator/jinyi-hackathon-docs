extends RefCounted
## Same cup and table on all five mornings. Follow the player's approach
## side, not a fixed chair. The horizon of the tea stays horizontal as the
## lips of the bowl rise. Either hand can let go early.
const K=preload("res://world/architecture/study.gd")
const Wrist=preload("res://player/wrist.gd")
var stage:Node3D
var m:Node3D
var pot:MeshInstance3D
var tea:=ShaderMaterial.new()
var steam:=ShaderMaterial.new()
var mist:=MeshInstance3D.new()
var at:=Vector3.ZERO
var facing:=Vector3.ZERO
var near:=Vector3.ZERO
var direction:=Basis.IDENTITY
var tasted:=false
var rate:=1.
var level:=.0
var press:=.0
var slosh:=.0

func setup(s:Node3D) -> void:
	stage=s
	m=s.m
	pot=stage.tea.cup
	var glaze:=ShaderMaterial.new()
	glaze.shader=preload("res://integration/embers/celadon.gdshader")
	pot.material_override=glaze
	# A blue scroll around the waist of the porcelain under the two rings.
	var k:=K.new()
	for i in 156:
		var a:=i*TAU/156.
		var b:=(i+1.)*TAU/156.
		var p:=_branch(a)
		var q:=_branch(b)
		k.rod(p,q,.00091,.00091,Color("315585"),5,false)
		if i%13 in [1,8]:
			var blade:=Vector3(cos(a),.14,-sin(a))
			var root:=p+Vector3.UP*.00032
			var end:=q+blade*.002+Vector3.UP*.003
			end+=Vector3(sin(a),.0,cos(a))*.00144
			k.rod(root,end,.00221,.00011,Color("385986"),9,false)
	k.attach(pot,"BlueLeaves",glaze)
	k=K.new()
	for v in 15:
		for u in 85:
			var a:=u*TAU/84.
			var ray:=Vector3(sin(a),0.,cos(a))*(v+.001)/14.
			var index:=k.verts.size()
			k.point(ray,Vector3.UP,Color.WHITE,Vector2(ray.x,ray.z))
			if u and v: k.indices(index-86,index-85,index,index-1)
	tea.shader=preload("res://integration/embers/grounds/tea.gdshader")
	var surface:=k.attach(pot,"Tea",tea)
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	steam.shader=preload("res://integration/embers/grounds/mist.gdshader")
	var sheet:=QuadMesh.new()
	sheet.size=Vector2(.127,.244)
	sheet.material=steam
	mist.mesh=sheet
	mist.extra_cull_margin=.4
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pot.add_child(mist)

func _branch(a:float) -> Vector3:
	var y:=.044+.0081*sin(12.*a)
	var r:=.0747+(.947 if y<.043 else .293)*(y-.043)
	return Vector3(r*sin(a),y,r*cos(a))

func begin() -> void:
	var eye:Vector3=m.start_position
	at=stage.to_local(pot.global_position)
	facing=Vector3(eye.x-at.x,.0,eye.z-at.z).normalized()
	if facing.length()<.5: facing=Vector3.BACK
	direction=Basis.looking_at(-facing)
	near=at+facing*.455+Vector3.UP*.448
	rate=1.
	slosh=.0
	press=.0
	level=.0

func tick(dt:float) -> void:
	if rate>1.: m.age+=dt*(rate-1.)
	var t:float=m.age
	if t>.72 and m.sim==0:
		m.sim=1
		m.sound(&"tea",pot.global_position,.41)
	if t>=2.33 and m.sim==1:
		m.sim=2
		m.cue(&"silk",.178)
	if t>=2.88 and m.sim==2:
		m.sim=3
		tasted=true
		if not m.touring: m.ledger.remember("warm","最后那个早晨，我终于喝了茶。")
	if t>=4.38 and m.sim==3:
		m.sim=4
		m.sound(&"tea",stage.to_global(at),.47)
	if t>=5.344: m.return_walk()

func lens() -> void:
	var t:float=m.age
	var raise:=smoothstep(.816,1.83,t)*(1.-smoothstep(3.22,4.38,t))
	var sip:=smoothstep(1.891,2.62,t)*(1.-smoothstep(2.931,3.362,t))
	var kneel:=1.-smoothstep(4.58,5.32,t)
	var lift:=Vector3.UP*(.278*raise)
	var eye:=near+lift+facing*(.096*raise)
	var focus:=at+Vector3.UP*(.069+.469*raise+.147*sip)
	stage.aim(eye,focus,56.3+5.*sip)
	if kneel<1.:
		var b:Node3D=stage.base
		b.global_position=b.global_position.lerp(stage.to_global(m.start_position),1.-kneel)
		b.global_basis=b.global_basis.slerp(m.start_basis,1.-kneel)
		stage.camera.fov=lerpf(stage.camera.fov,m.start_fov,1.-kneel)
	var rest:=eye-direction.z*(.35-.161*sip)-Vector3.UP*(.235-.058*sip)
	var pos:=at.lerp(rest,raise)
	var lean:=.348*sip+.013*sin(t*5.4)*raise
	pot.global_basis=stage.global_basis*direction*Basis(Vector3.RIGHT,lean)
	pot.global_position=stage.to_global(pos)
	press=smoothstep(.3,.76,t)*(1.-smoothstep(4.43,4.89,t))
	level=smoothstep(2.28,3.04,t)
	slosh=(.36+.37*absf(sin(t*7.)))*raise
	_water(t,lean,level,slosh)

func rest() -> void:
	pot.basis=Basis.IDENTITY
	var time:float=m.day.time if m.ledger.data.n!=5 else m.day_age
	_water(time,0.,1. if tasted else .0,.063)

func _water(t:float,lean:float,drunk:float,shake:float) -> void:
	tea.set_shader_parameter("clock",t)
	tea.set_shader_parameter("shake",shake)
	tea.set_shader_parameter("drop",drunk)
	tea.set_shader_parameter("lean",lean)
	steam.set_shader_parameter("clock",t)
	steam.set_shader_parameter("strength",1.-drunk*.78)
	mist.position=Vector3(0.,.171-.024*drunk,0.)

func hands() -> void:
	stage.arms.mirror.show()
	stage.hand.show()
	stage.sleeve.show()
	for i in 2:
		var wrist:Wrist=stage.hand if i==0 else stage.arms.left
		var sleeve:MeshInstance3D=stage.sleeve if i==0 else stage.arms.sleeve
		var sign_x:=1.-2.*i
		var reach:=pot.to_global(Vector3(.081*sign_x,.044+.002*i,.016))
		var local:Vector3=stage.camera.to_local(reach)*Vector3(sign_x,1.,1.)
		var pitch:float=asin(clampf(-stage.camera.global_basis.z.y,-1.,1.))
		var space:=Basis(Vector3.RIGHT,-pitch+.098)*Basis(Vector3.UP,.259)*Basis(Vector3.BACK,-.758)
		wrist.basis=space
		wrist.position=Vector3(.243,-.333,-.28).lerp(local-space*Wrist.GRIP,press)
		wrist.pose(press,.157+.047*press,5.)
		wrist.form.oppose(.139+.027*press)
		# The pad of the thumb rests on the unpainted porcelain lip.
		# Solve from the posed distal bone in the mirrored hand's frame.
		var rim:Vector3=pot.to_global(Vector3(.0766*sign_x,.0837,.014))
		var tip:Vector3=stage.camera.to_local(rim)*Vector3(sign_x,1.,1.)
		var grasp:=tip-space*wrist.form.contact(4)
		wrist.position=wrist.position.lerp(grasp,press)
		wrist.remember(0,false,0.)
		Wrist.Tailor.fasten(sleeve,Vector3(.329,-.354,-.091),wrist)
