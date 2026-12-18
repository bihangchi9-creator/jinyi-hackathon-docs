extends StaticBody3D
const Land = preload("res://world/terrain/land.gd")
const Kit = preload("res://world/mesh_kit.gd")
const Palette = preload("res://world/materials/palette.gd")
const Pavers = preload("res://world/terrain/paving.gd")
const SIDE := Land.LIMIT*2+1
var steps := preload("res://world/terrain/north_steps.gd").new()

func _ready() -> void:
	var surface := Kit.new()
	var heights := PackedFloat32Array()
	heights.resize(SIDE*SIDE)
	for iz in SIDE:
		for ix in SIDE:
			heights[iz*SIDE+ix] = Land.height(ix-Land.LIMIT,iz-Land.LIMIT)
	for iz in SIDE:
		var z := float(iz-Land.LIMIT)
		for ix in SIDE:
			var x := float(ix-Land.LIMIT)
			var i := iz*SIDE+ix
			var h := heights[i]
			var dx := heights[i-int(ix>0)] - heights[i+int(ix<SIDE-1)]
			var dz := heights[i-SIDE*int(iz>0)] - heights[i+SIDE*int(iz<SIDE-1)]
			var normal := Vector3(dx,2.0,dz).normalized()
			var road := absf(x) if z > -16.0 and z < 76.0 else 99.0
			var path := minf(road-1.9,Land.trail_distance(x,z))
			var damp := (1.-smoothstep(Land.WATER+0.1,Land.WATER+0.55,h))*(1.-smoothstep(1.,1.28,Land.basin(x,z)))
			var masks := Color(1.-smoothstep(0.4,2.0,path),damp,1.-smoothstep(0.54,0.84,normal.y))
			surface.point(Vector3(x,h,z),normal,masks,Vector2(x,z))
			if ix < SIDE-1 and iz < SIDE-1:
				surface.indices(i,i+SIDE,i+SIDE+1,i+1)
	var mat := Palette.surface(preload("res://world/terrain/ground.gdshader"),
			{"litter":"forrest_ground_01","sand":"rock_path","cliffs":"aerial_rocks_02"})
	var visual := surface.attach(self,"Earth",mat)
	Kit.collider(self,Vector3.ZERO,visual.mesh.create_trimesh_shape())
	Pavers.new().build(self)
	steps.build(self)
