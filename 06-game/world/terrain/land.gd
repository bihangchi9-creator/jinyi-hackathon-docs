extends RefCounted
## The level, planting and water use the same continuous height function.
const WATER := 1.45
const LIMIT := 111
const BLUFF := 26.0
const POND := Vector2(28,18)
const SPRING := Vector2(-9.4,83.35)

static func basin(x: float, z: float) -> float:
	if z>64.:
		var hollow := Vector2(x-SPRING.x+.44*sin(.51*z),z-SPRING.y+.37*sin(.73*x))
		return (hollow/Vector2(9.92,7.33)).length()+.056*sin(x*.89+z*.75)
	var u := (x-POND.x+sin(z*0.18)*2.4)/17.0
	var v := (z-POND.y)/27.0
	return sqrt(u*u+v*v)+0.04*sin(0.54*x+0.27*z)+0.045*cos(0.46*z)

static func height(x: float, z: float) -> float:
	var edge := maxf(absf(x), absf(z))
	var wav := sin(0.22*x+0.1*z)*0.66+sin(0.33*z-0.12*x)*0.43+cos(0.66*x+0.27*z)*0.14
	var h := 4.0*(1.0-smoothstep(-12.0,61.0,z))
	var hills := smoothstep(4.3,23.0,absf(x))*(wav+2.3+sin(0.072*z-0.063*x)*2.0)
	h += hills+smoothstep(0.0,3.0,absf(x))*0.35*wav*smoothstep(5.0,11.0,absf(x))
	h += (BLUFF-7.6)*exp(-pow((x-49.0)/15.0,2)-pow((z+43.0)/28.0,2))
	h += 7.0*exp(-pow((x+55.0)/13.0,2)-pow((z-9.0)/19.0,2))
	var yard := maxf(absf(x)-27.0,absf(z+39.0)-23.0)
	h = lerpf(4.0, h, smoothstep(0.5,12.5,yard))
	var pond := basin(x,z)
	if z<64. and pond < 1.42:
		var bed := WATER-1.7*(1.-smoothstep(.21,.87,pond))-0.48+0.16*wav+smoothstep(0.64,1.05,pond)*0.75
		var bank := lerpf(maxf(h,1.88),h,smoothstep(1.14,1.42,pond))
		h = lerpf(bed,bank,smoothstep(1.0,1.35,pond))
	if absf(z-30.) < 4.0:
		var bank_end := minf(absf(x-14.),absf(x-46.))
		var weight := (1.-smoothstep(0.2,2.5,bank_end))*(1.-smoothstep(1.4,3.95,absf(z-30.)))
		h = lerpf(h,1.89,weight)
	if edge>65.:
		# A broken rock scarp surrounds the basin. Round the four corners and
		# keep the near rim low enough for the folded ranges to show beyond it.
		var shoulder := maxf(.0,29.-absf(absf(x)-absf(z)))
		var sweep := sin(x*.064+z*.038)+.56*cos(z*.095-x*.028)
		var ridge := edge+shoulder*shoulder/116.+2.28*sweep
		h += smoothstep(71.,93.,ridge)*(4.+1.87*wav+1.61*sweep)
		var band := smoothstep(88.,93.,ridge)
		h = lerpf(h,8.4+1.45*sweep+.32*wav,band)
		var scarp := smoothstep(91.,98.,ridge+.44*wav)
		var fold := sin(.089*x+.053*z+.8*sweep)*1.93
		h += scarp*(16.1+fold+cos(z*.126-x*.033))
	if z>64. and pond<1.49:
		var shore := WATER-1.51*(1.-smoothstep(.19,.89,pond))-.49+.12*wav+smoothstep(.61,1.07,pond)*.87
		h = lerpf(shore,h,smoothstep(.96,1.49,pond))
	# Ease out of the pool on a traversable shoulder rather than the eroded lip.
	if x< -13. and x> -30. and z>69. and z<86.:
		var u := clampf((-x-13.)/9.,.0,1.)
		var line := 73.7+6.3*u-.28*maxf(0.,-x-22.)
		var target := 1.56+.395*(-x-13.)+.16*wav
		var soft := smoothstep(13.,15.,-x)*(1.-smoothstep(24.,30.,-x))
		h = lerpf(h,target,soft*(1.-smoothstep(1.55,4.85,absf(z-line))))
	if absf(x)<5.2 and z>66. and z<79.:
		var tread := 1.43*smoothstep(69.,78.,z)
		var strength := (1.-smoothstep(2.7,5.2,absf(x)))*(1.-smoothstep(76.,79.,z))
		h = lerpf(h,tread,strength)
	if x>34. and z<1.:
		# A shoulder on the bluff follows the last three bends. Blend the grade into
		# both flanks of the ridge instead of adding a separate walkable plane.
		var u := -z
		if u<43.:
			var center := 46.+.30*(u-12.)
			if u<12.: center = 46.+(12.-u)*.62
			if u>22.: center = 49.+7.*(u-22.)/11.
			if u>33.: center = 56.-.7*(u-33.)
			var approach := 5.17+.49*u
			var mask := (1.-smoothstep(.85,6.2,absf(x-center)))*smoothstep(.0,10.,u)
			h = lerpf(h,approach,mask)
		h = lerpf(BLUFF,h,smoothstep(4.45,12.6,Vector2(x-49.,z+43.).length()))
	if z < -43. and z > -77. and x > 14. and x < 57.:
		h = _north_grade(x,z,h)
	if z> -15. and z<4. and absf(x)<14.4:
		var weight := (1.-smoothstep(10.94,14.4,absf(x)))*(1.-smoothstep(-5.99,4.,z))
		var landing := 3.46+clampf((-z-12.)*.5,.0,1.)*.54
		h = lerpf(h,landing,weight)
	if absf(x)<4.5 and z > -16.1:
		h += smoothstep(3.1,4.5,absf(x))*wav*0.06
	return h

