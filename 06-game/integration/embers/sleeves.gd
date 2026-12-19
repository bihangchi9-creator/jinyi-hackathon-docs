extends RefCounted
## The weaver's two sleeves are cut from the same piece of madder cloth.
## Follow the existing elbow and wrist anchors. Do not scale the forearm
## surface or its normals when the player turns a page of the memory.
const K = preload("res://world/architecture/study.gd")
const Figure = preload("res://integration/doorway/figure.gd")
const Sample = preload("res://integration/embers/sample.gd")
const Wrist = preload("res://player/wrist.gd")
const CLOTH = preload("res://integration/embers/sleeves.gdshader")
var actor: Figure
var trial: Sample
var bolts: Array[ShaderMaterial] = []
var arms: Array[MeshInstance3D] = []
var wrists: Array[Wrist] = []
var elbows := PackedVector3Array([Vector3.ZERO,Vector3.ZERO])

func build(weaver: Figure,sample: Sample) -> void:
	actor = weaver
	trial = sample
	wrists.assign([weaver.right,sample.hand])
	const N := 56
	const M := 64
	for side in [-1.,1.]:
		var sleeve := K.new()
		for j in M+1:
			var t := lerpf(-.174,1.034,float(j)/M)
			for i in N+1:
				var uv := Vector2(float(i)/N,t)
				var edge := Vector3(.21*side,1.33-.496*t,.0)
				var p := sleeve.verts.size()
				sleeve.point(edge+Vector3(cos(TAU*uv.x),0.,sin(TAU*uv.x))*.09,Vector3.UP,Color.WHITE,uv)
				if i and j:
					sleeve.indices(p-N-2,p-1,p,p-N-1)
		var cloth := ShaderMaterial.new()
		cloth.shader = CLOTH
		cloth.set_shader_parameter("side",side)
		var skin := sleeve.attach(actor,"RightSleeve" if side<0 else "LeftSleeve",cloth)
		skin.extra_cull_margin = 1.28
		bolts.append(cloth)
		arms.append(skin)

func pose(carry: bool,pace: float,time: float,lean: float,fold: float) -> void:
	# Retain the old rig for the rehearsal branch and for grip calculation.
	# Only these two new continuous surfaces are visible on this actor.
	actor.upper.hide()
	actor.lower.hide()
	actor.left.hide()
	trial.upper.hide()
	trial.lower.hide()
	trial.hand.show()
	var rest := smoothstep(.512,.993,fold) if carry else 1.
	for i in 2:
		var side := 2.*i-1.
		var wrist := wrists[i]
		var shoulder := actor.body.transform*Vector3(side*.187,.418,.0)
		var elbow: Vector3 = trial.lower.position if i else actor.lower.position
		if rest>0.:
			# Relax the fingers along the thigh instead of leaving a carrying
			# pose on the last frame of the rewind. Re-use the actual left hand.
			var swing := side*pace
			var hand := actor.body.transform*Vector3(side*(.254+.029*absf(pace)),-.086+.063*absf(pace)+.008*side,.085+.213*swing-.031*side)
			var d := shoulder.direction_to(hand)
			var up := Vector3(side*.49,-.37,-.92).slide(d).normalized()
			var low := shoulder.lerp(hand,.52)+up*sqrt(maxf(.0019,.287*.287-.25*hand.distance_squared_to(shoulder)))
			var z := hand.direction_to(low)
			var y := Vector3(side,0.,.46-.136*side).slide(z).normalized()
			var mirror := Basis.from_scale(Vector3(-side,1,1))
			var relaxed := Basis(y.cross(z),y,z)
			wrist.position = wrist.position.lerp(hand,rest)
			elbow = elbow.lerp(low,rest)
			wrist.basis = ((wrist.basis*mirror).slerp(relaxed,rest) if rest<1. else relaxed)*mirror
			var curl := .222+.043*i+.018*sin(time*2.37+side)
			wrist.pose(1.-rest,lerpf(.775 if i==0 else .74,curl,rest),7.)
		elbows[i] = elbow
		fit_arm(bolts[i],side,shoulder,elbow,wrist.position,pace,lean)
	if carry and rest>0.:
		trial.pin()

static func fit_arm(mat: ShaderMaterial,side: float,shoulder: Vector3,elbow: Vector3,end: Vector3,pace: float,lean: float) -> void:
	var first := shoulder.direction_to(elbow)
	var last := elbow.direction_to(end)
	var radial := Vector3(side,.0,.083).slide(first).normalized()
	mat.set_shader_parameter("shoulder",shoulder)
	mat.set_shader_parameter("elbow",elbow)
	mat.set_shader_parameter("cuff",end)
	mat.set_shader_parameter("start_axis",radial)
	mat.set_shader_parameter("end_axis",Quaternion(first,last)*radial)
	mat.set_shader_parameter("bend",clampf(1.-first.dot(last),.0,1.6))
	mat.set_shader_parameter("swing",side*pace)
	mat.set_shader_parameter("press",lean)
