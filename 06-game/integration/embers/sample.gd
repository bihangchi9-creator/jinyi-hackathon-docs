extends MeshInstance3D
## Two animated grips support the same fire chapter the player weaves.
const K = preload("res://world/architecture/study.gd")
const Wrist = preload("res://player/wrist.gd")
const FIRE = preload("res://integration/embers/brocade/fire.svg")
const DYE = preload("res://integration/embers/kesi/kesi_dye.png")
const SCAR := 1.
const HEM_LIMIT := .026
const HEM := Vector3(-4.791,.031,-.792)
const SPREAD := Vector3(-.233,.0,.156)
var blouse := Color("a3241d")
var silk := ShaderMaterial.new()
var woman: Node3D
var hand: Wrist
var upper: MeshInstance3D
var lower: MeshInstance3D
var dominant := Vector3.ZERO
var other := Vector3.ZERO
var progress := 0.
var lowering := 0.
var compression := 0.
var selvedge:=Vector3.ZERO
var contact: MeshInstance3D

func build(actor: Node3D) -> void:
	name = "WovenTrial"
	woman = actor
	contact = K.shadow(get_parent(),Vector3(-4.541,.024,-.847),Vector2(1.265,1.14))
	contact.hide()
	var g := K.new()
	var w := 64
	var h := 49
	for y in h+1:
		for x in w+1:
			var uv := Vector2(float(x)/w,float(y)/h)
			var j := g.verts.size()
			g.point(Vector3(-3.7+uv.x,1.5-uv.y,-.25),Vector3.BACK,Color.WHITE,uv)
			if x>0 and y>0:
				g.indices(j-w-2,j-1,j,j-w-1)
	silk.shader = preload("res://integration/embers/sample.gdshader")
	silk.set_shader_parameter("plate",DYE)
	silk.set_shader_parameter("emblem",FIRE)
	silk.set_shader_parameter("paving",HEM_LIMIT)
	mesh = g.mesh(silk)
	extra_cull_margin = 3.
	hand = Wrist.new()
	woman.add_child(hand)
	hand.build(false,true)
	upper = woman.upper.duplicate() as MeshInstance3D
	woman.add_child(upper)
	lower = Wrist.sleeve(woman,blouse)
	active(false)

func active(on: bool) -> void:
	visible = on
	contact.hide()
	woman.left.visible = not on
	hand.visible = on
	upper.visible = on
	lower.visible = on

func _hold(pos: Vector3, far: bool, grip: float) -> void:
	var wrist: Wrist = hand if far else woman.right
	var sign_x := 1. if far else -1.
	var shoulder: Vector3 = woman.body.transform*Vector3(sign_x*.187,.416,.0)
	var reach := shoulder.direction_to(pos)
	var arm := minf(.567,shoulder.distance_to(pos))
	pos = shoulder+reach*arm
	wrist.position = pos
	var roll := sin(PI*smoothstep(.214,.615,progress))
	var palm_press := smoothstep(.63,.988,compression)
	var palm := Basis(Vector3.UP,PI)*Basis.from_euler(Vector3(-.11-.59*lowering+.124*roll+.39*palm_press,(-.26+.11*palm_press)*sign_x,(-.62+.37*compression+.142*roll+.205*palm_press)*sign_x))
	wrist.basis = palm*Basis.from_scale(Vector3(-sign_x,1.,1.))
	wrist.pose(1.,lerpf(grip,.122,palm_press),8.)
	if compression>.74:
		var low := INF
		for finger in wrist.form.ends:
			low = minf(low,to_local(finger.global_position).y)
		var target := HEM_LIMIT+.008-low
		var sink := minf(.089,maxf(0.,-target))*smoothstep(.74,.995,compression)
		var span_xz := Vector2(shoulder.x-pos.x,shoulder.z-pos.z).length_squared()
		var limit := shoulder.y-sqrt(maxf(.0,.589*.589-span_xz))
		pos.y = maxf(limit,pos.y+maxf(0.,target)-sink)
		wrist.position = pos
		reach = shoulder.direction_to(pos)
		arm = shoulder.distance_to(pos)
	var tuck := Vector3(.66*sign_x,-1.,-.43).slide(reach).normalized()
	var elbow := shoulder.lerp(pos,.493)+tuck*sqrt(maxf(.003,.296*.296-.25*arm*arm))
	K.stretch(upper if far else woman.upper,shoulder,elbow)
	K.stretch(lower if far else woman.lower,elbow,pos)

