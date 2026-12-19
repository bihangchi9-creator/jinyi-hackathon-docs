extends RefCounted
## Sample positions from the same clock as the daylight and the projectile.
## The walking distances are measured on the landing, down a stair, and
## through the west entrance of the weaving room.
const K=preload("res://world/architecture/study.gd")
const F=preload("res://world/architecture/fabric.gd")
const WAY:=[
	Vector3(-2.59,0.,-.29),Vector3(-1.468,0.,.361),Vector3(-.628,0.,1.316),Vector3(-.596,0.,2.72),
	Vector3(-.34,0.,3.98),Vector3(-.34,0.,6.14),Vector3(.486,0.,7.82),Vector3(.886,0.,8.57),
	Vector3(7.98,0.,9.82),Vector3(8.39,0.,10.96),Vector3(8.39,-3.171,17.39),
	Vector3(9.11,-3.171,18.36),Vector3(13.66,-3.171,18.1),Vector3(15.84,-3.171,16.53),
	Vector3(16.37,-3.171,13.23),Vector3(17.23,-3.162,12.53),
	Vector3(19.48,-3.162,12.51),Vector3(20.79,-3.162,11.83),Vector3(20.624,-3.162,10.81)]
const ESCAPE:=[
	Vector3(-7.42,0.,-2.68),Vector3(-7.45,0.,-.14),Vector3(-6.84,0.,.889),
	Vector3(-4.915,0.,1.02),Vector3(-3.71,0.,2.76),Vector3(-2.892,0.,3.087)]
# Step around his open arm and turn into the same direction before
# making contact. The two bodies never trade sides through each other.
const GATHER:=[Vector3(-2.59,0.,-.29),Vector3(-3.37,0.,1.12),
	Vector3(-3.61,0.,2.78),Vector3(-3.51,0.,3.378),Vector3(-3.247,0.,3.611),Vector3(-2.888,0.,3.65)]
const PAIR:=[
	Vector3(-2.882,0.,3.37),Vector3(-.297,0.,3.411),Vector3(.022,0.,4.772),
	Vector3(.04,0.,7.371),Vector3(.07,0.,10.943),Vector3(.115,-3.17,17.43),
	Vector3(.483,-3.17,21.56),Vector3(.037,-3.17,26.41),Vector3(.088,-3.17,29.88),Vector3(-3.48,-3.17,36.34)]
const RUN:=[
	Vector3(5.06,0.,-2.96),Vector3(4.83,0.,-.84),Vector3(4.65,0.,2.42),
	Vector3(3.21,0.,2.66),Vector3(.51,0.,3.62),Vector3(.51,0.,6.52),
	Vector3(.72,0.,10.99),Vector3(.72,-3.17,17.44),Vector3(-2.4,-3.17,21.68),Vector3(-6.54,-3.17,26.39),Vector3(-7.04,-3.17,33.18)]
const STREET:=[Vector3(-21.,-3.17,13.1),Vector3(-16.,-3.17,17.33),Vector3(-9.43,-3.17,19.95),Vector3(-1.4,-3.17,23.9),Vector3(8.44,-3.17,20.33),Vector3(15.58,-3.17,18.9),Vector3(21.07,-3.17,17.33)]
# Following the pail through the western court on an ordinary day
# shows the same side door that the messenger will use when the wind rises.
const DELIVERY:=[Vector3(-9.43,-3.17,19.95), Vector3(-8.32,-3.17,18.01),
	Vector3(-8.33,-3.17,17.396), Vector3(-8.32,.0,10.951), Vector3(-8.86,.0,9.194),
	Vector3(-11.18,.0,8.612), Vector3(-11.26,.0,6.55), Vector3(-11.27,.0,.42),
	Vector3(-10.624,.0,.018), Vector3(-8.432,.0,.05), Vector3(-6.531,.0,.21)]
