extends SceneTree
## Rig-only test. No game, camera, evidence, user data or story.
const Body=preload("res://integration/doorway/figure.gd")
const Ward=preload("res://integration/embers/warden.gd")
var unit:Body
var model:Ward
var margin:= INF
var far:=0.
var bone_error:=0.
var drift:=0.
var misses:=0
var poses:=[]

func _initialize():
	call_deferred("run")

func _current() -> Array:
	var all:=[]
	for i in model.rig.get_bone_count():
		all.push_back(model.rig.get_bone_global_pose(i))
	return all

func _distance(a:Transform3D,b:Transform3D)->float:
	var r:=a.origin.distance_to(b.origin)
	for j in 3:
		r=maxf(r,a.basis[j].distance_to(b.basis[j]))
	return r

func _rest(u:float,i:int,reverse:bool)->void:
	var w=unit.right
	w.position=Vector3(-.248-.05*u,.85+.552*u,.234+.208*u)
	w.basis=Basis.from_euler(Vector3(2.55-1.237*u,.027+.071*u,-.24+.161*u))
	var input_:Transform3D=w.transform
	model.serve(i*.01+(4. if reverse else 0.),u,"cuff",41.)
	if w.transform!=input_ or model.miss>.000004 or model.clearance<.010 or unit.upper.visible:
		misses+=1
	var now:=_current()
	if reverse:
		var old:Array=poses[i]
		for j in old.size():drift=maxf(drift,_distance(old[j],now[j]))
	else:poses.push_back(now)
	var high: Vector3 = now[model.bone.RightUpperArm].origin
	var mid: Vector3 = now[model.bone.RightLowerArm].origin
	var low: Vector3 = now[model.bone.RightHand].origin
	bone_error=maxf(bone_error,maxf(absf(high.distance_to(mid)-model.upper_length),absf(mid.distance_to(low)-model.lower_length)))
	margin=minf(margin,model.clearance)
	far=maxf(far,model.miss)
	if i in [0,50,250,500,1000] and not reverse:
		print("RIG ",i," shoulder ",model.in_figure*high," elbow ",model.in_figure*mid," target ",input_*Ward.ANCHOR," clearance mm ",model.clearance*1000.)

func run():
	unit=Body.new()
	root.add_child(unit)
	unit.build("Guard")
	model=Ward.new()
	unit.add_child(model)
	if not model.fit(unit):
		quit(2)
		return
	print("RIG bones ",model.rig.get_bone_count()," links ",model.upper_length," ",model.lower_length)
	for i in 1001:
		_rest(i*.001,i,false)
	# Visit the free stance and the turn, then seek every lift in reverse.
	for j in 181:
		var t:=j/60.
		var u:=1.-smoothstep(.0,2.6,t)
		var wrist:=unit.right
		wrist.position=Vector3(-.248-.05*u,.85+.552*u,.234+.208*u)
		wrist.basis=Basis.from_euler(Vector3(2.55-1.237*u,.027+.071*u,-.24+.161*u))
		var local:=wrist.transform
		unit.rotation.y=-PI*smoothstep(.1,2.88,t)
		model.serve(t,u,"truth",t)
		if wrist.transform!=local or model.miss>.000004:misses+=1
	unit.rotation.y=.0
	var free_error:=.0
	for j in 205:
		unit.animate(j/60.,0.,0.,0.,8.)
		model.serve(j/60.,0.,"identity",.0)
		free_error=maxf(free_error,model.miss)
		if not unit.right.position.is_equal_approx(Vector3(-.305,1.15,.3)):misses+=1
	for i in range(1000,-1,-1):
		_rest(i*.001,i,true)
	print("FIT 1001 x 2 arm length error mm ",bone_error*1000.," margin mm ",margin*1000.," anchor mm ",far*1000.," drift ",drift," free miss mm ",free_error*1000.," failures ",misses)
	quit(0 if misses==0 and drift<.00002 and free_error<.000005 and bone_error<.000003 else 1)
