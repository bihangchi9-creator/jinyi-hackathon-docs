extends "res://code/actions.gd"

var edge:bool=false
var second:bool=false
var last_brush:Vector2=Vector2.ZERO
var screen_start:Vector2
var before_drag:Vector3
var rotated:bool=false

func hit()->Dictionary:
	var origin:Vector3=cam.project_ray_origin(mouse)
	var query:PhysicsRayQueryParameters3D=PhysicsRayQueryParameters3D.create(origin,origin+cam.project_ray_normal(mouse)*40.,1)
	if hold!="":query.exclude=[item[hold].get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func pick()->String:
	var result:Dictionary=hit()
	return "" if result.is_empty() else str(result.collider.name)

func point(y:float)->Vector3:
	var ray:Vector3=cam.project_ray_normal(mouse)
	var pos:Vector3=cam.project_ray_origin(mouse)
	return pos+ray*clampf((y-pos.y)/minf(-.001,ray.y),.1,24.)

func cancel()->void:
	if hold!="":item[hold].position=before_drag
	if phase==JOIN and pressing=="stone":item.stone.position=R+Vector3.UP*.046*(1.-pulled)
	hold=""
	down=false
	pressing=""
	second=false
	edge=false
	over=""

func press()->void:
	start=mouse
	idle=0.
	down=true
	rotated=false
	second=hold!=""
	if second:
		pressing=hold
		return
	hovered=pick()
	pressing=hovered
	edge=false
	start_value=fabric
	screen_start=Vector2(yaw,pitch)
	match pressing:
		"pad":knock()
		"lamp":
			grab=item.lamp.position
			start_value=lamp_down
		"water":splash()
		"rule":start_value=pulled
		"stone":
			if phase==SEAT:
				edge=absf(hit().position.x-item.stone.position.x)>.43
			elif phase==JOIN:
				grab=item.stone.position
				return
			else:
				tell("用石边的软刷，轻轻扫过浮土。",2.2)
				return
	if pressing in MOVABLE:
		if pressing in ["tile_a","tile_b"] and selected==pressing: return
		hold=pressing
		before_drag=item[hold].position
		last_brush=mouse
		over=""
		sound.cue("cloth" if hold in ["keep","check","brush"] else "wood")

func motion()->void:
	if not down and hold=="":return
	var d:Vector2=mouse-start
	if hold!="":
		over=pick()
		if hold=="stone" and edge and not second and d.length()>32. and absf(d.x)>absf(d.y)*1.45:
			rotated=true
			hold=""
			pressing=""
			flip()
			return
		if hold=="brush" and over=="stone":
			brush(last_brush.distance_to(mouse)/430.)
		last_brush=mouse
		return
	match pressing:
		"":
			yaw=clampf(screen_start.x-d.x*.0006,-.2,.2)
			pitch=clampf(screen_start.y+d.y*.00039,-.105,.15)
		"bar","rail":slide(start_value+d.x/266.)
		"lamp":
			if phase in [REVEAL,POND]:
				lamp_down=clampf(start_value+d.y/178.,0.,1.)
			else:
				lamp_pos.x=clampf(grab.x+d.x*.005,-3.3,3.3)
				lamp_pos.y=clampf(grab.y-d.y*.004,.42,2.93)
		"stone":
			if phase==JOIN:
				item.stone.position=grab+Vector3(clampf(d.x*.0007,-.16,.16),clampf(-d.y*.0006,-.033,.135),0)
		"rule":draw_rule(start_value+d.y/144.)
		"water":splash()

func splash()->void:
	var result:Dictionary=hit()
	if result.is_empty() or result.collider!=item.water:return
	$Mirror.ripple(result.position,false)
	sound.cue("ripple")
	water_taps+=1
	if phase==POND and lamp_down>.91 and tapped_at<0.:
		tapped_at=clock
		after(ECHO,1.22)

func finish_drop(target:String)->void:
	var id:String=hold
	hold=""
	item[id].position=before_drag
	match id:
		"stone":
			if target in ["left","right"]:settle(target)
			elif target=="home":settle("")
			elif target=="record":look_record()
		"brush":
			if target=="stone":brush(.38)
		"sample":
			if target in ["left","return","archive"]:try_sample(target)
			elif target=="":flip()
		"seal":
			if target=="book":seal_book()
		_:tile_action(id,target)

func look_record()->void:
	record_seen=true
	tell("存照　阶右边石，月牙缺口朝外。",4.3,"cloth")

func release()->void:
	if not down:return
	down=false
	var click:bool=mouse.distance_to(start)<10.
	if hold!="":
		if second or not click:finish_drop(pick())
		else:
			if hold=="glass" and selected!="":
				hold=""
				tile_action("glass","")
			elif hold=="stone" and edge:
				hold=""
				flip()
			elif hold=="sample" and not inspected:
				hold=""
				flip()
		pressing=""
		return
	if pressing=="lamp" and phase in [REVEAL,POND]:
		if click:lamp_down=1.
		if lamp_down>.91:
			lamp_down=1.
			if phase==REVEAL:
				sound.cue("bell")
				after(CLEAN,1.36)
			else:sound.cue("ripple")
	elif pressing=="rule" and click:draw_rule(1.)
	elif pressing in ["bar","rail"] and click:slide(1. if fabric<.5 else 0.)
	elif pressing=="stone" and phase==JOIN:
		if click:unseat()
		else:item.stone.position=R+Vector3.UP*.046*(1.-pulled)
	elif pressing=="record":look_record()
	elif pressing=="archive":archive()
	elif phase==ROBE:album_action(pressing)
	elif pressing=="book":tell("取右手的玉印，钤在册上。",2.)
	pressing=""

func _input(e:InputEvent)->void:
	if not is_node_ready():return
	if e is InputEventKey and e.pressed and not e.echo:
		key(e.keycode)
		return
	if lock>0. or show_help:return
	if e is InputEventMouse:mouse=e.position
	if e is InputEventMouseMotion:motion()
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				if e.pressed:press()
				else:release()
			MOUSE_BUTTON_RIGHT:
				if e.pressed:
					if phase in [NEWSTONE,SEAT]:flip()
					else:cancel()
			MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
				if e.pressed and hold=="":zoom=clampf(zoom+(.065 if e.button_index==5 else -.065),.68,1.22)
	if e is InputEventMagnifyGesture:zoom=clampf(zoom/e.factor,.68,1.22)
	if e is InputEventPanGesture and hold=="": zoom=clampf(zoom+e.delta.y*.016,.68,1.22)

func key(_k:Key)->void:
	pass