const ALARM:=[Vector3(-6.531,.0,.21),Vector3(-5.212,.0,.356),
	Vector3(-4.62,.0,.895),Vector3(-4.61,.0,1.265),Vector3(-4.257,.0,1.923),
	Vector3(-3.959,.0,2.934),Vector3(-2.155,.0,3.363),Vector3(-.946,.0,3.416),
	Vector3(-.556,.0,4.922), Vector3(-.795,.0,8.78),Vector3(-2.34,.0,9.81),
	Vector3(-3.89,.0,9.093),Vector3(-5.16,.0,8.911),Vector3(-6.423,.0,9.107),
	Vector3(-7.94,.0,10.241),Vector3(-8.29,.0,10.954),Vector3(-8.29,-3.17,17.416),
	Vector3(-10.73,-3.17,19.143),Vector3(-15.57,-3.17,19.7)]
var s:Node3D
var m:Node3D
const Portrait=preload("res://integration/embers/grounds/craftsman.gd")
var elder:=Portrait.new()
var to_loom:=WAY.slice(2)
# The silhouette returns on the centre stair. On this morning the
# weaver takes the western flight, so the two paths stay disjoint even
# if the keeper stops, doubles back or arrives very late at the steps.
var outer_walk:=[Vector3(-.628,0.,1.316),Vector3(-.715,0.,2.72),
	Vector3(-.717,0.,4.04),Vector3(-.714,0.,6.31),Vector3(-.833,0.,7.98),
	Vector3(-1.4,.0,9.08),Vector3(-2.34,.0,9.81),Vector3(-3.89,.0,9.093),
	Vector3(-5.16,.0,8.911),Vector3(-6.423,.0,9.107),Vector3(-7.94,.0,10.241),
	Vector3(-8.29,.0,10.954),Vector3(-8.29,-3.17,17.416),Vector3(-8.16,-3.17,18.54),
	Vector3(-5.331,-3.17,20.72),Vector3(.09,-3.17,21.67),Vector3(6.07,-3.17,20.93),
	Vector3(10.162,-3.17,18.85)]+WAY.slice(12)
var street_length:=_length(STREET)
var pickup:=(street_length*2.+_length(STREET.slice(0,3)))/1.19
var courier:=preload("res://integration/embers/cast/errand.gd").new()
var joinery:=preload("res://integration/embers/cast/joinery.gd").new()
var sister_skin:=preload("res://integration/embers/cast/ensemble.gd").new()
var elder_skin:=preload("res://integration/embers/cast/ensemble.gd").new()
var last:=-1.
var tending:=false
var threading:=preload("res://integration/embers/kesi/winding.gd").new()
var event_step:=-1
var long_day:=.0
var called_step:=-1
var last_day:=0.

func build(stage:Node3D) -> void:
	s=stage
	m=s.m
	s.room.add_child(courier)
	courier.build()
	elder.fit(s.worker)
	joinery.build(s)
	elder_skin.dress(s.worker,"Carpenter",[s.worker.right])
	sister_skin.dress(s.woman,"Weaver",[s.woman.right,s.panel.hand])
	if "--classic-palms" not in OS.get_cmdline_user_args():
		const Hand=preload("res://player/shuran_v11/fit.gd")
		for palm in [s.woman.right.form,s.panel.hand.form]:
			palm.pigment.shader=preload("res://integration/embers/cast/waterhand.gdshader")
			palm.pigment.set_shader_parameter("fair",.93)
			for layer in [&"dermis",&"detail",&"horn"]:
				palm.pigment.set_shader_parameter(layer,Hand.PALM.get_meta(layer))
			palm.palm.mesh=Hand.PALM

func _length(points:Array) -> float:
	var sum:=0.
	for i in range(1,points.size()): sum+=points[i-1].distance_to(points[i])
	return sum

func _at(points:Array,x:float) -> Vector3:
	for i in range(1,points.size()):
		var distance:float=points[i-1].distance_to(points[i])
		if x<=distance:
			return points[i-1].lerp(points[i],maxf(0.,x/distance))
		x-=distance
	return points[-1]