# Spread the rise across the whole north turn. The old lip of the summit
# made two triangles steeper than the controller can climb in reverse.
static func _north_grade(x: float, z: float, h: float) -> float:
	var slope := Vector2(11.,23.).normalized()
	var delta := Vector2(x-38.,z+66.)
	var along := delta.dot(slope)
	var width := absf(delta.cross(slope))
	var blend := smoothstep(1.8,10.,along)*(1.-smoothstep(21.,23.,along))
	blend *= 1.-smoothstep(1.95,6.2,width)
	# Ease the last two metres to the flat ground under the timber platform.
	var run := maxf(0.,21.05-along)
	var rise := .782*(run-1. if run>=2. else run*run*.25)
	h = lerpf(h,BLUFF-rise,blend)
	# Lift the approach at the previous bend, keeping the slope crossable.
	var bank := absf(z+66.-(x-38.)*.18)
	return h+1.34*exp(-pow((x-32.)/4.5,2))*(1.-smoothstep(2.,6.,bank))

const WEST_PATH := [Vector2(-2,51),Vector2(-14,41),Vector2(-23,36),Vector2(-24,23),Vector2(-33,12),Vector2(-38,1),Vector2(-34,-15),Vector2(-38,-26),Vector2(-35,-33),Vector2(-26,-33)]
const EAST_PATH := [Vector2(2,35),Vector2(6,30),Vector2(14,30),Vector2(46,30),Vector2(52,21),Vector2(54,1),Vector2(46,-12),Vector2(49,-22),Vector2(56,-33),Vector2(49,-43)]
const RETURN_PATH := [Vector2(49,-43),Vector2(43,-55),Vector2(38,-66),Vector2(16,-70),Vector2(-15,-69),Vector2(-36,-63),Vector2(-40,-48),Vector2(-35,-33)]

const GLEN_PATH := [Vector2(-1.5,73),Vector2(-13,73.7),Vector2(-22,80),Vector2(-33,76),Vector2(-37,66),Vector2(-41,53),Vector2(-33,43),Vector2(-23,36)]

const NORTH_PATH := [Vector2(0,-61),Vector2(0,-65),Vector2(.91,-69.52)]
const WELLS := [Vector2(-20.5,-37.3),Vector2(23.23,-38.8),Vector2(19.9,-57.88),Vector2(-19.41,-57.72)]
const WIDTH := 2*LIMIT+1
static var path_grid := PackedFloat32Array()

static func _prepare_paths() -> void:
	path_grid.resize(WIDTH*WIDTH)
	path_grid.fill(8.0)
	for trail in [WEST_PATH,EAST_PATH,RETURN_PATH,GLEN_PATH]:
		for j in range(1,trail.size()):
			var a: Vector2 = trail[j-1]
			var b: Vector2 = trail[j]
			for z in range(floori(minf(a.y,b.y))-7,ceili(maxf(a.y,b.y))+8):
				for x in range(floori(minf(a.x,b.x))-7,ceili(maxf(a.x,b.x))+8):
					var p := Vector2(x,z)
					var near := Geometry2D.get_closest_point_to_segment(p,a,b)
					var index := (z+LIMIT)*WIDTH+x+LIMIT
					path_grid[index] = minf(path_grid[index],p.distance_to(near))

static func path_distance(x: float, z: float) -> float:
	if path_grid.is_empty():
		_prepare_paths()
	if absf(x)>=LIMIT or absf(z)>=LIMIT:
		return 8.0
	var ix := floori(x)
	var iz := floori(z)
	var i := (iz+LIMIT)*WIDTH+ix+LIMIT
	var u := lerpf(path_grid[i],path_grid[i+1],x-ix)
	var v := lerpf(path_grid[i+WIDTH],path_grid[i+WIDTH+1],x-ix)
	return lerpf(u,v,z-iz)

static func trail_distance(x: float, z: float) -> float:
	var d := path_distance(x,z)
	if z> -73. and z< -59. and absf(x)<6.:
		var point := Vector2(x,z)
		for i in 2:
			d = minf(d,point.distance_to(Geometry2D.get_closest_point_to_segment(point,NORTH_PATH[i],NORTH_PATH[i+1])))
	return d

static func in_court(x: float, z: float) -> bool:
	return absf(x)<27.6 and z<-15.55 and z>-62.6

static func is_road(x: float, z: float) -> bool:
	return (absf(x)<2.67 and z>-16.0 and z<76.0) or (absf(x)<10.78 and z> -15.6 and z< -5.96)

## Interpolate the exact two triangles from Valley's metre grid for surface dressing.
static func floor_height(x: float, z: float) -> float:
	var u := floorf(x)
	var v := floorf(z)
	var xw := x-u
	var zw := z-v
	var h := lerpf(height(u,v),height(u+1.,v+1.),minf(xw,zw))
	var corner := height(u+1.,v) if xw>zw else height(u,v+1.)
	return h+absf(xw-zw)*(corner-height(u,v))

static func on_ledge(x: float,z: float) -> bool:
	if x<41. or x>54. or z> -31. or z< -44.: return false
	var p := Vector2(x-49.,z+43.).rotated(-PI/9.)
	return p.y>1.8 and p.y<10.4 and absf(p.x)<(1.86 if p.y<4.8 else 3.36)
