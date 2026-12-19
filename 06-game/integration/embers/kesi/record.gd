extends RefCounted
## A folded study board in the present. Both sheets use the same projection.
## A damaged sample and the player's woven reconstruction share a weft.
## Only the tracing is printed. The two pieces sit proud of the paper.
const K = preload("res://world/architecture/study.gd")
const Sample = preload("res://integration/embers/sample.gd")
const SIZE := Vector2(.428,.428*.819/.708)
const PAPER := Vector2(.66,.76)
const CENTRE := Vector2(.348,-.019)
const LEVEL := .0056
const INK = preload("res://integration/embers/kesi/record.gdshader")
const CLOTH = preload("res://integration/embers/kesi/relic.gdshader")

static func build(board: Node3D) -> MeshInstance3D:
	for side in [-1.,1.]:
		var page := K.new()
		var x: float = side*CENTRE.x
		for i in 4:
			var uv := Vector2([0,1,1,0][i],[0,0,1,1][i])
			var p := (uv-Vector2(.5,.5))*PAPER
			page.point(Vector3(x+p.x,LEVEL,p.y),Vector3.UP,Color.WHITE,uv)
		page.indices(0,3,2,1)
		var mat := ShaderMaterial.new()
		mat.shader = INK
		mat.set_shader_parameter("paper",PAPER)
		mat.set_shader_parameter("dimensions",SIZE)
		mat.set_shader_parameter("sheet_centre",CENTRE.y)
		mat.set_shader_parameter("plate",Sample.DYE)
		mat.set_shader_parameter("emblem",Sample.FIRE)
		mat.set_shader_parameter("diagram",side>0.)
		mat.set_shader_parameter("scorch",Sample.SCAR)
		page.attach(board,"Drawing" if side>0. else "Backing",mat)
	var remnant := K.pivot(board,"Relic",Vector3(-CENTRE.x,LEVEL,CENTRE.y))
	var silk := ShaderMaterial.new()
	silk.shader = CLOTH
	silk.set_shader_parameter("plate",Sample.DYE)
	silk.set_shader_parameter("emblem",Sample.FIRE)
	silk.set_shader_parameter("scorch",Sample.SCAR)
	var net := K.new()
	const M := 92
	const N := 105
	for j in N+1:
		for i in M+1:
			var uv := Vector2(i/float(M),j/float(N))
			var p := surface(uv)
			var warp := surface(uv+Vector2(0.,.002))-surface(uv-Vector2(0.,.002))
			var pick := surface(uv+Vector2(.002,0.))-surface(uv-Vector2(.002,0.))
			var id := net.verts.size()
			net.point(p,warp.cross(pick).normalized(),Color.WHITE,uv)
			if i and j:
				net.indices(id-M-2,id-1,id,id-M-1)
	var old_piece := net.attach(remnant,"Silk",silk)
	_ends(remnant)
	var new_silk := ShaderMaterial.new()
	new_silk.shader = CLOTH
	new_silk.set_shader_parameter("plate",Sample.DYE)
	new_silk.set_shader_parameter("emblem",Sample.FIRE)
	new_silk.set_shader_parameter("reconstruction",true)
	var piece := MeshInstance3D.new()
	piece.mesh = old_piece.mesh
	piece.material_override = new_silk
	piece.name = "TheReturnedWeft"
	piece.extra_cull_margin = .58
	board.add_child(piece)
	return piece

# Register the far selvedge first. An arc of constant warp length rolls
# onto the page under the fingers. Use the very same arc in the shader.
static func lay(piece:MeshInstance3D,t:float) -> Vector3:
	var entry := 1.-smoothstep(.43,1.52,t)
	var corner := 1.-smoothstep(1.17,2.41,t)
	var k := 2.55*corner
	piece.position = Vector3(CENTRE.x,LEVEL+.0007,CENTRE.y)+Vector3(.294,.114,.514)*entry
	piece.rotation.y = .244*entry
	piece.material_override.set_shader_parameter("curl",k)
	var point := surface(Vector2(.911,.975))
	if k>.001:
		var along := point.z+.2475
		point.z = -.2475+sin(along*k)/k
		point.y += (1.-cos(along*k))/k
	return piece.to_global(point)


static func surface(uv: Vector2) -> Vector3:
	var x := uv.x
	var y := uv.y
	var m := (uv-Vector2(.5,.5))*SIZE
	var edge := smoothstep(.81,1.,x)
	var corner := smoothstep(1.63,2.,1.-x+y)
	var ripple := sin(x*23.+1.6*y)+.7*sin(x*57.-y*4.)
	var h := .0028+.0007*ripple+.00036*sin(97.*y+.23*x)
	h += .0039*edge*(1.+.81*sin(y*28.))+.009*corner
	# Two flattened fold lines still hold a little height.
	h += .0027*exp(-pow((x-.36-.006*sin(18.*y))*55.,2.))
	h += .0019*exp(-pow((y-.664-.004*sin(12.*x))*76.,2.))
	m.x += (.00042+.00153*edge)*sin(67.*y)
	m.y += .00103*sin(34.*x)+.00047*ripple-.0021*corner
	return Vector3(m.x,h,m.y)

static func _ends(remnant: Node3D) -> void:
	var ends := K.new()
	var rand := RandomNumberGenerator.new()
	rand.seed = 2993
	for i in 166:
		# The cut ends follow the warp. A few loose pairs curl onto the card.
		var u := (i+.33)/166.
		var dir := -1. if i%3==1 else 1.
		if u>.86 and dir>0.:
			continue
		var pin := surface(Vector2(u,.5+.5*dir))
		var length := .0022+.004*rand.randf()+.010*pow(rand.randf(),6.)
		var bias := rand.randf_range(-.004,.004)
		var mid := pin+Vector3(bias*.24,-.0001,dir*length*.46)
		var end := pin+Vector3(bias,.00048-pin.y,dir*length)
		var shade := Color("9f7d4b").lerp(Color("45392e"),rand.randf()*.85)
		ends.rod(pin,mid,.00078,.00056,shade,4,false)
		ends.rod(mid,end,.00056,.00017,shade,4,false)
	ends.attach(remnant,"LooseWarps",K.finish(.037))