func pin() -> void:
	const HOLD := Vector3(-.017,-.022,-.121)
	dominant = to_local(woman.right.to_global(HOLD))
	other = to_local(hand.to_global(HOLD))
	silk.set_shader_parameter("near_pin",dominant)
	silk.set_shader_parameter("far_pin",other)
	if compression>.0:
		silk.set_shader_parameter("near_pad",to_local(woman.right.form.ends[1].global_position))
		silk.set_shader_parameter("far_pad",to_local(hand.form.ends[1].global_position))

func draw_edge(weight:float) -> void:
	# Only the free corner follows the keeper. Limit travel to the actual
	# length of the cloth from her grip, even high up during a gust.
	silk.set_shader_parameter("help",weight)
	if weight<=.0: return
	var corner:=Vector3(-4.694,.101,-.746)
	selvedge=dominant+dominant.direction_to(corner)*minf(.815,dominant.distance_to(corner))
	selvedge.y=maxf(selvedge.y,HEM_LIMIT+.007)
	silk.set_shader_parameter("selvedge",selvedge)

func emblem_point() -> Vector3:
	# Trace the centre of the dye, not a point a fixed distance below
	# the hands. Once horizontal, the opposite hem carries half its weight.
	const V := .46
	var held := dominant.lerp(other,.5)
	var hanging := held+Vector3(0.,-.848*V-.064,.075*sin(PI*V))
	var sway := sin(PI*smoothstep(.23,.55,progress))-.42*sin(PI*lowering)
	hanging += Vector3(-.086,.16,.26)*sway*V*V
	var rim := held+compression*Vector3(.102,-.018,.027)
	var end := HEM+compression*SPREAD
	var laid := rim.lerp(end,pow(V,1.11))
	laid.y = lerpf(rim.y,end.y,smoothstep(-.045,.68,V))
	laid.y = lerpf(laid.y,HEM_LIMIT+.023,compression)
	laid.x += .014*sin(PI*V)
	laid.z += .019*sin(PI*V)
	var centre := hanging.lerp(laid,smoothstep(.078,.96,lowering))
	centre.y = maxf(HEM_LIMIT,centre.y)
	return centre

func travel(when:float,support:float,singed:=false,rescuing:=false) -> void:
	# The cloth never changes into a separate prop. Fold the left half
	# over the same two contacts and move its culling volume with the wrist.
	active(true)
	progress=.0
	lowering=.0
	compression=.0
	var step:=sin(woman.stride)
	_hold(Vector3(.218,.979+.034*step,.281).lerp(Vector3(.454,1.077,-.097),support),true,.745)
	_hold(Vector3(-.237,1.038+.047*step,.276).lerp(Vector3(-.291,.956,.244),support),false,.62)
	var wrist:Node3D=woman.right if rescuing else hand
	var root:Vector3=to_local(wrist.to_global(Vector3(-.011,-.022,-.123)))
	other=root+woman.basis.x*.109
	dominant=root-woman.basis.x*.167-Vector3.UP*.147
	silk.set_shader_parameter("near_pin",dominant)
	silk.set_shader_parameter("far_pin",other)
	silk.set_shader_parameter("paving",woman.position.y+.022)
	silk.set_shader_parameter("time",when)
	silk.set_shader_parameter("drop",.0)
	silk.set_shader_parameter("pressure",.0)
	silk.set_shader_parameter("scorch",1. if singed else .0)
	silk.set_shader_parameter("fold",.0)
	silk.set_shader_parameter("bundle",0.)
	silk.set_shader_parameter("carried",1.)
	custom_aabb=AABB(root-Vector3.ONE,Vector3.ONE*2.)

