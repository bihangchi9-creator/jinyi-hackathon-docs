extends RefCounted
## Four independent pieces stay in the room. The lens and the hand
## follow one stand until the player walks over to the next.
const Robe=preload("res://integration/embers/brocade/robe.gd")
const Trestle=preload("res://integration/embers/brocade/trestle.gd")
var stands:Array[Trestle]
var rack:Trestle
var moved_light:=false
var opening_key:=false
var tutorial:=false
var visited_flip:=false
var m:Node3D
var board:Node3D
var fabric:Robe
var u:=0.
var aim:=0.
var direction:=1.
var motor:=false
var close_up:=false
var zoom:=0.
var mouse_down:=false
var last:=.0
var interest:=.0
var last_cue:=""
var seen_flame:=false
var catchlight:=.0
var linger:=.0
var flip:=false
var switch:=.0
var viewing_distance:=1.82
var scanning:=false


func build(host:Node3D,frames:Array[Trestle]) -> void:
	m=host
	stands=frames
	focus("robe")

func focus(tag:String) -> void:
	rack=stands[Robe.TAGS.find(tag)]
	fabric=rack.robe
	board=rack.board
	u=rack.angle
	aim=u
	last=u
	var eye:=board.to_local(m.eye.global_position)
	viewing_distance=clampf(eye.y*.842,1.41,1.943)

func reset() -> void:
	catchlight=.0
	stop()
	for frame in stands:
		frame.robe.study(frame.robe.style,false)
		frame.illuminate(frame.home)
	focus("robe")
	close_up=false
	zoom=0.

func start() -> void:
	scanning=false
	catchlight=.0
	for stand in stands:
		if stand.lamp.has_meta(&"raking"):
			stand.illuminate(stand.angle)
			stand.lamp.remove_meta(&"raking")
	aim=u
	moved_light=false
	opening_key=m.controls.has(KEY_E)
	tutorial=not m.ledger.known("cloth_light")
	visited_flip=fabric.style==3 or m.ledger.known("turned_silk")
	direction=-1. if "moon" not in m.ledger.data.views else 1.
	if "sun" in m.ledger.data.views and u>0.: direction=-1.
	motor=false
	close_up=false
	mouse_down=false
	zoom=0.
	interest=0.
	last_cue=""
	seen_flame=false
	m.ledger.visit("robe")
	var cloth:String=Robe.NAMES[fabric.style]
	m.ledger.visit("study_"+cloth)
	m.ledger.remember("pattern_"+cloth,Trestle.NOTES[fabric.style])
	m.cue(&"silk_long",.47)

func stop() -> void:
	mouse_down=false
	motor=false
	aim=u
	linger=.0
	switch=.0
	fabric.fabric.set_shader_parameter("furl",.0)

func turn_over() -> void:
	if switch>0. or zoom>.03 or fabric.style==3: return
	m.stitches.sheen=.0
	scanning=false
	flip=not fabric.back
	m.ledger.visit("turned_silk")
	visited_flip=true
	m.sound(&"silk_long",board.global_position,.47)
	aim=0.
	linger=.0
	last_cue=""
	motor=false
	mouse_down=false
	switch=1.

func _turn(dt:float) -> void:
	if switch<=.0: return
	var prev:=switch
	switch=maxf(.0,switch-dt/(.02 if m.hud.reduce else .514))
	if prev>.5 and switch<=.5:
		fabric.study(fabric.style,flip)
		if flip: m.ledger.visit("back_"+Robe.NAMES[fabric.style])
	var fold:=1.-absf(2.*switch-1.)
	fabric.fabric.set_shader_parameter("furl",smoothstep(.0,1.,fold))

func _aim_at(pos:Vector2,x:float) -> float:
	# The shoulder and fire share the same horizontal strip on screen.
	# Also let a player touch either actual motif instead of guessing
	# its point on the travel of the light.
	var sweep:=clampf((x-960.)/671.,-1.,1.)
	if zoom>.037 or switch>0.: return sweep
	var q:=rack.local_hit(m.eye,pos)
	if not q.is_finite(): return sweep
	var sign_x:=signf(q.x)
	if fabric.style<2:
		if not fabric.back and q.distance_to(fabric.point(.759*sign_x))<.089: return .76*sign_x
		if q.distance_to(fabric.point(.4*sign_x))<.111: return .4*sign_x
		if q.distance_to(fabric.point(.991*sign_x))<.112: return .993*sign_x
	elif fabric.style==2:
		if q.distance_to(fabric.point(.75*sign_x))<.107: return .75*sign_x
		if absf(q.x)<.26 and q.z<.0 and q.z>-.294: return .354*sign_x
	elif absf(q.x)<.197 and absf(q.z-.021)<.112:
		return .373*sign_x
	return sweep

