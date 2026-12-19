extends RefCounted
## Broad ashlar centre and narrower flanking courses, with edge wear in metres.
const Land = preload("res://world/terrain/land.gd")
const Kit = preload("res://world/mesh_kit.gd")
const Palette = preload("res://world/materials/palette.gd")
var rng := RandomNumberGenerator.new()
var surface := Kit.new()
const WIDTHS := [-2.65,-2.31,-1.66,-0.81,0.81,1.66,2.31,2.65]

func build(parent: StaticBody3D) -> void:
	rng.seed = 1615
	for col in range(WIDTHS.size()-1):
		var z := -6.04
		var rim := (col==0 or col==6)
		while z < 76.0:
			var length := rng.randf_range(1.15,2.3) if rim else rng.randf_range(0.67,1.37)
			if col==3:
				length = rng.randf_range(1.1,1.68)
			var seam := rng.randf_range(0.008,0.023)
			if z>72.0 and rng.randf()<.135:
				z += length
				continue
			_slab(WIDTHS[col]+seam*0.5,WIDTHS[col+1]-seam*0.5,z+seam,z+length,rim,col==3)
			z += length
	var mat := Palette.surface(preload("res://world/terrain/stone.gdshader"),{"stone":"rock_surface","patina":"lichen_rock"})
	var stones := surface.attach(parent,"SpiritWay",mat)
	stones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Keep the body on the top of the pavement without catching on individual seams.
	var tread := Kit.new()
	for row in range(-6,76):
		var a := Vector3(-2.65,Land.height(0,row)+0.029,row)
		var b := Vector3(-2.65,Land.height(0,row+1)+0.029,row+1)
		var across := Vector3.RIGHT*5.3
		tread.quad(a,b,b+across,a+across,Color.WHITE)
	Kit.collider(parent,Vector3.ZERO,tread.mesh().create_trimesh_shape())

func _slab(w: float,e: float,n: float,s: float,rim: bool,central: bool) -> void:
	var h := rng.randf_range(0.023,0.036)
	if n>72.:
		h -= rng.randf_range(.0,.034)
	if rim: h += 0.024
	var color := Color(rng.randf_range(0.21,0.87),rng.randf(),0.81 if not central else 1.0)
	var outline := PackedVector2Array()
	var cut := 0.082 if rim else 0.042
	for corner in [Vector2(w,n),Vector2(w,s),Vector2(e,s),Vector2(e,n)]:
		var ix := -1 if corner.x==e else 1
		var iz := -1 if corner.y==s else 1
		var a: Vector2 = corner+Vector2(ix*rng.randf_range(0.009,cut),0)
		var b: Vector2 = corner+Vector2(0,iz*rng.randf_range(0.009,cut))
		outline.append(a if ix==iz else b)
		outline.append(b if ix==iz else a)
	var middle := Vector2((e+w)*0.5,(s+n)*0.5)
	var start := surface.verts.size()
	var norm := Vector3(0,1.0,(Land.height(0,n)-Land.height(0,s))/(s-n)).normalized()
	surface.point(Vector3(middle.x,Land.height(0,middle.y)+h,middle.y),norm,color,Vector2((e-w)*0.5,(s-n)*0.5))
	for j in outline.size():
		var u := outline[j]
		var a := Vector3(u.x,Land.height(0,u.y)+h+rng.randf_range(-0.004,0.004),u.y)
		var diff := (u-middle).normalized()
		var out := Vector3(diff.x,0,diff.y)
		var width := rng.randf_range(0.012,0.026)
		surface.point(a-out*width,norm,color,Vector2.ONE*width)
		var v := color
		v.b *= 0.72
		surface.point(a-Vector3.UP*width,(norm+out*0.55).normalized(),v,Vector2.ZERO)
		v.b *= 0.35
		surface.point(a-Vector3.UP*0.09,out,v,Vector2.ZERO)
		var i := start+1+j*3
		var k := start+1+((j+1)%outline.size())*3
		surface.faces.append_array(PackedInt32Array([start,k,i]))
		surface.indices(i,i+1,k+1,k)
		surface.indices(i+1,i+2,k+2,k+1)
