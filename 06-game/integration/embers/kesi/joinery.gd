extends "res://world/architecture/study.gd"
## Construction stock for the small horizontal loom. Grain follows each
## individual mortise and stave. The bevel keeps a coloured worn arris.
const GRAIN = preload("res://integration/embers/kesi/patina.gdshader")
const ELM := Color("825033")
const WOOD := Color("64341f")
const END := Color("442418")
const BAMBOO := Color("be8346")
const PEAR := Color("98572c")
const LACQUER := Color("713222")
const BRAID := Color("bc955d")
const BRONZE := Color("a16a36")
const GLINT := Color("d69f54")
const VERDIGRIS := Color("486457")
const SILK := Color("ddbb83")
const SCARLET := Color("a12117")
const BLUE := Color("1c474b")
const ACROSS := Vector3.RIGHT
const ALONG := Vector3.BACK
enum Coat { TIMBER, BRASS, TWINE, BONE, ENAMEL }

static func coat(kind: Coat = Coat.TIMBER) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = GRAIN
	mat.set_shader_parameter("kind",int(kind))
	return mat

static func align_with(axis: Vector3) -> Basis:
	return Basis(Quaternion(Vector3.UP,axis.normalized()))

# X/Y/Z are section width / running length / depth in the timber's own frame.
# Roll each edge by 45 degrees, including the ends. UV follows the perimeter.
func stave(p: Vector3, size: Vector3, tint: Color, axis := Vector3.UP, radius := .004) -> void:
	var basis := align_with(axis)
	var half := size*.5
	var r := minf(radius,.49*minf(half.x,minf(half.y,half.z)))
	var seed_ := fmod(absf(p.x*21.+p.z*7.+p.y*39.),6.)
	var low := -half.y
	var high := half.y
	for j in 4:
		var lip := j==0 or j==3
		var h: float = [low,low+r,high-r,high][j]
		var w := half.x-(r*.68 if lip else 0.)
		var d := half.z-(r*.68 if lip else 0.)
		var bevel := r*(.66 if lip else 1.)
		var ends := PackedVector2Array([Vector2(w,d-bevel),Vector2(w-bevel,d),Vector2(-w+bevel,d),
			Vector2(-w,d-bevel),Vector2(-w,-d+bevel),Vector2(-w+bevel,-d),Vector2(w-bevel,-d),Vector2(w,-d+bevel)])
		var run := seed_
		for k in 9:
			if k>0:
				run+=ends[k%8].distance_to(ends[k-1])
			var a := ends[k%8]
			var b := ends[(k+7)%8]
			var c := ends[(k+1)%8]
			var side := (a-b).normalized().lerp((c-a).normalized(),.5)
			var n := Vector3(side.y,0,-side.x).normalized()
			if lip:
				n = (n+Vector3.UP*signf(h)*1.21).normalized()
			var main := Vector3(a.x,h,a.y)
			var tint2 := tint.lightened(.09 if lip else .0)
			tint2.a = .49 if lip else .97
			var i := verts.size()
			point(p+basis*main,basis*n,tint2,Vector2(run,h+seed_))
			if j>0 and k>0:
				indices(i-10,i-1,i,i-9)
		if lip:
			var top := verts.size()
			for a in ends:
				point(p+basis*Vector3(a.x,h,a.y),basis.y*signf(h),tint.darkened(.094),a+Vector2.ONE*seed_)
			for k in range(1,7):
				if j==0:
					faces.append_array(PackedInt32Array([top,top+k+1,top+k]))
				else:
					faces.append_array(PackedInt32Array([top,top+k,top+k+1]))

func timber(a: Vector3, b: Vector3, w: float, d: float, tint: Color, bevel := .003) -> void:
	stave(a.lerp(b,.5),Vector3(w,a.distance_to(b),d),tint,b-a,bevel)

# Rotary-cut stock, rolled lips and small relief cuts, along any axle.
func turned(origin: Vector3, axis: Vector3, profile: Array, tint: Color, sides := 28) -> void:
	var rows := []
	for pair in profile:
		rows.append(Vector3(pair[1],pair[0],pair[1]))
	loft(rows,origin,tint,align_with(axis),0.,sides)

func binding(p: Vector3, axis: Vector3, radius: float, width: float, count: int, tint: Color, sides := 19) -> void:
	var basis := align_with(axis)
	for i in count:
		var shade := tint.darkened(.074*(1.+sin(i*47.)))
		var travel := PackedVector3Array()
		for j in sides+1:
			var t := float(j)/sides
			var theta := TAU*t
			travel.append(p+basis*Vector3(radius*cos(theta),(i+t-count*.5)*width,radius*sin(theta)))
		cord(travel,width*.547,shade,5)

func peg(p: Vector3, axis: Vector3, radius := .009, tint := END) -> void:
	turned(p,axis,[[-.009,radius],[.001,radius],[.003,radius*.87],[.0033,.0002]],tint,15)