func follow(a:Node3D,points:Array,x:float,reverse:bool,stop:float,tempo:=5.) -> float:
	var length:=_length(points)
	x=clampf(x,0.,length)
	a.position=_at(points,x)
	var dir:=_at(points,x+.68)-_at(points,x-.68)
	if reverse: dir=-dir
	var speed:=smoothstep(.0,.43,minf(x,length-x))
	a.rotation.y=lerp_angle(stop,atan2(dir.x,dir.z),smoothstep(.0,.59,minf(length-x,x)))
	a.stride=x*tempo*(-1. if reverse else 1.)
	return speed

# Give way before the keeper and the weaver meet in the doorway.
# The lateral detour is sampled at the same path position in either
# direction. Leave a shoulder of clearance from the open door leaves.
var aisle:=.0
var aisle_side:=.0
func _pass_door(a:Node3D,dt:float) -> void:
	var feet:Vector3=m.to_local(m.player.global_position)
	var z:=a.position.z
	if z<2.47 or z>7.89 or m.state not in ["day","bearing"]:
		aisle=.0
		aisle_side=.0
		return
	var gap:=absf(feet.z-z)
	var present:=absf(feet.y)<1.15 and absf(feet.x)<1.76
	var weight:=smoothstep(2.47,3.93,z)*(1.-smoothstep(6.86,7.89,z))
	weight*=1.-smoothstep(.62,2.02,gap)
	if not present: weight=.0
	if weight<.015: aisle_side=.0
	elif aisle_side==.0: aisle_side=1. if feet.x<-.086 else -1.
	var line:=clampf(feet.x+.825*aisle_side,-.886,.887)
	var desired:float=(line-a.position.x)*weight
	if not m.day.frozen: aisle=move_toward(aisle,desired,3.42*dt)
	a.position.x+=aisle

func _walk(t:float,idle:float,dt:float) -> void:
	var a:Node3D=s.woman
	var west:bool=m.ledger.data.n==4
	var reverse:bool=t>84. and not m.day.at_work() and not west
	var speed:=1.52
	var path:Array=outer_walk if west else (WAY if reverse else to_loom)
	var length:=_length(path)
	var x:float=(t-7.42)*speed if not reverse else (118.-t)*length/34.
	var still:=.41 if x<1. else -1.592
	var walking:=follow(a,path,x,reverse,still)
	if not west: _pass_door(a,dt)
	else: aisle=.0
	var seated:=smoothstep(length-.54,length,x)
	t+=idle
	a.body.rotation.z=.036*seated
	a.head.rotation.y=0.
	a.head.rotation.z=0.
	a.animate(t,0.,walking,0.,4.)
	a.body.rotation.x+=seated*(.327+.042*cos(t*5.24))
	a.head.rotation.x+=.36*seated
	a.attend("search",t,false,0.,s.camera.global_position)
	s.stance.solve(a.stride,walking,0.,sin(a.stride)*walking)
	if reverse:
		s.panel.travel(t,.0,false)
	s.sleeves.pose(reverse,sin(a.stride)*walking,t,0.,0.)
	tending=seated>.01 and not reverse
	if tending: threading.tend(s,t,seated)
	a.visible=true

func memory_pair() -> bool:
	return m.state=="truth" and m.age>=5.18 and m.age<9.09

# The cutaway replays an earlier stretch of the very same escort.
# No mutation to the stored route, saved door, line of sight or clock.
var procession:float:
	get:
		if memory_pair(): return 3.79+(m.age-5.18)*.647
		if m.state=="siege": return m.day.rally+m.age
		return m.day.rally