func mouse(ev:InputEvent) -> bool:
	var view:Vector2=(ev.position-m.hud.origin)/m.hud.zoom
	if ev is InputEventMouseButton:
		if ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_RIGHT]:
			if ev.pressed and switch<=.0:
				close_up=not close_up if ev.button_index==MOUSE_BUTTON_RIGHT else ev.button_index==MOUSE_BUTTON_WHEEL_UP
			return true
		if ev.button_index==MOUSE_BUTTON_LEFT:
			if not ev.pressed:
				mouse_down=false
				return true
			if switch>.0: return true
			if zoom<.03 and rack.turns_at(m.eye,ev.position):
				turn_over()
				return true
			mouse_down=true
			motor=false
			aim=_aim_at(ev.position,view.x)
	elif ev is InputEventMouseMotion and mouse_down:
		aim=_aim_at(ev.position,view.x)
	return true

func _sighted(k:String) -> void:
	if k==last_cue: return
	last_cue=k
	if k=="fire":
		seen_flame=true
		return
	if k not in ["sun","moon"] or k in m.ledger.data.views: return
	m.cue(&"weft",.39)
	m.ledger.visit(k)

func _restore(frame:Trestle,looking:bool) -> void:
	var piece:=frame.robe
	var light_x:=frame.angle
	var study:String=Robe.NAMES[piece.style]
	if piece.style==2:
		var breeze:float=m.stitches.sew("wind",study,looking and absf(absf(light_x)-.753)<.108)
		piece.fabric.set_shader_parameter("restoring",Vector2(breeze,1.))
		return
	if piece.style==3:
		var pair:float=m.stitches.sew("tea",study,looking and absf(absf(light_x)-.373)<.146)
		piece.fabric.set_shader_parameter("restoring",Vector2(1.,pair))
		return
	var rabbit:float=m.stitches.sew("moon",study,looking and light_x<-.663)
	var crow:float=m.stitches.sew("sun",study,looking and light_x>.663)
	piece.fabric.set_shader_parameter("luminaries",Vector2(rabbit,crow))
	var left:float=m.stitches.sew("weave",study,looking and absf(light_x+.4)<.096)
	var right:float=m.stitches.sew("pat",study,looking and absf(light_x-.4)<.096)
	piece.fabric.set_shader_parameter("fire_pair",Vector2(left,right))

# Start toward a thread that the player can actually restore.
# A drag or an arrow still has direct control of the light.
func _first_pass() -> float:
	if not fabric.back and fabric.style<2:
		var cut:String=Robe.NAMES[fabric.style]+"/"
		var saved:Dictionary=m.ledger.data
		if saved.woven and cut+"weave" not in saved.silk:
			return -1. if u>-.4 else 1.
		if m.ledger.known("pat") and cut+"pat" not in saved.silk:
			return 1. if u<.4 else -1.
	return -signf(u) if absf(u)>.82 else direction

# The front rows are woven in two bands beside the roundel. The
# constellation, mountain and sleeve birds are on the back. Only an
# intentional sweep counts; opening a robe or its auto-fold counts nothing.
func _read_light(x:float) -> void:
	var a:=absf(x)
	if fabric.back:
		if a<.19: m.ledger.gained(["星辰"])
		elif a<.61: m.ledger.gained(["山"])
		else: m.ledger.gained(["华虫"])
	else:
		if a<.148: m.ledger.gained(["龙"])
		elif a<.334: m.ledger.gained(["宗彝","藻"])
		elif a>.445 and a<.65: m.ledger.gained(["粉米","黼","黻"])
		# The fire at the waist is deliberately absent until woven or used.
		# Existing shoulder highlights record the two celestial emblems.

