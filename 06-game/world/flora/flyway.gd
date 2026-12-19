extends RefCounted
## Terrain-following clearances, in world metres. Each bird accelerates along
## its own arc-length path, circles above the landmarks, then glides home.
const UP := Vector3.UP
const GUIDES := [
	[Vector3(0,3.8,33), Vector3(0,10.4,21), Vector3(0,24,7), 1.0],
	[Vector3(22,6.3,32.5), Vector3(31,12.7,21), Vector3(36,25.5,10), -1.0],
	[Vector3(-24.1,7.0,22), Vector3(-29.7,18.3,16), Vector3(-34,27.3,6), -1.0]
]

var home: Vector3
var launch := Curve3D.new()
var descent := Curve3D.new()
var anchor: Vector3
var ahead: Vector3
var side: Vector3
var reach: float
var speed: float
var approach: float
var span: float
var circumference: float
var phase: float
var _detour := Curve3D.new()
var _rejoin := -INF
var _boost := 0.

func _init(site: int, start: Vector3, order: float, variation: float) -> void:
	home = start
	phase = variation * TAU
	speed = 9.9 + variation*.9
	reach = 11.5 + order*.66
	circumference = TAU*reach
	var route: Array = GUIDES[site]
	ahead = ((route[2]-route[1]) as Vector3).slide(UP).normalized()
	side = ahead.cross(UP)*float(route[3])
	var b: Vector3 = route[0]+side*order*.97+UP*.24*order
	var c: Vector3 = route[1]+side*order*1.20+UP*.37*order
	var d: Vector3 = route[2]+side*order*1.50+UP*.58*order
	anchor = d + ahead*5.6 + side*6.6 + UP*3.8
	var far := anchor + ahead*2.0*reach
	var lift := (b-home).normalized()
	var glide := (c-home).normalized()
	var climb := (d-b).normalized()
	launch.bake_interval = .25
	launch.add_point(home, Vector3.ZERO,(lift + UP*.48)*1.8)
	launch.add_point(b,-glide*3.5,glide*4.0)
	launch.add_point(c,-climb*5.0,climb*4.3)
	launch.add_point(d,-climb*3.4,climb*2.8)
	launch.add_point(anchor,-side*4.6)
	approach = launch.get_baked_length()
	descent.bake_interval = .25
	descent.add_point(far,Vector3.ZERO,-side*10.)
	descent.add_point(d,ahead*11.,-climb*4.)
	descent.add_point(c,climb*5.,-climb*4.)
	descent.add_point(b,glide*4.,-glide*3.0)
	descent.add_point(home,(lift+UP*.21)*2.7)
	span = descent.get_baked_length()

func prepare(intruder: Vector3) -> void:
	_rejoin = -INF
	# Head-on approaches call for a steeper first wingbeat.
	var heading := (launch.get_point_position(1)-home).slide(UP).normalized()
	var bearing := (intruder-home).slide(UP).normalized()
	_boost = smoothstep(.24,.77,bearing.dot(heading))

func turn_back(current: Vector3, remaining: float) -> float:
	# The player doubled back after the flock committed to its descent.
	# Use the last clear section of this bird's own lane to wheel upward.
	_boost = 0.
	_rejoin = -INF
	var join := remaining + 6.7
	var target := fly(join,INF)
	var tangent := (fly(join+.2,INF)-target).normalized()
	var out := (home-current).slide(UP).normalized()*minf(1.2,remaining*.3)
	_detour.clear_points()
	_detour.add_point(current,Vector3.ZERO,out+UP*.55)
	_detour.add_point(current+side*.83+UP*1.42,-UP*.7,UP*.7)
	_detour.add_point(target,-tangent*2.5)
	_rejoin = join
	return join-_detour.get_baked_length()

func fly(distance: float, return_at: float) -> Vector3:
	if distance < _rejoin:
		return _detour.sample_baked(maxf(0.,_detour.get_baked_length()+distance-_rejoin), true)
	if distance <= approach:
		distance = maxf(distance,0.)
		var p := launch.sample_baked(distance, true)
		if _boost > 0. and distance < 9.:
			p.y += _boost*2.2*smoothstep(0.,1.96,distance)*(1.-smoothstep(1.96,9.,distance))
		var lean := sin((distance/approach)*PI)
		return p + side*(sin(distance*.34+phase)*.35*lean)
	if distance >= return_at:
		return descent.sample_baked(minf(span, distance-return_at), true)
	var orbit := (distance - approach) / reach
	var roll := sin(orbit)
	return anchor + ahead*(1.-cos(orbit))*reach + side*roll*reach + UP*roll*roll*sin(orbit*3.+phase)*1.35
