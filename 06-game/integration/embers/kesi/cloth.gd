extends RefCounted
## Front beam, woven cloth and two continuous sets of warp from the fell
## through the heddles to the back beam. Each radius here is a bundle of silk.
const K = preload("res://world/architecture/study.gd")
const Frame = preload("res://integration/embers/kesi/frame.gd")
const Sample = preload("res://integration/embers/sample.gd")
const Tools = preload("res://integration/embers/kesi/tools.gd")
const Stock = preload("res://integration/embers/kesi/joinery.gd")
const BED := Frame.BED
const FELL := Frame.FELL
var silk := ShaderMaterial.new()
var warp := ShaderMaterial.new()
var weft := ShaderMaterial.new()
var strand: MeshInstance3D
var threads: MeshInstance3D
var loose_ends: MeshInstance3D

func build(parent: Node3D) -> void:
	silk.shader = preload("res://integration/embers/kesi/silk.gdshader")
	silk.set_shader_parameter("plate",Sample.DYE)
	silk.set_shader_parameter("emblem",Sample.FIRE)
	warp.shader = preload("res://integration/embers/kesi/warp.gdshader")
	weft.shader = preload("res://integration/embers/kesi/weft.gdshader")
	_sheet(parent)
	_threads(parent)
	_interrupted(parent)
	_return_path(parent)

func rest(kit: Tools) -> void:
	# Scale-independent contact shade measured on the cloth in local metres.
	var pieces := PackedVector4Array()
	for item in kit.spare:
		var a: Vector3 = item.position
		var b: Vector3 = item.transform*(Vector3.RIGHT*Tools.LENGTH)
		pieces.append(Vector4(a.x,a.z,b.x,b.z))
	var p := kit.comb.position
	var q := kit.comb.transform*(Vector3.FORWARD*.171)
	pieces.append(Vector4(p.x,p.z,q.x,q.z))
	silk.set_shader_parameter("tools",pieces)

func _sheet(parent: Node3D) -> void:
	var work := K.new()
	const M := 142
	const N := 98
	const FRONT := Frame.FRONT
	for j in N+57:
		var d := lerpf(FELL,FRONT,minf(1.,float(j)/N))
		var theta := maxf(0.,j-N)*.09
		var roll := Vector3(0,BED-Frame.BEAM+cos(theta)*Frame.BEAM,d+sin(theta)*Frame.BEAM)
		for i in M+1:
			var u := Frame.HALF*(float(i)*2./M-1.)
			var v := d+theta*Frame.BEAM
			var idx := work.verts.size()
			var drift := .0008*sin(279.*v)*smoothstep(.342,.354,absf(u))
			work.point(roll+Vector3.RIGHT*(u+drift),Vector3(0,cos(theta),sin(theta)),Color.WHITE,Vector2(u,v))
			if i and j:
				work.indices(idx-M-2,idx-1,idx,idx-M-1)
	var panel := work.attach(parent,"Kesi",silk)
	panel.extra_cull_margin = .13

func _threads(parent: Node3D) -> void:
	var warp_lines := K.new()
	var ties := K.new()
	for j in 274:
		var x := Frame.HALF*(float(j)*2./274.-1.)
		var up := j%2==0
		var peak_z := Frame.REED+.026-(.0 if up else .113)
		var peak := Frame.RISE*(1. if up else -.74)
		var path := PackedVector3Array()
		path.append(Vector3(x,BED,Frame.REAR))
		path.append(Vector3(x,BED+peak,peak_z))
		for k in 16:
			var t := (k+1)/16.
			path.append(Vector3(x,BED+(1.-t)*peak,lerpf(peak_z,FELL,t)))
		var pigment := Color("caac80") if up else Color("947152")
		pigment = pigment.darkened(.071+.063*cos(7.*j))
		if j<3 or j>=271:
			pigment = Stock.BLUE
		warp_lines.cord(path,.000596 if up else .000647,pigment,4)
		# Bare ends are visible in the burned portion and through unfinished picks.
		if x>.0:
			var stop := FELL+.206+.213*absf(sin(j*.104))+.047*cos(j*.68)
			warp_lines.rod(Vector3(x,BED-.006,FELL),Vector3(x+.002*sin(j*11.),BED-.009,stop),.00048,.00037,pigment.darkened(.413),4,false)
		if not j%3:
			var start := Vector3(x,BED+.00081,FELL)
			ties.rod(start,start+Vector3.RIGHT*.0073,.00092,.00089,Stock.BRAID.lightened(.16*sin(j*12.)),5,false)
	threads = warp_lines.attach(parent,"TwoSheds",warp)
	threads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ties.attach(parent,"WorkedEdge",Stock.coat(Stock.Coat.TWINE))

