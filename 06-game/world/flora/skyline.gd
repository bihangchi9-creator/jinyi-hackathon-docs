extends Node3D
## Distant cypresses along the broken ridgeline. No flat horizon card.
const Branch = preload("res://world/flora/branch_mesh.gd")
const Land = preload("res://world/terrain/land.gd")
const SPRAYS = preload("res://world/flora/sprays.gdshader")
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 1166
	var leaves := ShaderMaterial.new()
	leaves.shader = SPRAYS
	leaves.set_shader_parameter("sprays",preload("res://world/flora/texture/sprays.png"))
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("352f24")
	bark.roughness = .93
	var trees := [_pine(.86,bark,leaves),_pine(1.26,bark,leaves)]
	for side in 4:
		for j in 4:
			var batches := [[],[]]
			for k in 76:
				var q := rng.randf_range(-103.,103.)
				var u := rng.randf_range(-102.+51.*j,-51.+51.*j)
				var r := rng.randf_range(95.,110.)
				var p := Vector2(u,r).rotated(side*PI*.5)
				var h := Land.height(p.x,p.y)
				var width := rng.randf_range(.48,1.22)
				var group := sin(u*.19+side*3.)*.5+.5
				var size := clampf(width*.63+group*.28+.20+q*.0018,.41,1.28)
				var frame := Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(width,size,width))
				batches[k%2].append(Transform3D(frame,Vector3(p.x,h-1.65,p.y)))
			for model in 2:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = trees[model]
				mm.instance_count = batches[model].size()
				for i in mm.instance_count:
					mm.set_instance_transform(i,batches[model][i])
				var fringe := MultiMeshInstance3D.new()
				fringe.multimesh = mm
				fringe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(fringe)

func _pine(aspect: float,bark: Material,leaves: Material) -> ArrayMesh:
	var tree := ArrayMesh.new()
	var stem := Branch.new()
	var canopy := Branch.new()
	stem.wood([Vector3(0,-.6,0),Vector3(.04,4.,.3),Vector3(-.4,8.,.1),Vector3(-.3,11.,.2)],
		[.53,.33,.20,.031],6,.14,.14,0.,0)
	stem.add_surface(tree,bark)
	for j in 29:
		var r := j*2.399
		var f := j/29.
		var axis := Vector3(cos(r),0.,sin(r))
		var w := axis.cross(Vector3.UP)
		var y := 2.3+f*6.5
		var tilt := aspect*(2.61-1.69*f*f)
		var shade := .45+f*.36
		var ray := axis*tilt+Vector3.UP*rng.randf_range(2.43,4.25)
		var breadth := w*rng.randf_range(3.66,5.28)*aspect*(1.-.43*f)
		var bend := Vector3.UP*.19+axis*.45
		canopy.spray(Vector3(-.4*f,y,.05),ray,breadth,bend,Color(.67,.81,.61)*shade,j%3,0)
	canopy.add_surface(tree,leaves)
	return tree