func _worker(t:float,fire:float) -> void:
	var a:Node3D=s.worker
	var motion:=0.
	var craft:=false
	var d:Dictionary=m.ledger.data
	a.position=s.WORKER
	a.rotation.y=-.77
	a.visible=true
	var duck:=.0
	var looking:=.0
	var helping:=.0
	a.head.rotation.y=.0
	a.body.rotation.z=.0
	a.left.rotation.z=.0
	if d.n==3 or d.pinned or memory_pair():
		# Give the keeper a clear view as the carpenter passes the beam,
		# recovers his footing, turns back, then finds the weaver.
		var age:float=m.day.escape_age
		var run:float=(age-.28)*1.638+.49*maxf(.0,age-2.6) if d.crossed or memory_pair() else 0.
		motion=follow(a,ESCAPE,run,false,.11 if run<1. else 2.6)
		if d.crossed or memory_pair():
			var pass_:float=smoothstep(.0,.97,run)*(1.-smoothstep(2.9,4.19,run))
			a.position.x+=pass_*(.718 if m.day.escaped_on_right else -.725)
			duck=smoothstep(.0,.74,run)*(1.-smoothstep(2.83,3.93,run))
			looking=smoothstep(4.66,7.52,run)
			if procession>1.84:
				helping=smoothstep(1.84,2.33,procession)
				motion=_together(a,1.)
			var edge:=floori((run+duck)*1.79)
			if edge>0 and edge!=event_step and m.state=="day" and run<31.:
				m.sound(&"step_stone_a" if edge%2==0 else &"step_stone_b",a.global_position,.27)
				event_step=edge
	elif fire>1.:
		motion=follow(a,RUN,(fire-1.)*2.032,false,-.84)
	else:
		craft=true
		a.stride=.0
		a.rotation.y=-1.489
	a.animate(t,0.,motion,0.,5.)
	joinery.mallet.visible=craft
	if d.n==3 and d.crossed or memory_pair():
		a.body.rotation.x+=.53*duck+.16*helping
		a.body.position.y-=.129*duck
		a.head.rotation.x+=.18*duck
		a.head.rotation.y=-.406*looking+.68*helping
		a.body.rotation.z=-.122*helping
		a.left.rotation.x=-.28*helping-.49*duck
		a.left.rotation.z=.21*helping
		var call:=smoothstep(1.92,2.81,m.day.escape_age)*(1.-smoothstep(3.72,4.84,m.day.escape_age))
		var gesture:=Vector3(-.26,.907+.22*duck,.15+.296*duck)
		if call>.0:
			var gaze:Vector3=a.to_local(s.camera.global_position)
			var yaw:=clampf(atan2(gaze.x,gaze.z),-1.96,1.96)
			a.rotation.y+=call*yaw*.52
			a.head.rotation.y+=call*yaw*.46
			gesture=gesture.lerp(Vector3(-.34,1.493+.057*sin(7.*t),.394),call)
		var cradling:=Basis.looking_at(Vector3(-.231,-.613,.83))
		var at:Vector3=s.woman.body.to_global(Vector3(.153,.461,.073))
		var shoulder:Vector3=a.to_local(at)-cradling*Vector3(.0,-.026,-.081)
		gesture=gesture.lerp(shoulder,helping)
		a.reach(gesture,maxf(maxf(duck,.51*helping),call),4.)
		if helping>.0:
			a.right.basis=a.right.basis.slerp(cradling,helping)
			a.right.pose(.0,.42,5.)
		if call>.0:
			a.right.basis=Basis(Vector3.UP,-.47)*Basis(Vector3.RIGHT,.79)
			a.right.pose(.7,.32,5.)
	if craft:
		var beat:=fposmod(t,2.73)
		var answer:=.0
		if m.cast.role=="f" and m.cast.rest>.0:
			answer=smoothstep(.0,.411,m.cast.pulse)*smoothstep(.01,.455,m.cast.rest)
		joinery.work(a,t,answer)
		if (last<.451 and beat>=.451 or last<1.02 and beat>=1.02) and beat-last<.18 and answer<.15:
			m.sound(&"knock",a.right.global_position,.36)
		last=beat
	elif d.n==3 and not d.crossed:
		a.head.rotation.x=-.19
		a.reach(Vector3(-.12,1.21+.239*sin(t*4.),.52),1.,4.)
	var speak:=.0
	if m.cast.role=="f" and m.cast.rest>.0 and m.cast.speaker.playing:
		var age:float=m.cast.pulse
		speak=clampf(.374+.256*sin(25.*age)+.198*sin(47.*age),.031,.919)*smoothstep(.0,.43,m.cast.rest)
	var greeting:=.0
	if m.cast.role=="f" and m.cast.rest>.0 and craft:
		greeting=smoothstep(.0,.32,m.cast.pulse)*smoothstep(.0,.47,m.cast.rest)
	elder.play(t,s.camera.global_position,clampf(fire*.183,.0,1.),speak,.34+.636*greeting if craft else 0.)
	a.head.rotation.x+=.048*greeting*sin(5.71*m.cast.pulse)
	s.work_coat.pose()
	var slope:float=-.49 if a.position.z>10.94 and a.position.z<17.43 else .0
	elder_skin.carpenter(a,motion,slope)

