extends "res://code/director.gd"
var shafts:MeshInstance3D=preload("res://code/shafts.gd").new()
var finger:float=0.
var latest:int=0
var dust_burst:CPUParticles3D
var floated:float=0.
var rod_origin:Vector3=Vector3.ZERO

func _ready()->void:
	populate()
	add_child(shafts)
	shafts.setup($Rain.floor_mat.get_shader_parameter("grain"))
	$Sun.look_at(sun_aim)
	$Fill.look_at(Vector3(0,.61,.11))
	muted=AudioServer.is_bus_mute(0)
	lens.dof_blur_far_enabled=true
	lens.dof_blur_amount=.23
	cam.attributes=lens
	cam.fov=32.
	enter(OPEN)
	var tracer:Node3D=item.sample.get_node_or_null("ModelAnchor/sample/ModelAnchor/GildedCloud")
	if tracer:tracer.visible=false
	else:
		var cloud:Node3D=item.sample.find_child("GildedCloud",true,false)
		if cloud:cloud.visible=false
	_make_flash()
	photograph(1.)
	light(1.)
	_animate(0.)

func _make_flash()->void:
	dust_burst=CPUParticles3D.new()
	dust_burst.emitting=false
	dust_burst.amount=64
	dust_burst.lifetime=.54
	dust_burst.one_shot=true
	dust_burst.explosiveness=.96
	dust_burst.direction=Vector3.UP
	dust_burst.spread=78
	dust_burst.gravity=Vector3(0,-2.3,0)
	dust_burst.initial_velocity_min=.35
	dust_burst.initial_velocity_max=1.02
	dust_burst.scale_amount_min=.001
	dust_burst.scale_amount_max=.005
	var fleck:BoxMesh=BoxMesh.new()
	fleck.material=F.paint("f1b876",.24,.46,.9)
	dust_burst.mesh=fleck
	add_child(dust_burst)
	dust_burst.position=R+Vector3.UP*.15

func _animate(dt:float)->void:
	var impact:float=maxf(0.,1.-(clock-ice)*2.92)
	if phase==OPEN:
		if knocks.size()>latest:
			latest=knocks.size()
			dust_burst.restart()
			dust_burst.emitting=true
		var o:Vector3=R+Vector3.UP*(.015*(3-knocks.size())-.013*impact)
		item.stone.position=o
		item.pad.position=o+Vector3.UP*.11
		hammer.rotation=Vector3(-.54*(1.-impact),.85,.034*sin(clock))
		hammer.position=o+Vector3(.284*(1.-impact),.316+.28*(1.-impact)+.008*sin(clock*2.),.035)
		ancient.position=o+Vector3.LEFT*.01
		ancient.visible=true
		glove.visible=false
	if phase==REVEAL:
		var t:float=smoothstep(.0,1.06,elapsed)
		ancient.position=R+Vector3(-.57,.17,.52)*t
		ancient.visible=t<.79
		glove.visible=t>.3 and t<1.
		glove.position=R+Vector3(.87,.14,.66)*smoothstep(.39,1.,t)
		var u:float=smoothstep(.18,.96,lamp_down)
		item.stone.position=R.lerp(HOME,u)+Vector3.UP*.24*sin(PI*u)
		item.stone.rotation.y=PI*u
	if phase in [CLEAN,SEAT,JOIN]:
		var seat:bool=phase==JOIN
		var contact:bool=seat and elapsed>.42
		if seat and next_phase==TILES and lock<1.74: contact=false
		hand=move_toward(hand,1. if contact else 0.,dt*1.54)
		finger=move_toward(finger,1. if contact else 0.,dt*2.83)
		ancient.visible=hand>.005 and seat and elapsed>.39
		glove.visible=finger>.005 and seat and elapsed>.39
		ancient.position=item.stone.position+Vector3(-1.03,.19,.38)*(1.-smoothstep(.0,1.,hand))
		glove.position=item.stone.position+Vector3(.84,.2,.34)*(1.-smoothstep(.0,1.,finger))
		item.stone.rotation.y=move_toward(item.stone.rotation.y,0. if turned else PI,dt*7.)
		if seat:item.rule.visible=pulled<.94
		if phase==SEAT:
			item.left.collision_layer=1 if seated!="left" or hold=="stone" else 0
			item.right.collision_layer=1 if seated!="right" or hold=="stone" else 0
	if phase>=TILES:
		glove.visible=false
		ancient.visible=false
	if phase==ROBE:
		glow=clampf((mouse.x-410.)/870.,.0,1.)*.79+.21*(.5+.5*sin(clock*1.8))
		$Silk.position.y=lerpf(-1.91,1.95,smoothstep(.0,.94,elapsed))
		if next_phase==NEWSTONE:
			$Silk.position.y-=3.98*(1.-smoothstep(0.,.91,lock))
		$Silk.pose(fabric,glow,portrait)
	if phase==TILES and next_phase==ROBE:
		var offset:float=(1.-smoothstep(0.,.72,lock))*5.92
		for part:String in ["tile_a","tile_b","tile_c","glass","store","keep","check"]:
			item[part].position.x+=offset-floated
		rack.position.x=offset
		floated=offset
	if phase==NEWSTONE:
		item.left.collision_layer=1 if not fitted or hold=="sample" else 0
		item.rail.position.x=-.94+fabric*1.20
		item.rail.position.y=.99+.11*smoothstep(0.,.85,elapsed)
		clouds.position=Vector3(fabric*1.21,.007+.21*fabric,0)
		if inspected: inspector+=dt
		item.sample.rotation.x=sin(minf(PI,inspector*1.12))*(-.69)
	if phase==SIGN and sealed:
		item.seal.position=Vector3(-.51,.271,2.273).lerp(ORIGIN.seal,smoothstep(.4,1.3,2.6-lock))
		item.seal.position.y+=.33*sin(smoothstep(.4,1.3,2.6-lock)*PI)