func present(t: float,fold := 0.,furled:=false) -> void:
	custom_aabb=AABB()
	silk.set_shader_parameter("carried",.0)
	silk.set_shader_parameter("paving",HEM_LIMIT)
	progress = t
	lowering = smoothstep(.589,.765,t)
	compression = smoothstep(.661,.778,t)
	var weight := smoothstep(.68,.772,t)-.144*smoothstep(.772,.836,t)+.064*smoothstep(.833,.923,t)
	var push := sin(PI*compression)
	var travel := smoothstep(.234,.717,t)
	var throw_ := smoothstep(.23,.55,t)
	var tension := smoothstep(.125,.412,t)*(1.-.653*lowering)
	var lift := sin(PI*throw_)
	var turn := smoothstep(.39,.733,t)
	var foot := sin(travel*TAU*1.17+.08)
	var sway := sin(PI*travel)
	var press := sin(PI*lowering)
	woman.position = Vector3(-2.83-.847*travel,.0,-.145-.312*travel-.043*press-.249*lowering)
	woman.rotation.y = -.41-.848*turn-.076*sway
	woman.body.position.y = .914-.373*lowering-.126*weight+.025*absf(foot)*sway-.019*press-.023*compression
	woman.body.rotation = Vector3(.073+.801*lowering+.197*weight+.066*press,.064*sin(t*6.)-.144*lift,-.084*lift+.034*turn)
	woman.head.rotation = Vector3(.08+.266*turn+.081*lift-.175*compression,-.58+.386*turn,.096*lift)
	# Before the last return of the weft she has only a folded trial.
	# She pulls it open as she lunges. The two top corners never slip.
	var bunch:float=(1.-smoothstep(.51,.67,t))*(1.-fold) if furled else .0
	var spread := lerpf(.21+.116*tension,.109,bunch)
	silk.set_shader_parameter("bundle",bunch)
	var high := 1.274+.246*lift-.859*lowering-.237*compression-.067*press-.027*weight
	var distance := .353+.091*throw_+.182*lowering+.044*push+.017*weight
	if fold>0.:
		woman.position = woman.position.lerp(Vector3(-2.59,.0,-.29),fold)
		woman.rotation.y = lerp_angle(woman.rotation.y,.41,fold)
		woman.body.rotation = woman.body.rotation.lerp(Vector3.ZERO,fold)
		woman.head.rotation = woman.head.rotation.lerp(Vector3(.072,0.,0.),fold)
		high = lerpf(high,.895,fold)
		distance = lerpf(distance,.115,fold)
		spread = lerpf(spread,.196,fold)
	_hold(Vector3(-spread-.085,high+.063*lift+.023*push,distance),false,.775-.217*compression)
	_hold(Vector3(spread-.041,high-.134*(1.-turn)-.034*press+.023*compression,distance-.087*(1.-tension)-bunch*.148),true,.74-.191*compression)
	pin()
	contact.visible = compression>.03
	contact.scale = Vector3.ONE*(.072+.928*compression)
	silk.set_shader_parameter("swing",lift-.42*press)
	silk.set_shader_parameter("drop",smoothstep(.078,.96,lowering))
	silk.set_shader_parameter("pressure",compression)
	silk.set_shader_parameter("hem",HEM+compression*SPREAD)
	silk.set_shader_parameter("force",tension)
	silk.set_shader_parameter("time",t*6.24)
	silk.set_shader_parameter("scorch",SCAR*smoothstep(.708,.818,t))
	silk.set_shader_parameter("fold",fold)
