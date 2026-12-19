extends Node3D
## Replaceable stand-in. Actor space faces +Z. Signed wrist target is local to the actor.
const K = preload("res://world/architecture/study.gd")
const Wrist = preload("res://player/wrist.gd")
var body: Node3D
var right: Node3D
var upper: Node3D
var lower: Node3D
var legs: Array[Node3D] = []
var left: Node3D
var head: Node3D
var bag: Node3D
var kind := ""
var stride := 0.

func build(role: String, dye := Color.TRANSPARENT, split_skirt := false) -> void:
	kind = role
	var woman := role=="Weaver"
	var guard := role=="Guard"
	var coat := Color("212630") if guard else (Color("bb793f") if woman else Color("613927"))
	if dye.a>0.:
		coat = dye
	var sash := Color("88392c") if woman else Color("3c3934")
	var face := Color("312925") if guard else Color("b97b59")
	var hair := Color("191920")
	body = K.pivot(self,"Spine",Vector3(0,.92,0))
	K.shadow(self,Vector3(0,.032,.054),Vector2(.93,.74))
	_dress(woman,split_skirt,coat,sash,face)
	head = K.pivot(body,"Head",Vector3(0,.555,0))
	_profile(woman,guard,coat,sash,face,hair)
	left = K.pivot(body,"LeftArm",Vector3(.192,.419,0))
	var arm := K.new()
	arm.oval(Vector3(.017,-.027,0),Vector3(.092,.098,.092),coat)
	arm.rod(Vector3.ZERO,Vector3(.068,-.279,0),.094,.081,coat,14)
	arm.rod(Vector3(.068,-.262,0),Vector3(.039,-.496,.119),.09,.061,coat,14)
	arm.oval(Vector3(.039,-.52,.143),Vector3(.043,.081,.053),face)
	arm.attach(left,"SleeveL",K.finish(.08))
	right = Wrist.new()
	add_child(right)
	right.name = "Wrist"
	right.build(guard,not guard)
	var bicep := K.new()
	bicep.loft([Vector3(.065,-.16,.066),Vector3(.099,.05,.1),Vector3(.107,.34,.098),
		Vector3(.094,.82,.09),Vector3(.091,1.07,.084),Vector3(.05,1.19,.051)],Vector3.ZERO,coat,Basis.IDENTITY,.05)
	upper = bicep.attach(self,"UpperR",K.finish(.06))
	lower = Wrist.sleeve(self,coat)
	for side in ([] if split_skirt else [-1.,1.]):
		var leg := K.pivot(self,"Leg",Vector3(.087*side,.918,-side*.018))
		legs.append(leg)
		var cloth := K.new()
		cloth.rod(Vector3.ZERO,Vector3(0,-.47,0),.079,.08,coat.darkened(.21),16)
		cloth.rod(Vector3(0,-.45,0),Vector3(0,-.85,0),.09,.055,coat.darkened(.19),16)
		cloth.oval(Vector3(0,-.856,.051),Vector3(.079,.065,.144),hair)
		cloth.oval(Vector3(0,-.897,.051),Vector3(.08,.019,.145),Color("736452"))
		cloth.attach(leg,"Boot",K.finish(.03))
	if woman:
		bag = K.pivot(body,"BagShoulder",Vector3(.159,.172,.169))
		var parcel := K.new()
		parcel.oval(Vector3.ZERO,Vector3(.168,.172,.11),Color("994129"))
		parcel.cord([Vector3(-.07,.1,0),Vector3(.007,.308,-.132),Vector3(.057,.122,-.024)],.024,Color("b0452d"))
		parcel.box(Vector3(0,0,.095),Vector3(.207,.212,.014),Color("f5d394"))
		parcel.attach(bag,"Bundle",K.finish(.18))
	scale = Vector3.ONE*(.91 if woman else (.97 if not guard else 1.))
	animate(0,0,0,0,5.)

# A production costume can replace the rehearsal surfaces while keeping all
# head, sleeve and grip transforms, including the shoulder under the cloth.
func _dress(woman: bool, split_skirt: bool, coat: Color, sash: Color, face: Color) -> void:
	var robe := K.new()
	var robe_rows := [Vector3(.28,-.7 if woman else -.4,.221),Vector3(.257,-.31,.201),
		Vector3(.22,-.1,.188),Vector3(.164,.072,.13),Vector3(.208,.29,.14),
		Vector3(.239,.43,.128),Vector3(.188,.493,.108),Vector3(.081,.528,.085)]
	if split_skirt:
		robe_rows = robe_rows.slice(3)
		robe_rows.push_front(Vector3(.178,.002,.137))
	robe.loft(robe_rows,Vector3.ZERO,coat,Basis.IDENTITY,.057,40)
	robe.loft([Vector3(.207,-.026,.172),Vector3(.204,.043,.164),Vector3(.191,.073,.155)],Vector3.ZERO,sash)
	robe.rod(Vector3(0,.46,0),Vector3(0,.64,0),.069,.071,face)
	var edge := Color("dfb37b") if woman else coat.lightened(.13)
	# Lapels follow the convex front of the garment instead of cutting through it.
	var cross := PackedVector3Array([Vector3(.083,.524,.024),Vector3(.09,.491,.107),Vector3(.078,.454,.132),
		Vector3(.035,.391,.143),Vector3(-.025,.329,.156),Vector3(-.084,.272,.146),
		Vector3(-.136,.214,.115),Vector3(-.17,.164,.071),Vector3(-.182,.086,.033)])
	var inner := PackedVector3Array([Vector3(-.083,.525,.024),Vector3(-.086,.492,.105),
		Vector3(-.073,.45,.132),Vector3(-.045,.394,.146),Vector3(-.011,.351,.146)])
	for edge_path in [inner,cross]:
		robe.cord(edge_path,.021,edge)
		for j in edge_path.size():
			edge_path[j] += Vector3(.009,.005,.019)
		robe.cord(edge_path,.003,sash)
	if woman and not split_skirt:
		robe.cord([Vector3(-.133,.041,.129),Vector3(-.112,-.145,.177),Vector3(-.104,-.31,.19),
			Vector3(-.112,-.582,.216)],.023,sash)
	for i in 3:
		robe.rod(Vector3(-.035,.055-i*.017,.167),Vector3(.035,.055-i*.017,.167),.004,.004,Color("ab834e"))
	robe.attach(body,"Robe",K.finish(.04))

