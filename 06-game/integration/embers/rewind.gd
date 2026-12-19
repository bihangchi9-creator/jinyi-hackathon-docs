extends RefCounted
## The first collapse, sampled as a function of a single spindle position.
## The denser portion around contact gives the viewer time to see the ceramic
## come back together while the splinter and embers follow the same clock.
const Incident = preload("res://integration/embers/incident.gd")
const DAWN := .805
const TIMES := [0.,.227,.335,.46,.624,.711,.761,DAWN,1.]
# The gust is zero. Negative time is the tea walk.
const INCIDENT := [Incident.END_AT+1.69,Incident.END_AT,14.74,13.33,12.458,9.13,4.56,0.,-3.38]
const MARKS := [0.,.16,.296,.382,.46,.54,.626,.735,.795,.866,.934,1.]
const EYES := [
	Vector3(.08,1.34,3.952),Vector3(.629,1.816,3.302),Vector3(2.798,1.288,2.953),
	Vector3(3.581,.692,2.107),Vector3(3.734,.549,1.969),Vector3(3.845,1.034,1.809),
	# Pass north of the inner post. The southern arc cleared the eye itself
	# while blocking the long view between the lamp and the tea table.
	Vector3(3.798,1.52,1.714),Vector3(2.778,1.598,.983),Vector3(1.907,1.676,.784),
	Vector3(.943,1.717,1.57),Vector3(.737,1.651,2.523),Vector3(.24,1.61,2.81)]
const AIMS := [
	Vector3(.06,1.87,-.212),Vector3(.52,2.87,-.14),Vector3(2.84,.72,.968),
	Vector3(3.164,.128,1.063),Vector3(3.27,.151,1.04),Vector3(3.24,.567,.852),
	Vector3(2.9,1.156,.19),Vector3(2.152,1.237,-.119),Vector3(.346,1.194,-.424),
	Vector3(-1.875,.994,-.078),Vector3(-.41,1.047,.727),Vector3(-.57,1.06,.79)]
const FOV := [69.,71.,63.,53.,49.,51.,51.,55.,58.,62.,66.,67.]
var time := 0.
var actor_time := 0.
var fall_time := 0.
var by_screen:=false

static func contact() -> float:
	return remap(Incident.IMPACT,INCIDENT[2],INCIDENT[3],TIMES[2],TIMES[3])

func seek(u: float) -> void:
	var i := clampi(TIMES.bsearch(u)-1,0,TIMES.size()-2)
	time = lerpf(INCIDENT[i],INCIDENT[i+1],inverse_lerp(TIMES[i],TIMES[i+1],u))
	actor_time = minf(time,Incident.END_AT)
	fall_time = maxf(0.,time-Incident.END_AT)

func lens(s: Node3D, u: float) -> void:
	var i := clampi(MARKS.bsearch(u)-1,0,MARKS.size()-2)
	var w := inverse_lerp(MARKS[i],MARKS[i+1],u)
	var a := _spline(EYES,i,w)
	var b := _spline(AIMS,i,w)
	var settle := smoothstep(.401,.454,u)*(1.-smoothstep(.582,.67,u))
	if settle>0.:
		var hub: Vector3 = s.offering.lamp.to_global(Vector3.UP*.189)
		b = b.lerp(s.to_local(hub),settle*.89)
	s.aim(a,b,lerpf(FOV[i],FOV[i+1],smoothstep(.0,1.,w)))

func _spline(points: Array,i: int,w: float) -> Vector3:
	var before := maxi(0,i-1)
	var after := mini(MARKS.size()-1,i+2)
	var key: float = MARKS[i]
	return points[i].cubic_interpolate_in_time(points[i+1],points[before],points[after],w,
		MARKS[i+1]-key,MARKS[before]-key,MARKS[after]-key)

func anchor(stage: Node3D, u: float) -> Vector3:
	var source: Vector3 = stage.beam.global_position+Vector3(.11,-.194,.223)
	var target: Vector3 = stage.offering.shards.global_position+Vector3.UP*.11
	var lamp: Vector3 = stage.offering.lamp.to_global(Vector3(0,.216,.119))
	source = source.lerp(target,smoothstep(.087,.283,u))
	source = source.lerp(lamp,smoothstep(.416,.489,u))
	var end: Vector3 = stage.woman.right.to_global(Vector3(-.017,-.016,-.105))
	source = source.lerp(end,smoothstep(.661,.794,u))
	return source.lerp(stage.tea.cup.global_position,smoothstep(.864,.961,u))


# Same eye height, tea and end tangent each time. Only the object which
# catches the guard's eye changes. Leave the player's first rewind intact.
func return_lens(s:Node3D,u:float) -> void:
	var n:int=s.m.coming
	# The partition genuinely hides the window. Match cut under the rising
	# beam to the inside of the paper, then back to the same hand at tea.
	# No second viewport, player movement or change to the event clock.
	var window:bool=n==3 and u>=.181 and u<.822 and not s.m.hud.reduce
	var cut:bool=window!=by_screen
	by_screen=window
	if window:
		var west:Vector3=s.West.WINDOW
		var travel:=smoothstep(.181,.822,u)
		var eye:=west+Vector3(.63-.46*travel,-.37+.23*travel,2.52-.68*travel)
		var point:=west+Vector3(.42,.48-.77*travel,.03)
		s.aim(eye,point,64.-7.*travel)
		if cut: s.base.reset_physics_interpolation()
		return
	var settle:=smoothstep(.66,.982,u)
	var reach:=smoothstep(.14,.58,u)*(1.-smoothstep(.67,.92,u))
	var from:=Vector3(.102,1.37,3.78)
	if n==5: from=Vector3(.268,1.178,3.54)
	var pos:=from.lerp(s.START+Vector3.UP*1.61,smoothstep(.03,.944,u))
	var focus:=Vector3(.03,1.97,-.03).lerp(Vector3(.0,4.45,.38),smoothstep(.02,.28,u))
	var detail:Vector3=s.WOMAN+Vector3(.0,1.17,.0)
	match n:
		2: detail=Vector3(-3.36,.84,-.64)
		3: detail=Vector3(-5.26,1.57,-2.15)
		4: detail=Vector3(.151,.044,2.83)
		5: detail=Vector3(-.11,.825,1.34)
	if s.m.hud.reduce:
		pos=s.START+Vector3.UP*1.61
		focus=Vector3(-.57,1.23,.79)
		reach*=.19
	else:
		# Slip inside the western post for the cloth. Return by the
		# tiled threshold when the footsteps become significant.
		match n:
			2: pos+=Vector3(.34,-.16,-1.99)*reach
			4: pos+=Vector3(-.29,.14,1.33)*reach
			5: pos+=Vector3(.19,-.354,-.57)*reach
	focus=focus.lerp(detail,smoothstep(.202,.591,u))
	focus=focus.lerp(Vector3(-.57,1.06,.79),settle)
	s.aim(pos,focus,67.-reach*(3. if s.m.hud.reduce else 8.))
	if cut: s.base.reset_physics_interpolation()