func _transport()->void:
	if hold=="":return
	var picked:StaticBody3D=item[hold]
	var h:float=.32
	if hold in ["stone","sample"]:h=.64
	if hold=="brush":h=.266
	if hold=="glass":h=.397
	if hold=="seal":h=.389
	var pos:Vector3=point(h)
	pos.x=clampf(pos.x,-3.7,3.7)
	pos.z=clampf(pos.z,.27,2.55)
	if over in ["left","right"]:pos=pos.lerp(item[over].position+Vector3.UP*.16,.68)
	picked.position=pos

func _echo()->void:
	if echoes<3 and elapsed>=knocks[echoes]+.48:
		trace_times.append(Time.get_ticks_usec()/1000000.)
		sound.cue("echo")
		$Mirror.ripple(Vector3(.59,-.035,3.02),true)
		echoes+=1
	var bow_t:float=elapsed-.48-knocks[2]
	$Mirror.bow(smoothstep(.37,1.97,bow_t))
	if bow_t>2.23:enter(END)

func _process(dt:float)->void:
	if show_help:
		$Overlay/Ink.queue_redraw()
		return
	clock+=dt
	elapsed+=dt
	idle+=dt
	hint_time-=dt
	lock=maxf(0.,lock-dt)
	if lock<=0. and next_phase>=0: enter(next_phase)
	if phase==ECHO:_echo()
	photograph(dt)
	_transport()
	_animate(dt)
	light(dt)
	shafts.illuminate(clock,sky,.53 if phase in [REVEAL,POND,ECHO,END] else (.3 if phase in [OPEN,JOIN] else .09))
	hovered=pick() if lock<=0. else ""
	if hold!="":over=hovered
	var hand_cursor:bool=(hovered!="" or hold!="") and hovered!="water"
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hand_cursor else Input.CURSOR_ARROW)
	$Overlay/Ink.queue_redraw()

func _notification(what:int)->void:
	if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT and is_node_ready():cancel()
