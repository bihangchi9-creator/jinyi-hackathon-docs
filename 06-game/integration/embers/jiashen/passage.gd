extends Node3D
## All memories use the actual hall, people, cloth, wrist and light rig.
## The cuts move only the story camera. The player's feet stay on the stair.
const TRACK:={"history":[6.92],"siege":[5.15,10.12],"truth":[5.18,9.09,13.11]}
var stage:Node3D
var army:=preload("res://integration/embers/jiashen/approach.gd").new()
var previous:=""
var shot:=-1

func install() -> void:
	stage=get_parent().studio
	add_child(army)
	army.hide()

func sample(state:String,t:float,reduced:bool) -> void:
	army.sample(state=="siege" and t<5.15,t)
	if state not in TRACK:
		previous=""
		return
	var next:=0
	for when in TRACK[state]:
		if t>=when: next+=1
	if state!=previous or next!=shot:
		previous=state
		shot=next
		stage.base.reset_physics_interpolation()
		stage.camera.reset_physics_interpolation()
	if reduced: return
	for when in TRACK[state]:
		if absf(t-when)<.23:
			var shade:=1.-smoothstep(.0,.23,absf(t-when))
			stage.m.fade=maxf(stage.m.fade,.42*shade)

func lens(state:String,t:float,shock:float) -> void:
	var quiet:bool=stage.m.hud.reduce
	match state:
		"history":
			var w:=.5 if quiet else smoothstep(.0,7.06,t)
			stage.aim(Vector3(-24.9+6.3*w,15.37-5.45*w,39.1-8.84*w),Vector3(-.6,3.19,6.72-3.5*w),43.6-5.61*w)
		"siege":
			if t<5.15:
				var w:=.5 if quiet else smoothstep(.0,5.16,t)
				var sun:DirectionalLight3D=stage.eras.sky.get_node("Sun")
				sun.light_color=Color("ffc877")
				sun.light_energy=3.16
				sun.rotation_degrees=Vector3(-18.,-124.,0.)
				var env:Environment=stage.eras.sky.environment
				env.tonemap_exposure=1.29
				env.ambient_light_energy=.76
				env.volumetric_fog_density=.006
				env.fog_density=.007
				stage.aim(Vector3(2.68-.96*w,2.06+2.94*w,73.47-7.46*w),Vector3(.26,-1.64+2.14*w,39.3-5.21*w),38.9)
			elif t<10.12:
				var w:=.5 if quiet else smoothstep(5.15,10.12,t)
				stage.aim(Vector3(17.2-5.71*w,4.67+3.67*w,25.56-2.15*w),Vector3(.07,3.89-.99*w,5.59),50.6)
			else:
				var fall:=smoothstep(10.34,11.895,t)
				stage.aim(Vector3(.102,1.37,3.78),Vector3(.03,4.58-2.61*fall,-.03),67.)
		"truth":
			if t<5.18:
				var retreat:=smoothstep(.0,5.12,t)
				var side:=smoothstep(.23,3.86,t)
				var follow:=smoothstep(3.67,7.16,t)
				stage.aim(Vector3(.316-.75*side,1.64-.232*retreat,3.376+.68*retreat-.8*follow),stage.remnants.keeper.position+Vector3(.0,1.331+.18*side,-.41*follow),45.+17.*retreat,shock)
			elif t<9.09:
				# Be on the way out with them, looking back through the same doors.
				var mid:Vector3=stage.woman.position.lerp(stage.worker.position,.5)
				var step:=smoothstep(5.18,9.09,t)
				stage.aim(mid+Vector3(-.71+.41*step,1.23+.187*step,2.49+.55*step),mid+Vector3(.0,1.07+.086*step,.0),40.4)
			elif t<13.11:
				var close:=smoothstep(9.09,13.11,t)
				var man:Vector3=stage.remnants.keeper.position
				stage.aim(man+Vector3(-.67+.84*close,1.27+.17*close,3.38-1.39*close),man+Vector3(.0,1.25+.3*close,-.463),49.-3.48*close)
			else:
				var head:=smoothstep(13.11,15.35,t)
				var fall:=smoothstep(17.88,19.2,t)
				var now:=Vector3(.36-.092*head+.077*fall,1.579-.401*fall,1.8+1.649*head+.09*fall)
				var mark:=Vector3(-.146,2.27+2.02*head-2.14*fall,1.126+.96*fall)
				stage.aim(now,mark,59.-5.*head+3.*fall,shock)
