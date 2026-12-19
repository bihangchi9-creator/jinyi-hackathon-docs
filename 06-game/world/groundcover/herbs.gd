extends RefCounted
const Kit = preload("res://world/mesh_kit.gd")
var random := RandomNumberGenerator.new()
var geo := Kit.new()

func tuft(mat: Material) -> ArrayMesh:
	random.seed = 8174
	for i in 19:
		var a := random.randf()*TAU
		var ray := Vector3(cos(a),0,sin(a))
		var width := random.randf_range(0.005,0.017)
		var axis := Vector3(-sin(a),0,cos(a))*width
		var start := ray*random.randf_range(.006,.214)-Vector3.UP*.082
		var h := random.randf_range(.15,.435)
		var bend := random.randf_range(.06,.28)
		var b := start+ray*bend*.36+Vector3.UP*h*.65
		var tip := start+ray*bend+Vector3.UP*h
		var tint := Color("758138").lerp(Color("c6b55b"),random.randf())
		var normal := (Vector3.UP+ray*.52).normalized()
		var k := geo.verts.size()
		geo.point(start-axis,normal,tint.darkened(.78),Vector2(0,0))
		geo.point(start+axis,normal,tint.darkened(.73),Vector2(1,0))
		geo.point(b-axis*.51,normal,tint.darkened(.12),Vector2(0,.52))
		geo.point(b+axis*.51,normal,tint,Vector2(1,.52))
		geo.point(tip,Vector3.UP,tint.lightened(.12),Vector2(.5,1.))
		geo.faces.append_array(PackedInt32Array([k,k+1,k+2,k+3,k+2,k+1,k+3,k+4,k+2]))
	return geo.mesh(mat)

func plume(mat: Material) -> ArrayMesh:
	random.seed = 7154
	for i in 6:
		var a := random.randf()*TAU
		var ray := Vector3(cos(a),0,sin(a))
		var h := random.randf_range(.51,1.1)
		var start := ray*random.randf_range(.01,.21)-Vector3.UP*.08
		var end := start+ray*.21+Vector3.UP*h
		var head := (Vector3.UP+ray*.55).normalized()
		_leaf(start,end,.006,Color("97864c"),.0,.67)
		var tint := Color("bf9253").lerp(Color("eee5af"),random.randf())
		for j in 9:
			var root := end+head*(j*.015)
			var axis := Vector3(cos(j*2.4),0,sin(j*2.4))
			_leaf(root,root+head*.088+axis*.033,.013*(1.-0.048*j),tint,.75+j*.02,1.)
	return geo.mesh(mat)

func shrub(mat: Material) -> ArrayMesh:
	random.seed = 520
	for i in 11:
		var ray := Vector3.RIGHT.rotated(Vector3.UP,random.randf()*TAU)
		var span := ray*random.randf_range(.25,.62)+Vector3.UP*random.randf_range(.31,.85)
		var a := Vector3.DOWN*.12
		var c := a+span
		var b := a+span*.52+Vector3.UP*.09
		_leaf(a,b,.013,Color("6e5329"),0.,.34)
		_leaf(b,c,.008,Color("664825"),.34,.77)
		var shade := Color("465823").lerp(Color("918330"),random.randf())
		for j in range(2,13):
			var t := j/13.
			var center := a.lerp(b,t*2.) if t<.5 else b.lerp(c,t*2.-1.)
			for side in [-1.,1.]:
				var out := ray.rotated(Vector3.UP,side*random.randf_range(.7,1.7))
				var length := random.randf_range(.095,.20)
				var tip := center+out*length+Vector3.UP*random.randf_range(-.015,.102)
				var tone := shade.lerp(Color("acbb55"),.55*t*t)
				_leaf(center,tip,random.randf_range(.018,.047),tone,t*.74,t)
	return geo.mesh(mat)

func _leaf(a: Vector3,b: Vector3,width: float,tone: Color,root: float,tip: float) -> void:
	var along := (b-a).normalized()
	var side := along.cross(Vector3.UP).normalized()*width
	var mid := a.lerp(b,.44)+Vector3.UP*(width*.49)
	var norm := (Vector3.UP+along*.48).normalized()
	var k := geo.verts.size()
	geo.point(a,norm,tone.darkened(.44),Vector2(.5,root))
	geo.point(mid-side,norm,tone.darkened(.18),Vector2(0,root*.6+tip*.4))
	geo.point(b,norm,tone.lightened(.07),Vector2(.5,tip))
	geo.point(mid+side,norm,tone,Vector2(1,root*.6+tip*.4))
	geo.indices(k,k+1,k+2,k+3)
