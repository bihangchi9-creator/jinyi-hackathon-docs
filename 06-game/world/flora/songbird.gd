extends MeshInstance3D
## One animated draw per bird. The CPU drives navigation and rhythm. Joint
## transforms, feathers, folded wings and tucked feet are evaluated on the GPU.
const Route = preload("res://world/flora/flyway.gd")
const BODY_HEIGHT := .126
const UP := Vector3.UP
var perch: Vector3
var route: Route
var rest_yaw := 0.
var phase := 0.
var beat := 0.
var heading := 0.
var roll := 0.
var delay := 0.
var distance := 0.
var landing := INF
var airborne := false
var _elapsed := 0.
var _gain := 0.
var _return_gate := 0.
var _step := 0.

func perch_at(p: Vector3, place: int, index: int, order: float, scale_factor: float) -> void:
	scale = Vector3.ONE * scale_factor
	perch = p + UP * BODY_HEIGHT * scale_factor
	position = perch
	extra_cull_margin = .48
	phase = (1.5 + index*2.4 + place*.91)
	beat = phase
	rest_yaw = sin(phase)*1.43
	heading = rest_yaw
	delay = float(index)*.073 + .025*cos(phase)
	route = Route.new(place,perch,order,phase/TAU)
	feed(0.,.016)

func feed(clock: float, dt: float) -> void:
	var f := clock*(3.7+.75*cos(phase)) + phase
	var tilt := pow(maxf(0.,sin(f)),5.) * smoothstep(-.86,.2,sin(f*.41+.82))
	var turn := .72*sin(f*.61) + .17*sin(f*1.64)
	var target := rest_yaw + .18*sin(f*.25)
	heading = lerp_angle(heading,target,1.-exp(-dt*3.2))
	rotation = Vector3(0.,heading,0.)
	set_instance_shader_parameter("pose", Vector4(beat,0.,0.,tilt))
	set_instance_shader_parameter("glance", turn*(1.-tilt))

func lift_off(intruder: Vector3) -> void:
	airborne = true
	_elapsed = -maxf(.0,delay)*smoothstep(3.7,5.65,intruder.distance_to(perch))
	distance = 0.
	landing = INF
	_return_gate = route.approach + route.circumference*.5
	_step = 2.8
	_gain = 1.0
	beat = 1.1
	route.prepare(intruder)
	set_instance_shader_parameter("glance",0.)

func wing(dt: float, territory_clear: bool, returning_player: bool) -> void:
	_elapsed += dt
	if _elapsed < 0.:
		return
	if landing < INF:
		var remain := route.span+landing-distance
		if returning_player and remain < 17.:
			distance = route.turn_back(position,remain)
			landing = INF
			_return_gate = route.approach + route.circumference*.5
			_elapsed = .17
			_step = 4.2
			return
		if remain < .014:
			airborne = false
			position = perch
			roll = .0
			return
		_step = lerpf(.85,route.speed,smoothstep(.04,5.6,remain))
	else:
		_step = lerpf(_step,route.speed,1.-exp(-dt*3.5))
	distance += dt*_step
	if distance >= _return_gate and landing == INF:
		if territory_clear:
			landing = _return_gate
		else:
			_return_gate += route.circumference
	var remaining := route.span+landing-distance
	var pt := route.fly(distance,landing)
	var tangent := route.fly(distance+.12,landing) - route.fly(distance-.12,landing)
	var spread := smoothstep(.01,.16,_elapsed) * smoothstep(.01,.42,remaining)
	var strong := 1.0-smoothstep(1.4,4.,_elapsed)
	var gliding := smoothstep(-.58,.75,sin(_elapsed*2.44 + phase))
	_gain = maxf(strong,lerpf(.08,.89,gliding))
	_gain = maxf(_gain,1.-smoothstep(.1,2.5,remaining))
	beat = fmod(beat+TAU*dt*(4.3+strong*1.9+.38*sin(phase)),TAU)
	var lift := .026*_gain*spread*sin(beat+.61)
	position = pt + UP*lift
	var pitch := atan2(tangent.y,Vector2(tangent.x,tangent.z).length())
	_face(tangent,clampf(pitch*.72,-.43,.59)*spread,dt)
	set_instance_shader_parameter("pose", Vector4(beat,spread,_gain,0.))

func sweep(clock: float, index: int, dt: float) -> void:
	# Large, continuous loops reveal a pair of forked tails over the valley.
	var a := clock*.226-.9-index*.046
	var h := sin(a*4.+index)*1.9
	var pos := Vector3(57.*sin(a)+1.3*index,28.+h+index*.63,14.-39.*cos(a)+index*1.3)
	var move := Vector3(57.*cos(a),7.6*cos(a*4.+index),39.*sin(a))
	var power := smoothstep(-.45,.77,sin(clock*2.36+index*2.05))
	beat = fmod(beat+TAU*dt*(6.25+.3*index),TAU)
	position = pos
	_face(move,move.normalized().y*.73,dt)
	set_instance_shader_parameter("pose", Vector4(beat,1.,power,.0))

func _face(tangent: Vector3, pitch: float, dt: float) -> void:
	var desired := atan2(-tangent.x,-tangent.z)
	var step := wrapf(desired-heading,-PI,PI)
	heading += step*(1.-exp(-dt*16.))
	var lean := clampf(step*5.2,-.61,.61)
	roll = lerpf(roll,lean,1.-exp(-dt*8.))
	rotation = Vector3(pitch,heading,roll)