func _return_path(parent: Node3D) -> void:
	var line := K.new()
	for i in 97:
		for j in 9:
			var a := j*TAU/8.
			var p := line.verts.size()
			line.point(Vector3(i/96.,cos(a),sin(a)),Vector3.UP,Stock.SCARLET,Vector2(i/96.,a))
			if j and i:
				line.indices(p-10,p-1,p,p-9)
	strand = line.attach(parent,"LocalReturn",weft)
	strand.extra_cull_margin = 1.4
	strand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _interrupted(parent: Node3D) -> void:
	# Short returns at the broken colour boundary. Some ends double back,
	# others fray at the last warp. Keep the loose red hair above the ground.
	var g := K.new()
	for i in 33:
		var z := .127+.00414*i
		var x := .04+.008*floorf((z-.148)*32.)
		var tint := Color("9a2e17") if i%6<4 else Color("b88342")
		var distance := .0031+.0038*(1.+cos(i*2.62))
		if i%7==3:
			distance+=.017
		var path := PackedVector3Array()
		for j in 11:
			var t := j*.1
			var u := t if i%3 else sin(PI*t)
			var h := .0019+.0007*sin(12.*t+i*4.)+.0021*u
			var off := .0013*sin(4.*t+.37*i)*u+.00214*t
			if i%7==3:
				off += .012*sin(6.*t)*t
			path.append(Vector3(x-.0046+distance*u,BED+h,z+off))
		g.cord(path,.00059 if i%3 else .00073,tint,6)
		if i%3:
			for j in 3:
				var d := Vector3(.0016+.0007*j,.00056*j,.001*(j-1))
				g.rod(path[-1],path[-1]+d,.00029,.00008,tint,4,false)
	loose_ends = g.attach(parent,"ShortReturns",Stock.coat(Stock.Coat.TWINE))

func present(burn: float,complete: bool,working: bool,clock: float,nose: Vector3,pad: Vector3,draw: float,strain: float,shake: float) -> void:
	loose_ends.visible = not complete and burn<.68
	silk.set_shader_parameter("scorch",burn)
	silk.set_shader_parameter("done",float(complete))
	silk.set_shader_parameter("work",float(working))
	strand.visible = working
	if not working:
		warp.set_shader_parameter("lift",0.)
		warp.set_shader_parameter("quiver",0.)
		silk.set_shader_parameter("tremor",0.)
		return
	silk.set_shader_parameter("bamboo",nose)
	silk.set_shader_parameter("draw",draw)
	silk.set_shader_parameter("touch",pad)
	var tilt := Basis.from_euler(Tools.TILT)
	silk.set_shader_parameter("thumb",nose+tilt*Tools.PINCH)
	silk.set_shader_parameter("time",clock)
	silk.set_shader_parameter("tremor",shake)
	warp.set_shader_parameter("nose",nose)
	warp.set_shader_parameter("pad",pad)
	warp.set_shader_parameter("time",clock)
	warp.set_shader_parameter("lift",strain)
	warp.set_shader_parameter("quiver",shake)
	weft.set_shader_parameter("eye",nose+tilt*Tools.NOSE)
	weft.set_shader_parameter("taut",strain)
	weft.set_shader_parameter("time",clock)
	weft.set_shader_parameter("vibration",shake)
