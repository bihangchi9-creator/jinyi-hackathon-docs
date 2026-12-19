extends RefCounted
## Map and field point to the same next bend. The ink trail is sampled
## from real solid bodies, including screens, furniture and the railings.
const Land = preload("res://world/terrain/land.gd")
const GRID := Rect2i(-68,-48,137,117)
const STEP := .4
const CROSS := [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
const APPROACH := {"tea":Vector2(-2.72,3.31),"vista":Vector2(0.,9.4),"lamp":Vector2(3.14,1.65),"loom":Vector2(19.6,11.92),"robe":Vector2(22.32,11.59),"drape":Vector2(-4.4,.62),
	"woman":Vector2(-3.24,1.01),"gate":Vector2(-7.4,.21),"wind":Vector2(-7.46,-5.91),
	"window":Vector2(-7.46,-2.56),"south":Vector2(0.,3.53),"brazier":Vector2(-11.56,-5.95),
	"man":Vector2(5.04,-1.35),"book":Vector2(2.68,3.06),"self":Vector2(-.26,2.96),
	"archive":Vector2(-.21,9.25),"guard":Vector2(1.11,9.39),"steps":Vector2(2.21,18.19)}
var ways:=preload("res://integration/embers/grounds/pilgrim.gd").new()
var grid:=AStarGrid2D.new()
var query:=PhysicsShapeQueryParameters3D.new()
var trail:=PackedVector2Array()
var m:Node3D
var signature:=""
var march:=0
var last:=Vector2.INF
var dest:=""
var next:=Vector3.ZERO
var length:=0.
var abroad:=false
var memo:=""
var built:=false
var limit:=GRID
var ticks:=0.

func _init(owner_node:Node3D) -> void:
	m=owner_node
	grid.region=GRID
	grid.cell_size=Vector2.ONE*STEP
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var shape:=CapsuleShape3D.new()
	shape.radius=.414
	shape.height=1.32
	query.shape=shape
	query.collision_mask=5

static func height(p:Vector2) -> float:
	var x:=absf(p.x)
	if p.y>=11. and p.y<=17.4 and (x<3.72 or absf(x-8.33)<1.86):
		return -.5*(p.y-11.)
	if x>=16. and x<=22.4 and absf(p.y+6.)<2.05:
		return -.5*(x-16.)
	if x<=16. and absf(p.y)<=11.: return 0.
	if p.x>=14. and p.x<=46. and absf(p.y-73.)<1.38:
		return 1.89+2.25*(1.-pow((p.x-30.)/16.,2.))-7.2
	if x<=27.4 and absf(p.y-4.)<=23.5: return -3.18
	return Land.floor_height(p.x,p.y-43.)-7.2

func _scan() -> void:
	var sig: String = ("modern"+m.state if m.state in ["today","protect","after"] else ("last" if m.ledger.data.n==4 else ("open" if m.bridged else "hall")))
	var door: String="free" if m.studio.court.opened_once else "latched"
	if sig!=signature or memo!=door:
		limit=GRID if not built else Rect2i(-27,-14,55,31)
		signature=sig
		memo=door
		march=limit.position.y
		last=Vector2.INF
	if march>=limit.end.y: return
	var space:=m.get_world_3d().direct_space_state
	var final_row:=mini(march+(6 if built else 5),limit.end.y)
	for row in range(march,final_row):
		for col in range(limit.position.x,limit.end.x):
			var cell:=Vector2i(col,row)
			var point:=Vector2(cell)*STEP
			# Clearance above the slope also ignores the carved centre relief.
			var here:=Vector3(point.x,height(point)+.986,point.y)
			query.transform=Transform3D(Basis.IDENTITY,m.to_global(here))
			var block:=not space.intersect_shape(query,1).is_empty()
			if absf(point.x)<.74 and point.y>=3.45 and point.y<=5.94:
				block=false
			grid.set_point_solid(cell,block)
	march=final_row
	if march>=limit.end.y:
		built=true
		last=Vector2.INF
		# Favour a hand's breadth beyond the required capsule clearance.
		for row in range(limit.position.y+1,limit.end.y-1):
			for col in range(limit.position.x+1,limit.end.x-1):
				var cell:=Vector2i(col,row)
				if grid.is_point_solid(cell): continue
				var weight:=1.
				for offset:Vector2i in CROSS:
					if grid.is_point_solid(cell+offset):
						weight=1.48
						break
				grid.set_point_weight_scale(cell,weight)

func _walkable(p:Vector2) -> Vector2i:
	var cell:=Vector2i((p/STEP).round()).clamp(GRID.position,GRID.end-Vector2i.ONE)
	if not grid.is_point_solid(cell): return cell
	var best:=INF
	var edge:=cell
	for i in range(-5,6):
		for j in range(-5,6):
			var at:=cell+Vector2i(i,j)
			var dist:=p.distance_squared_to(Vector2(at)*STEP)
			if dist<best and GRID.has_point(at) and not grid.is_point_solid(at):
				edge=at
				best=dist
	return edge

func _line(a:Vector2,b:Vector2) -> bool:
	var n:=maxi(1,ceili(a.distance_to(b)*5.))
	for i in range(1,n):
		var k:=Vector2i((a.lerp(b,float(i)/n)/STEP).round())
		if not GRID.has_point(k) or grid.is_point_solid(k): return false
	return true

static func outside(p:Vector2) -> bool:
	return absf(p.x)>27.34 or p.y<-19.38 or p.y>27.36

func step(key:String,dt:float) -> void:
	_scan()
	ticks+=dt
	var pos:Vector3=m.to_local(m.player.global_position)
	var p:=Vector2(pos.x,pos.z)
	abroad=outside(p)
	if key=="":
		dest=""
		trail.clear()
		return
	if key==dest and (last.distance_to(p)<.61 and key not in ["woman","man","lamp","self"] or ticks<.28): return
	dest=key
	last=p
	ticks=0.
	var object:Vector3=m.inquiry.spots[key]
	var target:=Vector2(object.x,object.z)
	var mobile:bool=key in ["woman","man"] or key=="lamp" and m.ledger.data.moved
	var approach:Vector2=target if mobile else APPROACH.get(key,target)
	trail=PackedVector2Array([p])
	var remote:=outside(target)
	var source:=p
	if abroad:
		ways.trace(p,target,remote,false)
		trail.append_array(ways.path)
		source=ways.gate if not remote else approach
	elif remote:
		ways.trace(target,p,false,true)
		approach=ways.gate
	if built and source.distance_to(approach)>1.:
		var path:=grid.get_point_path(_walkable(source),_walkable(approach))
		var i:=0
		while i<path.size()-1:
			var j:=mini(i+33,path.size()-1)
			while j>i+1 and not _line(path[i],path[j]):
				j-=1
			if trail[-1].distance_to(path[j])>.33: trail.append(path[j])
			i=j
	elif source.distance_to(approach)>.65:
		trail.append(approach)
	if remote and not abroad: trail.append_array(ways.path)
	trail.append(target)
	length=0.
	for j in range(1,trail.size()): length+=trail[j-1].distance_to(trail[j])
	var index:=1
	while index<trail.size()-1 and p.distance_to(trail[index])<1.2:
		index+=1
	var bend:=trail[index]
	next=object if index==trail.size()-1 or p.distance_to(target)<2.25 else Vector3(bend.x,height(bend)+.75,bend.y)
