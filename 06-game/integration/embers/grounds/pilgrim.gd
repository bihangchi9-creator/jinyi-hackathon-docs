extends RefCounted
## Clip the route to the original, walkable ridge paths, the centre of
## the bridge and the three gates, even when the goal is beyond the yard.
const Land=preload("res://world/terrain/land.gd")
const NORTH:=Vector2(.0,-17.2)
const WEST:=Vector2(-25.,10.)
const SOUTH:=Vector2(.0,25.)
const OFFSET:=Vector2(.0,43.)
const GATES:=[NORTH,WEST,SOUTH]
var tracks:=AStar2D.new()
var knots:={}
var path:=PackedVector2Array()
var gate:=Vector2.ZERO

func _pin(v:Vector2) -> int:
	if not knots.has(v):
		var id:=tracks.get_available_point_id()
		tracks.add_point(id,v)
		knots[v]=id
	return knots[v]

func _link(points:Array,offset:=Vector2.ZERO) -> void:
	for i in range(1,points.size()):
		var a:Vector2=points[i-1]+offset
		var z:Vector2=points[i]+offset
		var n:=maxi(1,ceili(a.distance_to(z)*.62))
		var last:=_pin(a)
		for j in range(1,n+1):
			var next:=_pin(a.lerp(z,float(j)/n) if j<n else z)
			if next!=last and not tracks.are_points_connected(last,next): tracks.connect_points(last,next)
			last=next

func _init() -> void:
	for trunk in [Land.WEST_PATH,Land.RETURN_PATH,Land.GLEN_PATH,Land.NORTH_PATH,Land.EAST_PATH]:
		_link(trunk,OFFSET)
	_link([SOUTH,Vector2(0,27),Vector2(0,32),Vector2(0,73),Vector2(0,78),Vector2(0,94),Vector2(0,116),Vector2(-1.5,116)])
	_link([Vector2(0,78),Vector2(2,78)])
	_link([Vector2(0,73),Vector2(6,73)])
	_link([Vector2(0,94),Vector2(-2,94)])
	_link([Vector2(-1.5,116),Vector2(-8.49,116.49),Vector2(-8.34,121.18),Vector2(-9.4,126.35)])
	_link([NORTH,Vector2(0,-18)])
	_link([WEST,Vector2(-26,10)])
	_link([Vector2(16,-27),Vector2(.91,-26.52),Vector2(-15,-26)])
	_link([Vector2(0,59),Vector2(12.5,59),Vector2(24.5,58.3)])
	_link([Vector2(0,73),Vector2(0,59),Vector2(0,32)])
	_link([Vector2(0,78),Vector2(0,82.9),Vector2(-6.31,82.9)])

func trace(outside:Vector2,other:Vector2,both:bool,towards:bool) -> void:
	var from:=tracks.get_closest_point(outside)
	var best:=INF
	path.clear()
	for destination:Vector2 in ([other] if both else GATES):
		var to:=tracks.get_closest_point(destination)
		var route:=tracks.get_point_path(from,to)
		if route.is_empty(): continue
		var cost:=destination.distance_to(other)
		for i in range(1,route.size()): cost+=route[i-1].distance_to(route[i])
		if cost>=best: continue
		best=cost
		gate=destination
		path=route
	if outside.distance_to(other)<2.8 or best==INF:
		path.clear()
	elif path.size()>2:
		var simplified:=PackedVector2Array([path[0]])
		for i in range(1,path.size()-1):
			if path[i].distance_to(simplified[-1])>=6.4 or absf((path[i]-path[i-1]).angle_to(path[i+1]-path[i]))>.038:
				simplified.append(path[i])
		simplified.append(path[-1])
		path=simplified
	if towards: path.reverse()
