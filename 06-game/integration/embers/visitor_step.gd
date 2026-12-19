extends RefCounted
## One leg and its six-step approach to the desk. Plan contacts in stone
## coordinates. A planted foot must stay still as the body turns to point.
const Kit = preload("res://world/architecture/study.gd")
const BEATS: Array[float] = [.114,.671,1.059,1.413,1.761,2.144,2.583]
const HEIGHT := 1.18
const THIGH := .228
const CALF := .236
const HIP := .518
const WIDTH := .073
const ANKLE := .058
const PAUSE := .013
const DENIM := Color("1e313c")
const CANVAS := Color("86452f")
var side: float
var first: int
var rig := Skeleton3D.new()
var shoe: Node3D
var shade: Node3D
var leg: Node3D
var anchors: Array[Vector3] = []
var headings: Array[float] = []
var air := .0

static func position_at(t: float) -> Vector3:
	var progress := smoothstep(.15,2.6,t)
	return Vector3(2.56-.84*progress,0.,10.89-1.66*progress)

static func bearing(t: float) -> float:
	return -2.66+.47*smoothstep(1.83,2.746,t)

static func rhythm(t: float) -> float:
	for i in range(1,BEATS.size()):
		if t<=BEATS[i]:
			return PI*(i-1.+clampf(inverse_lerp(BEATS[i-1],BEATS[i],t),.0,1.))
	return 6.*PI

static func pelvis(t: float, phase: float) -> Vector3:
	# The pelvis is lowest in double support. Make the lateral shift
	# towards the planted sole before the opposite knee begins its arc.
	var low := .0
	for i in range(1,6):
		var dt := (t-BEATS[i])/.139
		low += .043*exp(-dt*dt)
	var sway := sin(phase)*.0102*smoothstep(.09,.36,t)*(1.-smoothstep(2.26,2.60,t))
	return Vector3(sway,HIP-low,.0)

func build(pivot: Node3D, sign_: float) -> void:
	leg = pivot
	side = sign_
	first = 1 if side<0. else 2
	for beat in 7:
		var t: float = .0 if beat==0 else (2.746 if beat>=5 else .5*(BEATS[beat]+BEATS[beat+1]))
		var angle := bearing(t)
		anchors.append(position_at(t)+Basis(Vector3.UP,angle)*Vector3.RIGHT*(WIDTH*side*HEIGHT))
		headings.append(angle+side*.074)
	_trousers()
	var child := leg.get_parent() as Node3D
	shoe = Kit.pivot(child,"Shoe")
	shade = Kit.shadow(child,Vector3.ZERO,Vector2(.223,.349))
	_sneaker()

func pose(t: float,child: Node3D,hip: Vector3) -> void:
	var step := first
	while step+2<=6 and t>BEATS[step]:
		step += 2
	var p := maxi(0,step-2)
	var drive := clampf(inverse_lerp(BEATS[step-1]+PAUSE,BEATS[step]-PAUSE,t),.0,1.)
	var u := smoothstep(.0,1.,drive)
	air = sin(PI*drive)
	var foot := anchors[p].lerp(anchors[step],u)
	var angle := lerpf(headings[p],headings[step],u)-child.rotation.y
	var pitch := .236*sin(TAU*drive)*air
	foot.y = HEIGHT*(ANKLE+.061*air*air+.015*air)
	shoe.position = child.transform.affine_inverse()*foot
	shoe.basis = Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,pitch)
	shade.position = shoe.position+Vector3.BACK.rotated(Vector3.UP,angle)*.025
	shade.position.y = .0058
	shade.rotation.y = angle
	shade.scale = Vector3.ONE*(1.-.57*air)
	leg.position = hip+Vector3.RIGHT*(side*WIDTH)
	var delta := shoe.position-leg.position
	var dir := delta.normalized()
	var axis := Vector3.BACK.rotated(Vector3.UP,.41*angle+.075*side)
	var plane := axis.slide(dir).normalized()
	var reach := delta.length()
	var along := (THIGH*THIGH-CALF*CALF+reach*reach)/(2.*reach)
	var knee := dir*along+plane*sqrt(maxf(.0,THIGH*THIGH-along*along))
	var upper := Quaternion(Vector3.DOWN,knee.normalized())
	var lower := Quaternion(Vector3.DOWN,knee.direction_to(delta))
	rig.set_bone_pose_rotation(0,upper)
	rig.set_bone_pose_rotation(1,(upper.inverse()*lower).normalized())

