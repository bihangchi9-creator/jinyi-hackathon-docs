extends RefCounted
## Old split flagstones on the north shoulder. The capsule follows the graded
## earth underneath. Individual tread faces are also sampled by the foot rig.
const Land = preload("res://world/terrain/land.gd")
const Kit = preload("res://world/mesh_kit.gd")
const Palette = preload("res://world/materials/palette.gd")
const ORIGIN := Vector2(38,-66)
const FIRST := 9.50
const DEPTH := .265
const COUNT := 40
var rng := RandomNumberGenerator.new()
var stones := Kit.new()
var uphill := Vector3(11,0,23).normalized()
var right := uphill.cross(Vector3.UP)
var widths := PackedVector2Array()

func build(parent: Node3D) -> void:
	rng.seed = 47025
	for i in COUNT:
		var t := FIRST + i*DEPTH
		var size := 1.07+.085*sin(1.36*t)-.17*absf(cos(PI*i/COUNT))
		var sway := .089*sin(.84*t)
		var left := -size+sway+rng.randf_range(-.11,.11)
		var end := size+sway+rng.randf_range(-.11,.11)
		widths.append(Vector2(left,end))
		var front := t+rng.randf_range(-.021,.021)
		var bank := ORIGIN+Vector2(uphill.x,uphill.z)*(t+DEPTH)
		var y := Land.floor_height(bank.x,bank.y)+rng.randf_range(.009,.025)
		if rng.randf() < .49:
			var crack := rng.randf_range(-.49,.49)
			_block(front,y,left,crack-.008)
			_block(front,y+rng.randf_range(-.008,.012),crack+.008,end)
		else:
			_block(front,y,left,end)
	var stone := Palette.surface(preload("res://world/terrain/granite.gdshader"),
			{"granite":"rock_surface","lichen":"lichen_rock","strata":"aerial_rocks_02"})
	var flight := stones.attach(parent,"NorthSteps",stone)
	var support := StaticBody3D.new()
	support.name = "Treads"
	support.collision_layer = 16
	support.collision_mask = 0
	flight.add_child(support)
	Kit.collider(support,Vector3.ZERO,flight.mesh.create_trimesh_shape())

func contains(pos: Vector3) -> bool:
	var v := pos-Vector3(ORIGIN.x,0.,ORIGIN.y)
	var i := floori((uphill.dot(v)-FIRST)/DEPTH)
	if i<0 or i>=widths.size():
		return false
	var u := right.dot(v)
	return u>=widths[i].x and u<=widths[i].y

func _block(front: float, y: float, left: float, end: float) -> void:
	var points: Array[Vector2] = []
	var back := front+DEPTH+.059
	var mid := (left+end)*.5
	var cut := rng.randf_range(.035,.087)
	points.append(Vector2(left+cut,front+.01))
	points.append(Vector2(mid,front+rng.randf_range(.004,.034)))
	points.append(Vector2(end-cut*.72,front))
	points.append(Vector2(end,front+.067))
	points.append(Vector2(end-.008,back))
	points.append(Vector2(left+.026,back))
	points.append(Vector2(left,front+cut*.9))
	var base := Vector3(ORIGIN.x,y,ORIGIN.y)
	var center := right*mid+uphill*(front+.168)
	var tint := rng.randf_range(.67,1.15)
	var start := stones.verts.size()
	stones.point(base+center-Vector3.UP*.014,Vector3.UP,Color(tint,.5,.5),Vector2.ZERO)
	for j in points.size():
		var p := points[j]
		var position := right*p.x+uphill*p.y
		var v := position-center
		var out := (right*v.dot(right)*.29+uphill*v.dot(uphill)).normalized()
		var bevel := rng.randf_range(.018,.039)
		var top := base+position+Vector3.UP*(.026*absf(p.x)+rng.randf_range(-.012,.012))
		stones.point(top-out*bevel,Vector3.UP,Color(tint,.5,.5),Vector2.ZERO)
		stones.point(top-Vector3.UP*bevel,(out+Vector3.UP*.57).normalized(),Color(tint*.88,.5,.5),Vector2.ZERO)
		stones.point(top-Vector3.UP*.33,out,Color(tint*.33,.5,.5),Vector2.ZERO)
		var a := start+1+j*3
		var b := start+1+(j+1)%points.size()*3
		stones.faces.append_array(PackedInt32Array([start,b,a]))
		stones.indices(a,a+1,b+1,b)
		stones.indices(a+1,a+2,b+2,b+1)
