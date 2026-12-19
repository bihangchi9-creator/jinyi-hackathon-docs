extends RefCounted
## Batch structural solids and geometry by finish. All points are local to a replaceable scene.
const Kit = preload("res://world/mesh_kit.gd")
const Finish = preload("res://world/architecture/courtyard.gdshader")
const Grain = preload("res://world/architecture/grain.tres")
enum { STONE, LACQUER, BRASS, PLASTER, TILE, BRICK, PAVING, POLYCHROME, PAPER, CLOTH, COFFER, HARDWOOD, FRESCO, END_TILE }
const LABELS := ["Limestone","Lacquer","Gilt","Plaster","Pantile","Brick","Flags","Paint","Paper","Lantern","Coffers","Chestnut","Fresco","TileFaces"]
const WHITE := Color("afa389")
const GREY := Color("7f7c74")
const RED := Color("973429")
const DARK := Color("59241b")
const WALL := Color("a53f3a")
const GOLD := Color("d59f52")
const GLAZE := Color("bc7b28")
const TEAL := Color("657864")
const BLUE := Color("445450")
const AZURE := Color("789179")
const PALE := Color("f1d195")
const TIMBER := Color("70402a")
const PAVERS := Color("837e73")
var body: Node3D
var parts: Array[RefCounted] = []
var detail: Array[RefCounted] = []
var origin := Vector3.ZERO
var frame := Basis.IDENTITY

func _init(parent: Node3D):
	body = parent
	for i in LABELS.size():
		parts.append(Kit.new())
		detail.append(Kit.new())

func flush() -> void:
	for i in LABELS.size():
		var main: Kit = parts[i]
		var near: Kit = detail[i]
		if main.verts.is_empty() and near.verts.is_empty():
			continue
		var material := ShaderMaterial.new()
		material.shader = Finish
		material.set_shader_parameter("grain", Grain)
		material.set_shader_parameter("finish", i)
		if not main.verts.is_empty():
			main.attach(body, LABELS[i], material)
		if not near.verts.is_empty():
			var node := near.attach(body,LABELS[i]+"Detail",material)
			node.visibility_range_end = 56.0
			node.visibility_range_end_margin = 5.0
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func local(p := Vector3.ZERO, yaw := 0.0) -> void:
	origin = p
	frame = Basis(Vector3.UP,yaw)

func at(v: Vector3) -> Vector3:
	return origin + frame*v

func box(m: int, p: Vector3, size: Vector3, c: Color, rotation := Basis.IDENTITY, near := false) -> void:
	var target: Kit = detail[m] if near else parts[m]
	target.box(at(p),size,c,frame*rotation)

func block(m: int, p: Vector3, size: Vector3, c: Color, rotation := Basis.IDENTITY) -> void:
	box(m,p,size,c,rotation)
	solid(p,size,rotation)

func solid(p: Vector3, size: Vector3, rotation := Basis.IDENTITY) -> void:
	Kit.solid(body,at(p),size,frame*rotation)

func column_solid(p: Vector3, radius: float, h: float) -> void:
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = h
	Kit.collider(body,at(p+Vector3.UP*h*.5),cylinder)

func rod(m: int, a: Vector3, b: Vector3, r: float, s: float, c: Color, sides := 10, near := false) -> void:
	var target: Kit = detail[m] if near else parts[m]
	target.rod(at(a),at(b),r,s,c,sides)

func beam(m: int, a: Vector3, b: Vector3, w: float, h: float, c: Color, near := false) -> void:
	var x := (b-a).normalized()
	var z := x.cross(Vector3.UP if absf(x.y) < 0.995 else Vector3.BACK).normalized()
	box(m,(a+b)*.5,Vector3(a.distance_to(b),h,w),c,Basis(x,z.cross(x),z),near)

func band(m: int, p: Vector3, profile: PackedVector2Array, c: Color, sides: int, near := false) -> void:
	# Revolve a profile given in (radius, height).
	var target: Kit = detail[m] if near else parts[m]
	for i in profile.size()-1:
		var a := profile[i]
		var b := profile[i+1]
		var normal := Vector2(b.y-a.y,a.x-b.x).normalized()
		var base := target.verts.size()
		for j in sides+1:
			var t := TAU*j/sides
			var radial := Vector3(cos(t),0,sin(t))
			var n := radial*normal.x + Vector3.UP*normal.y
			target.point(at(p)+a.x*radial+Vector3.UP*a.y,n,c,Vector2(t*a.x,a.y))
			target.point(at(p)+b.x*radial+Vector3.UP*b.y,n,c,Vector2(t*b.x,b.y))
			if j < sides:
				var k := base+j*2
				target.indices(k,k+1,k+3,k+2)