func _together(a:Node3D,side:float) -> float:
	var x:float=(procession-1.84)*2.074
	var meet:float=smoothstep(1.84,2.55,procession)
	var walk:=follow(a,PAIR,x,false,1.42)
	# The route and both strides share the landing. A held clock never
	# advances either body or drops the supporting hands.
	var rest:float=smoothstep(m.Day.LANDING-.34,m.Day.LANDING,procession)*(1.-smoothstep(m.Day.LANDING,m.Day.LANDING+.36,procession))
	walk*=1.-rest
	var shoulder:=Vector3.RIGHT.rotated(Vector3.UP,a.rotation.y)
	a.position+=shoulder*side*.302
	var edge:Vector3=ESCAPE[-1] if side>0. else GATHER[-1]
	a.position=edge.lerp(a.position,meet)
	a.visible=x<_length(PAIR)-.35
	return walk

func _escort(when:float) -> void:
	var a:Node3D=s.woman
	var x:float=procession*_length(GATHER)/1.802
	var w:=follow(a,GATHER,x,false,.12 if x<1. else 1.423)
	var close:float=smoothstep(1.32,2.41,procession)
	if procession>1.84: w=_together(a,-1.)
	a.body.rotation.z=.091*close
	a.head.rotation.y=-.207-.236*close
	a.head.rotation.z=.0
	a.animate(when,0.,w,.0,6.)
	a.body.rotation.x+=.06*close
	var glance:=smoothstep(5.23,5.951,procession)*(1.-smoothstep(6.36,7.43,procession))
	glance*=.97+.045*sin(2.48*when)
	a.head.rotation.y-=.859*glance
	a.body.rotation.y-=.205*glance
	a.head.rotation.x+=.121*glance
	s.stance.solve(a.stride,w,.0,sin(a.stride)*w)
	s.panel.travel(when,close,false,true)
	s.sleeves.pose(true,sin(a.stride)*w,when,.0,.0)
	if not a.visible: s.panel.hide()

# The weaver carries the scorched silk in her right hand. Her other
# hand lands against the carpenter's belt, after both have taken a step.
func _support() -> void:
	var meet:=smoothstep(1.84,2.61,procession)
	var hand:Node3D=s.panel.hand
	var across:=Basis.looking_at(Vector3(.95,.198,.206),Vector3.FORWARD)
	var mirror:=Basis.from_scale(Vector3(-1.,1.,1.))
	var knot:Vector3=s.worker.body.to_global(Vector3(-.086,.053,-.116))
	var reach:Vector3=s.woman.to_local(knot)-across*Vector3(.0,-.026,-.092)
	hand.position=hand.position.lerp(reach,meet)
	hand.basis=(hand.basis*mirror).slerp(across,meet)*mirror
	hand.pose(.0,lerpf(.745,.29,meet),5.)
	s.sleeves.elbows[1]=s.sleeves.elbows[1].lerp(s.woman.body.transform*Vector3(.311,.128,-.183),meet)