func _profile(woman: bool, guard: bool, coat: Color, sash: Color, face: Color, hair: Color) -> void:
	var mask := K.new()
	mask.loft([Vector3(.022,.007,.046),Vector3(.049,.024,.078),Vector3(.073,.055,.088),
		Vector3(.094,.102,.098),Vector3(.095,.137,.095),Vector3(.091,.199,.085),
		Vector3(.052,.232,.057)],Vector3(0,0,.016),face,Basis.IDENTITY,0.,28)
	mask.oval(Vector3(0,.103,.112),Vector3(.013,.026,.012),face)
	mask.oval(Vector3(0,.086,.117),Vector3(.016,.009,.012),face)
	var lip := face.darkened(.31)
	lip.g *= .71
	mask.cord([Vector3(-.021,.061,.103),Vector3(-.009,.058,.107),Vector3(0,.059,.108),
		Vector3(.012,.058,.107),Vector3(.021,.061,.103)],.0025,lip)
	for side in [-1.,1.]:
		mask.oval(Vector3(.092*side,.118,.008),Vector3(.018,.03,.018),face)
		mask.cord([Vector3(.017*side,.125,.112),Vector3(.036*side,.129,.106),
			Vector3(.05*side,.13,.098),Vector3(.062*side,.127,.09)],.0026,hair)
		mask.cord([Vector3(.019*side,.11,.113),Vector3(.033*side,.106,.11),
			Vector3(.047*side,.107,.102),Vector3(.054*side,.11,.097)],.0025,Color("482f26") if not guard else hair)
		mask.oval(Vector3(.036*side,.103,.107),Vector3(.005,.004,.003),hair)
	mask.oval(Vector3(0,.198,-.013),Vector3(.108,.076,.118),hair)
	mask.oval(Vector3(0,.129,-.061),Vector3(.099,.103,.074),hair)
	if woman:
		for side in [-1.,1.]:
			mask.oval(Vector3(.061*side,.19,.042),Vector3(.052,.074,.062),hair,Basis(Vector3.BACK,side*.54))
			mask.oval(Vector3(.089*side,.14,-.007),Vector3(.016,.058,.044),hair)
		mask.oval(Vector3(0,.236,-.112),Vector3(.082,.078,.084),hair)
		mask.ring(Vector3(0,.225,-.075),.078,.007,sash,Basis(Vector3.RIGHT,PI*.25))
		mask.rod(Vector3(-.123,.261,-.09),Vector3(.105,.23,-.091),.005,.004,Color("d9ae69"))
		mask.oval(Vector3(-.121,.26,-.09),Vector3(.012,.012,.012),Color("d9ae69"))
	else:
		mask.loft([Vector3(.123,.157,.137),Vector3(.119,.21,.133),Vector3(.097,.268,.097),Vector3(.001,.277,.001)],Vector3.ZERO,coat.darkened(.24))
		mask.rod(Vector3(0,.16,0),Vector3(0,.182,0),.128,.126,sash,24)
	mask.attach(head,"Profile",K.finish(.02))

func animate(t: float, dt: float, speed: float, lift: float, age: float) -> void:
	var walking := smoothstep(.04,1.,speed)
	stride += dt*speed*4.6
	var swing := sin(stride)*walking
	body.position.y = .919+.005*sin(t*2.)+.027*absf(swing)
	body.rotation.x = .083 if kind=="Guard" else .05*walking
	body.rotation.y = swing*.102
	head.rotation.x = .34-.24*lift if kind=="Guard" else .072+.022*sin(t*1.8)
	if not legs.is_empty():
		legs[0].rotation.x = -.415*swing
		legs[1].rotation.x = .415*swing
	left.rotation.x = .35*swing-.086
	if kind=="Guard":
		reach(Vector3(-.305-.096*lift,1.15+.38*lift,.30+.096*lift),lift,age)
	else:
		reach(Vector3(-.245,.892,.09-.219*swing),0,5.)

func reach(point: Vector3, lift: float, age: float) -> void:
	var origin := body.transform*Vector3(-.187,.42,0)
	var axis := origin.direction_to(point)
	var bend := Vector3(-.47,-1.,-.4).slide(axis).normalized()
	var elbow := origin.lerp(point,.52)+bend*sqrt(maxf(.006,.298*.298-.25*origin.distance_squared_to(point)))
	K.stretch(upper,origin,elbow)
	K.stretch(lower,elbow,point)
	right.position = point
	right.basis = Basis(Vector3.UP,PI)*Basis.from_euler(Vector3(.49+lift*.73,-.03,.29))
	right.pose(lift,.83-lift*.73,age)