# One continuous surface. Blended rings carry the knee folds between
# thigh and shin, so the hems follow the feet as the child slows.
func _trousers() -> void:
	rig.name = "Knee"
	leg.add_child(rig)
	rig.add_bone("Thigh")
	rig.add_bone("Shin")
	rig.set_bone_parent(1,0)
	rig.set_bone_rest(1,Transform3D(Basis.IDENTITY,Vector3.DOWN*THIGH))
	rig.set_bone_pose_position(1,Vector3.DOWN*THIGH)
	var skin := Skin.new()
	skin.add_bind(0,Transform3D.IDENTITY)
	skin.add_bind(1,Transform3D(Basis.IDENTITY,Vector3.UP*THIGH))
	var k := Kit.new()
	k.loft([Vector3(.036,-.463,.04),Vector3(.046,-.46,.044),
		Vector3(.049,-.449,.046),Vector3(.051,-.436,.05),Vector3(.048,-.429,.048),
		Vector3(.052,-.422,.052),Vector3(.049,-.408,.046),Vector3(.047,-.384,.046),
		Vector3(.052,-.365,.049),Vector3(.054,-.328,.052),Vector3(.056,-.305,.052),
		Vector3(.054,-.286,.051),Vector3(.058,-.271,.058),Vector3(.053,-.254,.055),
		Vector3(.061,-.243,.06),Vector3(.059,-.231,.061),Vector3(.06,-.22,.063),
		Vector3(.058,-.214,.06),Vector3(.061,-.206,.064),Vector3(.064,-.183,.064),
		Vector3(.067,-.154,.068),Vector3(.069,-.129,.068),Vector3(.072,-.087,.069),
		Vector3(.074,-.057,.073),Vector3(.073,-.031,.073),Vector3(.073,.03,.074)],
		Vector3.ZERO,DENIM,Basis.IDENTITY,.038,28)
	var seam := PackedVector3Array()
	var offset := 0 if side>0. else 14
	for row in range(2,25):
		seam.append(k.verts[29*row+offset])
	k.cord(seam,.0024,Color("324553"))
	k.loft([Vector3(.034,-.465,.036),Vector3(.047,-.464,.047),
		Vector3(.049,-.446,.047),Vector3(.05,-.437,.05)],Vector3.ZERO,Color("374855"),Basis.IDENTITY,.049)
	for i in k.verts.size():
		k.verts[i].y *= (THIGH+CALF)/.47
	var cloth := Kit.finish(.081)
	var surface := k.mesh().surface_get_arrays(0)
	var joints := PackedInt32Array()
	var weights := PackedFloat32Array()
	for p in k.verts:
		var u := smoothstep(THIGH-.06,THIGH+.051,-p.y)
		joints.append_array(PackedInt32Array([0,1,0,0]))
		weights.append_array(PackedFloat32Array([1.-u,u,.0,.0]))
	surface[Mesh.ARRAY_BONES] = joints
	surface[Mesh.ARRAY_WEIGHTS] = weights
	var trousers := MeshInstance3D.new()
	var denim := ArrayMesh.new()
	denim.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surface)
	denim.surface_set_material(0,cloth)
	trousers.name = "Trousers"
	trousers.mesh = denim
	trousers.skin = skin
	trousers.skeleton = NodePath("..")
	trousers.extra_cull_margin = .32
	rig.add_child(trousers)

func _sneaker() -> void:
	var k := Kit.new()
	# The sole's bottom tangent touches the floor under the heel and toe.
	k.loft([Vector3(.001,-.055,.001),Vector3(.043,-.055,.079),
		Vector3(.046,-.052,.087),Vector3(.047,-.047,.089),Vector3(.048,-.037,.089),
		Vector3(.046,-.033,.087)],Vector3.BACK*.022,Color("ad9f87"),Basis.IDENTITY,.0,28)
	k.loft([Vector3(.045,-.036,.089),Vector3(.046,-.026,.087),
		Vector3(.042,-.012,.081),Vector3(.031,.0,.067),Vector3(.004,.008,.029)],
		Vector3.BACK*.023,CANVAS,Basis.IDENTITY,.0,28)
	k.oval(Vector3(.0,-.009,-.009),Vector3(.044,.043,.051),CANVAS)
	k.oval(Vector3(.0,-.023,.076),Vector3(.036,.019,.034),Color("b58f60"))
	k.oval(Vector3(.0,.007,.015),Vector3(.029,.011,.045),Color("723d2c"),Basis(Vector3.RIGHT,.285))
	for i in 3:
		var p := Vector3(.023,.009-i*.004,.038+i*.011)
		k.rod(p-Vector3(.046,.0,.006),p,.0028,.0029,Color("dfc5a3"),7)
	k.attach(shoe,"Canvas",Kit.finish(.073))
