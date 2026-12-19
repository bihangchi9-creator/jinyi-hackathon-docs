extends RefCounted
## A workman's weathered face. Use the same millimetre eye, lip and
## expression controls as the weaver, with a different jaw and brow.
const K=preload("res://world/architecture/study.gd")
const Head=preload("res://integration/embers/weaver_head.gd")
const CAP=Color("4b3024")
const SABLE=Color("281c18")
const SKIN=Color("b37750")
var skin:=ShaderMaterial.new()
var actor:Node3D
var young:=false

func fit(a:Node3D,runner:=false) -> void:
	actor=a
	young=runner
	a.head.get_node("Profile").hide()
	var k:=K.new()
	Head._skin(k)
	Head._mouth(k)
	for side in [-1.,1.]:
		Head._eye(k,side)
		var root:=Vector3(.084*side,.093,-.002)
		var axis:=Basis(Vector3.BACK,-.186*side)
		k.oval(root,Vector3(.014,.0281,.015),SKIN,axis)
		k.oval(root+Vector3(.006*side,.002,.006),Vector3(.009,.016,.008),Color("924e36"),axis)
		k.oval(root+Vector3(.0076*side,-.003,.012),Vector3(.005,.009,.004),SKIN,axis)
		k.oval(Head._front(.0086*side,.062,.00051),Vector3(.003,.00141,.002),Color("4e2a20"),axis)
	for i in k.verts.size():
		var p:=k.verts[i]
		var c:=k.colors[i]
		# Pull the jaw out a little below the cheek. Keep all the painted
		# features in the same coordinates as the surrounding skin.
		if not young:
			p.x*=1.+.137*(1.-smoothstep(.022,.088,p.y))
			p.y-=.008*(1.-smoothstep(.005,.067,p.y))
			p.z+=.0031*Head._weight((p.y-.116)/.008)*smoothstep(.026,.091,p.z)
		if c.a>.93:
			var dust:=Head._weight((p.y-.092)/.022)*Head._weight((absf(p.x)-.041)/.047)
			c=c.lerp(SKIN,.34 if young else .62)
			c=c.darkened(.19*dust+.113*(1.-smoothstep(.028,.128,p.y)))
			if not young and p.z>.014:
				var shadow:=1.-smoothstep(.022,.065,p.y-.023*smoothstep(.022,.041,absf(p.x)))
				c=c.lerp(Color("412c25"),.59*shadow)
		elif c.a>.57 and c.a<.69:
			c=Color(.176,.122,.094,.63)
			p.y+=(k.tex[i].y-.5)*.0023-.002
		elif c.a>.71 and c.a<.9: c=Color(.44,.19,.136,.8)
		k.verts[i]=p
		k.colors[i]=c
	skin.shader=Head.SKIN
	k.attach(a.head,"Portrait",skin)
	a.head.scale=Vector3(1.01,1.013,1.047) if young else Vector3(1.068,1.049,1.035)
	_cap(a.head)
	if not young: _beard(a.head)
	var coat:MeshInstance3D=a.body.get_node("Robe")
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://integration/embers/grounds/hemp.gdshader")
	mat.set_shader_parameter("indigo",young)
	coat.material_override=mat

func _cap(head:Node3D) -> void:
	var k:=K.new()
	k.oval(Vector3(.0,.139,-.037),Vector3(.094,.101,.082),SABLE)
	var band:=Color("333132") if young else CAP
	k.loft([Vector3(.09,.137,.095),Vector3(.098,.153,.117),
		Vector3(.104,.164,.121),Vector3(.104,.18,.117),Vector3(.097,.207,.113),
		Vector3(.091,.234,.102),Vector3(.076,.245,.086),Vector3(.079,.253,.081),
		Vector3(.056,.26,.074),Vector3(.031,.264,.04),Vector3(.001,.267,.001)],Vector3(0.,.0,-.01),band,Basis(Vector3.BACK,-.046),.045,68)
	k.loft([Vector3(.096,.142,.112),Vector3(.103,.15,.12),Vector3(.106,.157,.122),
		Vector3(.105,.172,.124),Vector3(.103,.18,.12)],Vector3(.007,.0,-.01),
		band.darkened(.137),Basis(Vector3.RIGHT,.076),.013,64)
	for side in [-1.,1.]:
		k.loft([Vector3(.002,.071,.001),Vector3(.006,.102,.009),Vector3(.011,.153,.027),
			Vector3(.006,.169,.016)],Vector3(.08*side,0.,.022),SABLE)
		var points:=PackedVector3Array()
		for j in 27:
			var t:=j*PI/53.
			points.append(Vector3(.101*side*cos(t)*.75+.007,.18+.087*sin(t),.077*cos(t)-.014))
		k.cord(points,.0016,band.lightened(.093))
	for edge in [.152,.176]:
		var seam:=PackedVector3Array()
		for j in 74:
			var a:=j*TAU/73.
			seam.append(Vector3(.007+.105*sin(a),edge-.0093*cos(a),-.01+.122*cos(a)))
		k.cord(seam,.0017,band.lightened(.105))
	k.oval(Vector3(.007,.15,-.137),Vector3(.032,.018,.023),band)
	k.attach(head,"WrappedCap",K.finish(.024))

func _beard(head:Node3D) -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=304
	var k:=K.new()
	for side in [-1.,1.]:
		for i in 117:
			var u:=rng.randf()
			var root:=Head._front((.002+u*.022)*side,.053-.006*u+rng.randf_range(-.002,.005),.0014)
			var tip:=root+Vector3(side*(.004+u*.007),-.007-.008*u-.004*rng.randf(),.004-u*.005)
			k.rod(root,tip,.00141,.00025,Color("2b201c").lightened(.14*rng.randf()),4,false)
	for i in 282:
		var x:=rng.randf_range(-.043,.043)
		var r:=absf(x)/.043
		var y:=.012+.013*r+.012*rng.randf()
		var root:=Head._front(x,y,.0032)
		root.x*=1.095
		root.y-=.004
		var tip:=root+Vector3(-x*.168,-(.052-r*.04)*(.63+.47*rng.randf()),.003-.012*r*r)
		var pigment:=SABLE.lightened(.068*rng.randf()+.29*pow(rng.randf(),19.))
		k.rod(root,tip,.00282,.00012,pigment,5,false)
	k.attach(head,"Beard",K.finish(.066))

func play(t:float,eye:Vector3,worry:float,talk:float,interest:float) -> void:
	var at:Vector3=actor.to_local(eye)-Vector3.UP*1.58
	var near:=interest*(1.-smoothstep(1.7,4.6,at.length()))
	var yaw:=clampf(atan2(at.x,at.z),-.912,.912)
	actor.head.rotation.y=lerp_angle(actor.head.rotation.y,yaw,near*.862)
	actor.head.rotation.x=lerpf(actor.head.rotation.x,clampf(-atan2(at.y,Vector2(at.x,at.z).length()),-.46,.43),near*.93)
	var shut:=absf(fposmod(t+(2.51 if young else 1.2),4.062)-2.)
	skin.set_shader_parameter("blink",1.-smoothstep(.014,.119,shut))
	skin.set_shader_parameter("glance",Vector2(yaw*.27*near,-.152*(1.-near)))
	skin.set_shader_parameter("speak",talk)
	skin.set_shader_parameter("worry",worry)