func sample(daytime:float,fire:float,dt:float) -> void:
	if daytime<last_day-.9 or daytime<1.:
		long_day=.0
		event_step=-1
	last_day=daytime
	var stalls:bool=not m.day.frozen and m.state=="day" and (m.ledger.data.n==5 and daytime>=41. or m.ledger.data.n==4 and daytime>=88. or m.day.wait_scene or m.day.at_work() and daytime>=m.Day.LOOM_REST or m.touring and daytime>=72.)
	if stalls: long_day+=dt
	var t:=daytime
	tending=false
	if fire>=0.:
		s._people("opening",s.Incident.fraction(fire),0.,fire)
		if (m.ledger.data.n==3 or memory_pair()) and procession>.0:
			_escort(procession+long_day+m.day.sheltered*.635)
	elif t<4.:
		s._people("wake",0.,0.,t)
	else:
		s.panel.active(false)
		_walk(t,long_day,dt)
	_worker(t+long_day,fire)
	if (m.ledger.data.n==3 or memory_pair()) and procession>1.84 and s.worker.visible and s.woman.visible:
		_support()
	passerby(t,fire)

func passerby(t:float,fire:float) -> void:
	var h:=street_length
	var stride:=.0
	var afraid:=smoothstep(3.29,5.,fire)
	var warning:=.0
	var n:int=m.ledger.data.n
	var action:bool=n<3 or m.state in ["opening","history","rewind"]
	# At the first call the west door is clear of the curtain, the tea
	# stand and the keeper's route. Cross only once the scene resumes.
	# By the second look he has reached the outside landing.
	var run:=maxf(.0,fire-6.55)
	var x:=3.34*(run*run/.36 if run<.18 else run-.09)
	# Unlike the deliberate actions, his route rewinds unconditionally.
	if action and t>=pickup:
		warning=smoothstep(4.95,5.546,fire)*(1.-smoothstep(6.52,7.129,fire))
		if run<=.0:
			var length:=_length(DELIVERY)
			stride=follow(courier,DELIVERY,(t-pickup)*length/(121.72-pickup),false,1.172)
		else:
			stride=follow(courier,ALARM,x,false,1.172 if x<1. else -1.331,4.097)
			var step:=floori(x*1.702)
			if step!=called_step and step>0 and m.state in ["day","opening"] and not m.day.frozen:
				m.sound(&"step_stone_a" if step%2==0 else &"step_stone_b",courier.global_position,.301)
			called_step=step
	else:
		var u:=fposmod((t+(0. if m.day.at_work() else long_day))*1.19,2.*h)
		var going:=u>h
		stride=follow(courier,STREET,h-absf(h-u),going,.21 if going else -.11)
	var when:float=t+(m.day.air_offset if m.state=="day" else .0) if action else t+long_day
	courier.visible=true
	courier.carry(when,stride,afraid,warning,m.cast)

func parting(leaving:bool) -> void:
	# One familiar figure at the landing. If the player has to put down
	# the controls nothing happens to her: she can keep waiting with us.
	var a:Node3D=s.woman
	var from_door:=smoothstep(.46,.992,m.part.raise)
	var back:=smoothstep(.87,3.65,m.age) if leaving else .0
	var reach:=from_door*(1.-back)
	s.worker.hide()
	courier.hide()
	if reach<.001:
		a.hide()
		s.panel.active(false)
		return
	var t:float=m.clock
	a.show()
	var walk:=smoothstep(.0,.132,reach)*(1.-smoothstep(.883,1.,reach))
	a.position=Vector3(-.21,0.,3.378).lerp(Vector3(-.616,0.,7.914),reach)
	a.position.x+=.206*sin(PI*reach)
	a.rotation.y=-.174+.19*reach
	if leaving: a.rotation.y-=PI*smoothstep(.0,1.09,m.age)
	a.stride=19.8*reach*(-1. if leaving else 1.)
	a.body.rotation.z=.011*sin(t*1.47)
	a.head.rotation.y=.176+.037*sin(t*.84)
	a.head.rotation.z=.0
	a.animate(t,.0,walk,.0,5.)
	a.body.rotation.x+=.173*sin(PI*clampf((m.part.reached-.324)/1.965,.0,1.))
	a.head.rotation.x+=.144*reach
	a.attend("search",t,false,.0,s.camera.global_position)
	s.stance.solve(a.stride,walk,.0,sin(a.stride)*walk)
	s.panel.travel(t,.0,false)
	s.sleeves.pose(true,sin(a.stride)*walk,t,.0,.0)