func tick(dt:float) -> void:
	var watching:bool=m.state=="brocade"
	if catchlight>.0 and m.state=="day": catchlight=maxf(.0,catchlight-dt)
	if watching:
		_turn(dt)
		# Tapping E to look is not a stroke of the lamp. A held key can
		# still sweep without a second press once the lens reaches the cloth.
		if opening_key and (not m.controls.has(KEY_E) or m.age>=.46): opening_key=false
		var keyed:bool=m.controls.has(KEY_E) and not opening_key
		var side:int=int(m.controls.has(KEY_RIGHT) or m.controls.has(KEY_D))-int(m.controls.has(KEY_LEFT) or m.controls.has(KEY_A))
		if (side!=0 or keyed or mouse_down) and not moved_light:
			moved_light=true
			m.ledger.visit("cloth_light")
		if switch<=.0 and (side!=0 or keyed or mouse_down): scanning=true
		if side!=0:
			aim=clampf(aim+side*dt*.79,-1.,1.)
			direction=signi(side)
			linger=.0
		elif keyed and not mouse_down and switch<=.0:
			if not motor: direction=_first_pass()
			if linger>0.:
				linger-=dt
			else:
				aim=clampf(aim+direction*dt*.661,-.89,.89)
				if absf(aim)>=.8899 and aim*direction>0.:
					direction=-direction
					linger=.406
		else:
			linger=.0
		motor=keyed and switch<=.0
		# While dragging, the spot must reach the shoulder before the
		# pointer sweeps on. Shorten the lag without snapping on a click.
		u=move_toward(u,aim,dt*(4.86 if mouse_down else 1.55))
		zoom=move_toward(zoom,1. if close_up else 0.,dt*2.83)
		var k:="moon" if u<-.663 else ("sun" if u>.663 else ("fire" if absf(absf(u)-.40)<.117 else ""))
		if fabric.back:
			k="stars" if absf(u)<.22 else ("pheasant" if absf(u)>.671 else "mountains")
		if fabric.style==2: k="tail" if absf(u)>.652 else "dragon"
		if fabric.style==3: k="bloom" if absf(u)>.626 else ("rabbit" if absf(u)>.21 else "life")
		if switch>0.: k=""
		elif fabric.style<2 and scanning: _read_light(u)
		if k!="" and moved_light:
			_sighted(k)
		else: last_cue=""
		if "gold" not in m.ledger.data.views and "moon" in m.ledger.data.views and "sun" in m.ledger.data.views:
			m.ledger.visit("gold")
			m.ledger.note("东织房　转过光，两肩的金乌、月兔暗了。团龙两旁的朱红火章，也会一亮一灭。")
			m.cue(&"string",.41)
			m.say("我看见一朵火。移开光，火就暗了。",4.)
		if absf(last-u)>.33 and interest<=0.:
			last=u
			interest=.41
			m.sound(&"silk",board.global_position,.297)
		interest=maxf(0.,interest-dt)
		rack.illuminate(u)
	# Physical mounts remain visible and retain the position of their own
	# light even after the camera has left. Only the inspected cloth can earn a stitch.
	var near:bool=m.eye.global_position.distance_squared_to(board.global_position)<196.
	for frame in stands:
		var active:bool=watching and frame==rack
		var style:=frame.robe.style
		var strength:float=[.246,.213,.245,.202][style]
		# A short displaced reflection crosses the two fire insignia after
		# the loom. This is real raking light, never a restoration gesture.
		if style<2 and not watching and near:
			var t:=clampf((5.7-catchlight-float(style)*1.08)/3.66,.0,1.)
			var pulse:=sin(PI*t) if catchlight>.0 and m.state=="day" and not frame.robe.back else .0
			if pulse>.001:
				var x:=lerpf(-.73,-.06,t)
				frame.lamp.position=frame.robe.lamp_position(x)
				frame.lamp.look_at(frame.board.to_global(frame.robe.point(x)))
				frame.robe.set_glance(x)
				strength+=.56*pulse*pulse
			elif frame.lamp.has_meta(&"raking"):
				frame.illuminate(frame.angle)
				frame.lamp.remove_meta(&"raking")
			if pulse>.001 and not frame.lamp.has_meta(&"raking"): frame.lamp.set_meta(&"raking",true)
		if active: strength=lerpf(.527,.389,zoom)*(.982 if style==2 else 1.)
		frame.lamp.visible=near
		frame.lamp.light_energy=lerpf(frame.lamp.light_energy,strength,1.-exp(-dt*7.7))
		frame.lamp.shadow_enabled=active and not m.game.economy
		if near: _restore(frame,active and moved_light and m.age>.27 and switch<=.0 and not frame.robe.back)

func lens(stage:Node3D) -> void:
	var point:=fabric.point(u)
	var lean:=.062 if m.hud.reduce else .586
	var size:=stage.get_viewport().get_visible_rect().size
	# The square-collared coat is shorter and has no reverse pull.
	# Keep both cuffs, but don't frame a pull belonging to the next rack.
	var span:=1.214 if fabric.style==3 else 1.383
	var height:=maxf(.839 if fabric.style<2 else .64,span*size.y/maxf(size.x,1.))
	var at:=Vector3(lean*u-.063,viewing_distance+.138,.163)
	var centre:=Vector3(.046*u,.125,.038)
	var close:=smoothstep(.0,1.,zoom)
	var near:=.579-.113*smoothstep(.23,.37,absf(u))
	if fabric.style==2: near=.742-.19*smoothstep(.22,.743,absf(u))
	if fabric.style==3: near=.639
	at=at.lerp(point+Vector3(.289*u,near,-near*.25),close)
	centre=centre.lerp(point,close)
	var fov:=rad_to_deg(2.*atan2(height,viewing_distance-.024))
	stage.aim(stage.to_local(board.to_global(at)),stage.to_local(board.to_global(centre)),lerpf(fov,35.,close))
