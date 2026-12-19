extends RefCounted
## Procedural lower body for the temporary weaver. The garment follows the
## actual two-bone chains, never the tilt of a single rigid torso.
const K = preload("res://world/architecture/study.gd")
const Figure = preload("res://integration/doorway/figure.gd")
const ANKLE := .121
const LENGTH := .424
var woman: Figure
var gait := ShaderMaterial.new()
var knees := PackedVector3Array([Vector3.ZERO,Vector3.ZERO])
var ankles := PackedVector3Array([Vector3.ZERO,Vector3.ZERO])
var boots: Array[Node3D] = []
var calf: Array[MeshInstance3D] = []

func build(figure: Figure) -> void:
	woman = figure
	var skirt := K.new()
	var sides := 92
	for j in 37:
		for i in sides+1:
			var uv := Vector2(float(i)/sides,j/36.)
			var a := uv.x*TAU-PI
			var outward := Vector3(sin(a),0.,cos(a))
			var at := skirt.verts.size()
			skirt.point(outward*.287+Vector3.UP*(.916-.81*uv.y),outward,Color.WHITE,uv)
			if i and j:
				skirt.indices(at-sides-2,at-1,at,at-sides-1)
	gait.shader = preload("res://integration/embers/skirt.gdshader")
	var panel := skirt.attach(woman,"Skirt",gait)
	panel.extra_cull_margin = .63
	var pigment := Color("4f2520")
	for i in 2:
		# The upper leg is defined by the hip and knee under the drape.
		var low := K.new()
		low.loft([Vector3(.043,-.1,.053),Vector3(.076,.019,.074),Vector3(.081,.389,.077),
			Vector3(.063,.73,.069),Vector3(.052,.876,.064),Vector3(.057,1.067,.047)],Vector3.ZERO,pigment,Basis.IDENTITY,.033)
		calf.append(low.attach(woman,"Shin",K.finish(.042)))
		boots.append(_shoe(i))

func _shoe(i: int) -> Node3D:
	var shoe := K.pivot(woman,"Shoe")
	var dark := K.new()
	var indigo := Color("28232a")
	var cloud := Color("bda683")
	var offset := Vector3(.013*(i*2.-1.),0,.046)
	dark.loft([Vector3(.057,-.095,.118),Vector3(.067,-.088,.136),Vector3(.069,-.083,.138),
		Vector3(.069,-.075,.138)],offset,cloud,Basis.IDENTITY,.002)
	dark.loft([Vector3(.067,-.077,.138),Vector3(.069,-.043,.137),Vector3(.063,-.02,.127),
		Vector3(.056,-.01,.087),Vector3(.042,.001,.025)],offset,indigo)
	dark.loft([Vector3(.059,-.049,.065),Vector3(.052,-.006,.064),
		Vector3(.062,.074,.071),Vector3(.054,.089,.067)],Vector3.ZERO,indigo,Basis.IDENTITY,.022)
	dark.cord([Vector3(-.058,-.045,.124),Vector3(.0,-.028,.156),Vector3(.062,-.045,.122)],.0027,Color("846548"))
	dark.attach(shoe,"BoundSole",K.finish(.061))
	K.shadow(shoe,Vector3(0,-.097,.032),Vector2(.286,.45))
	return shoe

func solve(phase: float, weight: float, bend: float, twist: float) -> void:
	for i in 2:
		var side := -1. if i==0 else 1.
		var hip := woman.body.transform*Vector3(side*.088,-.002,.0)
		var swing := phase+PI*i
		var air := pow(maxf(.0,sin(swing)),1.73)*weight
		var stride := -.243*cos(swing)*weight
		var lead := 1. if i==0 else -1.
		var z := lerpf(lead*.023+stride,lead*.246+.041,bend)
		var lift := .084*air+.026*bend*i
		var end := Vector3(side*(.112+.051*bend),ANKLE+lift,z)
		var ray := hip.direction_to(end)
		var forward := Vector3(.267*side,0,1.).slide(ray).normalized()
		var rise := sqrt(maxf(.00032,LENGTH*LENGTH-.25*hip.distance_squared_to(end)))
		var knee := hip.lerp(end,.516)+forward*rise
		knees[i] = knee
		ankles[i] = end
		# Below the long skirt only the ankle wrap is exposed.
		K.stretch(calf[i],knee.lerp(end,.55),end,.84)
		boots[i].position = end
		boots[i].rotation = Vector3((.094*bend*i+.196*air),side*(.091+.208*bend),.0)
	gait.set_shader_parameter("waist",woman.body.position)
	gait.set_shader_parameter("belt",woman.body.basis)
	gait.set_shader_parameter("far_knee",knees[0])
	gait.set_shader_parameter("near_knee",knees[1])
	gait.set_shader_parameter("far_ankle",ankles[0])
	gait.set_shader_parameter("near_ankle",ankles[1])
	gait.set_shader_parameter("guard",twist)
	gait.set_shader_parameter("press",bend)
