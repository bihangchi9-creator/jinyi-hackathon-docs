extends RefCounted
## Reposition existing fallen leaves, keeping their colour and orientation on the new ground.
## The 1 m spatial bins are only queried at a real footfall. Idle frames do no physics queries.
const Land = preload("res://world/terrain/land.gd")
const LIMIT := 32
class Leaf:
	var origin: Vector3
	var mesh: MultiMesh
	var index: int
	var start: Transform3D
	var end: Transform3D
	var arc: float
	var spin: float
	var time: float
	var duration: float

var bins := {}
var flight: Array[Leaf] = []
var rng := RandomNumberGenerator.new()
var displaced := 0

func _init() -> void:
	rng.seed = 36091

func register(mesh: MultiMesh, index: int, xf: Transform3D, bank: Vector3) -> void:
	var leaf := Leaf.new()
	leaf.index = index
	leaf.mesh = mesh
	leaf.origin = bank
	leaf.start = xf
	_store(leaf)

func _store(leaf: Leaf) -> void:
	var at := leaf.start.origin+leaf.origin
	var tile := Vector2i(floori(at.x),floori(at.z))
	if not bins.has(tile): bins[tile] = []
	bins[tile].append(leaf)

func stir(at: Vector3, speed: float, heading: Vector3, landing: bool, space: PhysicsDirectSpaceState3D) -> void:
	var pressure := 1. if landing else clampf(speed/6.4,.16,1.)
	var radius := .23+.29*pressure
	var budget := mini(9 if landing else 6,LIMIT-flight.size())
	var drift := heading*.31+Vector3(.057,0,-.019)
	for z in range(floori(at.z-radius),floori(at.z+radius)+1):
		for x in range(floori(at.x-radius),floori(at.x+radius)+1):
			var key := Vector2i(x,z)
			if not bins.has(key): continue
			var batch: Array = bins[key]
			for i in range(batch.size()-1,-1,-1):
				if budget<=0: return
				var leaf: Leaf = batch[i]
				var pos := leaf.start.origin+leaf.origin
				var offset := pos-at
				if offset.length_squared()>radius*radius: continue
				offset.y = 0.
				var push := drift+offset.normalized()*rng.randf_range(.22,.42)
				var target := pos+push*(pressure+.22)
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*.23,target+Vector3.UP*.23,5))
				if not hit.is_empty(): continue
				hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(target+Vector3.UP*.31,target-Vector3.UP*.41,1|16))
				if hit.is_empty() or hit.normal.y<.67: continue
				if hit.position.y<Land.WATER and Land.basin(target.x,target.z)<1.04: continue
				var axis: Vector3 = hit.normal
				var turn := Basis(Quaternion(leaf.start.basis.y.normalized(),axis))
				leaf.end = Transform3D(Basis(axis,rng.randf_range(-2.8,2.8))*turn*leaf.start.basis,hit.position+axis*(.028 if Land.in_court(target.x,target.z) else .012)-leaf.origin)
				leaf.arc = (.06+pressure*.31)*rng.randf_range(.55,1.)
				leaf.spin = rng.randf_range(-1.9,1.9)
				leaf.duration = sqrt(8.*leaf.arc/8.6)
				leaf.time = 0.
				batch.remove_at(i)
				flight.append(leaf)
				displaced += 1
				budget -= 1

func advance(dt: float) -> void:
	for i in range(flight.size()-1,-1,-1):
		var leaf := flight[i]
		leaf.time += dt
		var t := clampf(leaf.time/leaf.duration,0.,1.)
		var xf := leaf.start.interpolate_with(leaf.end,t*(2.-t))
		xf.basis = xf.basis.rotated(Vector3.RIGHT,leaf.spin*sin(PI*t))
		xf.origin.y += 4.*leaf.arc*t*(1.-t)
		leaf.mesh.set_instance_transform(leaf.index,xf)
		if t>=1.:
			leaf.start = leaf.end
			flight.remove_at(i)
			_store(leaf)
