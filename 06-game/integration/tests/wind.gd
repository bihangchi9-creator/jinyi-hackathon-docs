extends "res://integration/tests/inquest.gd"
## Action tests for the main scene. Observations may assert against the
## running world. Only player input advances it, even in a fast run.
var options:=OS.get_cmdline_user_args()
var other:bool="--east-first" in options
var prepared:bool="--west-first" in options
var smother:bool="--hood" in options
var continuous:bool="--single" in options
var plain:bool="--plain" in options
var embroidery:bool="--embroidery" in options
var linger:bool="--linger" in options

func key(code:Key,down:bool) -> void:
	if down and held.get(code,false) and not Input.is_physical_key_pressed(code):
		super.key(code,false)
	super.key(code,down)


func button(k:Key,n:=1) -> void:
	send(k,true)
	await frames(n)
	send(k,false)
	pump()
	await frames(5)

func photo(label:String) -> void:
	if snaps=="" or not metal: return
	await capture(label)

func expect_here(ok:bool,what:String) -> void:
	if not ok:
		expect(false,what+" / "+m.state+" "+m.modal+" "+str(m.focus)+" / "+str(m.tip)+" / "+str(m.day.time)+" / "+str(m.to_local(player.global_position)))
		await photo("blocked_"+what.validate_filename())
		quit(1)

func approach(x:float,z:float,range_limit:=.215) -> void:
	var goal:=Vector2(x,z)
	var grounded:=true
	var stall:=0
	var travelled:=0.
	for i in 860:
		var p:Vector3=m.to_local(player.global_position)
		var delta:=Vector3(x-p.x,0,z-p.z)
		var brake:=player.velocity*player.velocity.length()/60.
		var stick:Vector3=(delta-brake).rotated(Vector3.UP,-orbit.yaw)
		if delta.length()<.111 or (stick.length()<.052 and delta.length()<.17): break
		var axis:=stick.normalized()
		key(KEY_W,axis.z<-.38)
		key(KEY_S,axis.z>.38)
		key(KEY_A,axis.x<-.38)
		key(KEY_D,axis.x>.38)
		await frames(1)
		grounded=grounded and player.is_on_floor()
		var step:float=p.distance_to(m.to_local(player.global_position))
		travelled+=step
		stall=stall+1 if step<.003 else 0
		if stall>37:
			print("STOP ",m.state," aim ",axis," held ",held," actions ",Input.get_vector("move_left","move_right","move_forward","move_back")," anchor ",player.anchored," motion ",player.velocity)
			for index in player.get_slide_collision_count():
				var wall:=player.get_slide_collision(index)
				print("HIT ",wall.get_collider().get_path()," ",wall.get_normal())
			break
	for k in [KEY_W,KEY_A,KEY_S,KEY_D]: key(k,false)
	await frames(10)
	var q:Vector3=m.to_local(player.global_position)
	if not grounded: print("GROUND check ",q," after ",goal)
	await expect_here(goal.distance_to(Vector2(q.x,q.z))<range_limit,"walk "+str(goal))

func visit(k:String,label:="") -> void:
	await look(m.to_global(m.inquiry.spots[k]))
	await frames(14)
	if label!="": await photo(label)
	await expect_here(m.focus==k,"focus "+k)
	await press(KEY_E)

func morning(n:int) -> void:
	for i in 4600:
		if m.state=="day" and logbook.data.n==n: break
		await frames(1)
	await expect_here(m.state=="day" and logbook.data.n==n,"return "+str(n))
	await frames(67)
	print("MORNING ",n," at ",snappedf(logbook.elapsed,.01)," s / ",snappedf(travel,.1)," m")

func at_time(t:float,limit:=4300) -> void:
	for i in limit:
		if m.day.time>=t: return
		await frames(1)
	await expect_here(false,"wait for "+str(t))

func initial() -> void:
	pump()
	await frames(55)
	await photo("00_title")
	await press(KEY_ENTER)
	await frames(131)
	await photo("00_hills")
	await until("opening",590)
	await frames(101)
	await photo("01_embers")
	await until("collapse",830)
	await frames(83)
	await photo("02_collapse")
	await until("rewind",270)
	if not continuous:
		await button(KEY_Q,56)
		await expect_here(m.state=="rewind" and m.rebuild<.4,"short rewind")
		await press(KEY_ESCAPE)
		await expect_here(m.modal=="pause","pause in rewind")
		await press(KEY_ESCAPE)
	send(KEY_Q,true)
	await frames(138 if continuous else 76)
	await expect_here(not stage.line.visible,"no tether while rewinding")
	await photo("03_join")
	await frames(190)
	send(KEY_Q,false)
	await morning(1)
	await photo("04_first_light")

func close_first() -> void:
	await outside()
	await approach(-11.47,8.95)
	await approach(-11.52,-5.92)
	await approach(-7.18,-6.19)
	await visit("wind")
	await expect_here(logbook.data.shutter,"prevention")
	await approach(-11.45,-5.96)
	await approach(-11.48,8.96)
	await approach(.07,8.88)
	await approach(.01,3.06)
	await approach(.19,2.93)

func lamp() -> void:
	await approach(1.142,1.571)
	await visit("lamp","05_lamp")
	await until("bearing")
	await frames(12)
	await photo("06_carry")
	if not continuous:
		var at:Vector3=stage.offering.lamp.global_position
		await press(KEY_ESCAPE)
		await expect_here(m.modal=="pause" and m.state=="bearing","pause without placing")
		await frames(17)
		await expect_here(stage.offering.lamp.global_position.is_equal_approx(at),"lamp stays held")
		await press(KEY_ESCAPE)
		await expect_here(m.state=="bearing" and not logbook.data.moved,"resume with both hands")
	await approach(.147,3.127)
	await look(m.to_global(Vector3(-1.74,.95,3.14)))
	await press(KEY_E)
	await until("day",142)
	await expect_here(logbook.data.moved,"put down lamp")
	if linger:
		await outside()
		await at_time(126.25)
		await frames(443)
		await expect_here(m.day.time>126.45 and stage.siege.strength>.1,"hear the alarm outside facing south")
		await morning(2)
		return
	await approach(-3.59,3.093)
	await approach(-3.596,1.58)
	await look(m.to_global(Vector3(-3.898,1.08,-.39)))
	await at_time(127.1)
	await photo("07_still_on_fire")
	if prepared:
		await expect_here(stage.rafter.visible and stage.rafter.floor_fire.fuel>.2 and stage.west.patch.visible and stage.offering.flame.fuel<.001,"roof ember")
	else:
		await expect_here(stage.offering.flame.fuel>.2 and stage.offering.lamp.visible,"west in flames")
	await button(KEY_Q,89)
	await expect_here(m.day.frozen and m.day.time<126.,"hold on west")
	await press(KEY_Q)
	await at_time(129.)
	# In the embroidery route, watch first. Only helping her on the
	# following morning should grant a second fire emblem.
	if not plain and not embroidery and m.focus=="drape": await press(KEY_E)
	if embroidery: await expect_here(not logbook.known("pat"),"separate the two fire emblems")
	await morning(2)

func outside() -> void:
	await approach(.06,8.93)
	await look(m.to_global(Vector3(0,1.,28.)))
	await photo("08_doors")

func workshop() -> void:
	await outside()
	await approach(2.,10.214)
	await approach(2.,18.92)
	await approach(11.71,19.44)
	await look(m.to_global(Vector3(20.1,-1.28,12.4)))
	await photo("09_court")
	await approach(14.23,17.06)
	await approach(15.12,12.41)
	await look(m.to_global(Vector3(24.1,-1.84,9.13)))
	await approach(17.91,12.48)
	await look(m.to_global(Vector3(24.1,-1.84,9.876)))
	await frames(21)
	await photo("09_doorway")
	await approach(18.671,12.74)
	if other and logbook.data.n==1:
		await approach(19.62,12.122)
		await visit("loom")
		await frames(25)
		await expect_here(m.state=="day" and not logbook.data.woven and logbook.known("skein") and m.hud.field.goal()=="lamp","preview before the lamp")
		await photo("04_early_skein")
		await leave_shop()
		return
	if linger and logbook.data.n==2:
		# Wait by the looms well past the old automatic departure.
		await frames(185*60)
		await expect_here(stage.company.tending and not m.day.frozen and not logbook.data.woven,"the weaver waits for us")
		await visit("woman")
		await expect_here(m.line!="","conversation after lingering")
	if not plain and not embroidery:
		await approach(22.427,11.63)
		await visit("robe")
		await frames(48)
		await photo("10_robe")
		await button(KEY_E,256)
		await press(KEY_SPACE)
		await frames(43)
		await photo("11_robe")
		await press(KEY_ESCAPE)
	await approach(19.62,12.122)
	if continuous:
		await look(m.to_global(m.inquiry.spots.loom))
		await frames(16)
		await expect_here(m.focus=="loom","one stroke")
		await photo("12_house")
	else:
		await visit("loom","12_house")
		await button(KEY_E,19)
		await expect_here(not logbook.data.woven and m.tip!="","slack")
		await press(KEY_ESCAPE)
		await visit("loom")
	send(KEY_E,true)
	await frames(109)
	await photo("13_weft")
	send(KEY_E,false)
	await frames(45)
	await expect_here(logbook.data.woven,"weave")
	await photo("14_return")
	if embroidery:
		await frames(80)
		await expect_here(m.stitches.which=="weave" and m.stitches.loose.visible,"chapter at the loom before standing up")
		await photo("14_earned")
	await until("day")
	if embroidery:
		await expect_here("weave" in logbook.data.silk,"the red turn is remembered")
		await approach(22.427,11.63)
		await visit("robe")
		await frames(41)
		await press(KEY_SPACE)
		await shine(-.4)
		await expect_here("gold/weave" in logbook.data.silk,"the red thread caught in the light")
		await photo("14_blossom")
		if "--four" in options: await compare_cloth()
		else: await press(KEY_ESCAPE)
	if linger and logbook.data.n==2:
		await at_time(126.24)
		await frames(874)
		await expect_here(m.day.wait_scene and not m.day.frozen and not logbook.known("rescue_cloth"),"late return still possible")
		await press(KEY_Q)
		var held_time:float=m.day.time
		var light:float=stage.offering.flame.halo.light_energy
		await frames(172)
		await expect_here(m.day.frozen and m.day.time==held_time and stage.offering.flame.halo.light_energy==light,"active pause vs waiting")
		await press(KEY_Q)
	await leave_shop()

func leave_shop() -> void:
	await approach(18.16,12.51)
	await approach(13.11,12.55)
	await approach(13.01,18.63)
	await approach(8.28,18.63)
	await approach(8.29,9.03)
	await approach(.07,8.88)
	await approach(-.25,3.037)
	await approach(.23,2.93)

func drag_light(from:float,to:float) -> void:
	var point:Vector2=m.hud.origin+Vector2(960.+671.*from,468.)*m.hud.zoom
	pick(point,true)
	for i in 55:
		var motion:=InputEventMouseMotion.new()
		motion.position=m.hud.origin+Vector2(960.+671.*lerpf(from,to,smoothstep(.0,54.,i)),468.)*m.hud.zoom
		motion.relative=motion.position-point
		motion.global_position=motion.position
		motion.button_mask=MOUSE_BUTTON_MASK_LEFT
		screen.push_input(motion,true)
		point=motion.position
		await frames(1)
	pick(point,false)
	await frames(32)

func flip_silk(frame:Node3D) -> void:
	var at:Vector2=m.eye.unproject_position(frame.to_global(frame.turn))
	pick(at,true)
	await frames(3)
	pick(at,false)
	await frames(45)

func compare_cloth() -> void:
	var display=stage.silk
	var stops:=[Vector2(22.427,11.63),Vector2(22.14,9.72),Vector2(22.397,13.23),Vector2(20.51,8.95)]
	var seen:={}
	for frame in stage.east.stands:
		for item in [frame.robe.piece.mesh,frame.robe.fabric,frame.lamp]:
			await expect_here(item not in seen,"independent pieces")
			seen[item]=true
	for style in [0,1,3,2]:
		var frame=stage.east.stands[style]
		var key_name:String=frame.get_meta("witness")
		if style==0:
			await press(KEY_SPACE)
			await frames(45)
		else:
			if style==2:
				await approach(21.47,10.09)
				await approach(21.635,12.743)
			await look(m.to_global(m.inquiry.spots[key_name]))
			await approach(stops[style].x,stops[style].y)
			await visit(key_name,"14_reach_"+str(style))
			await frames(56)
		var feet:Vector3=player.global_position
		var others:={}
		for other_frame in stage.east.stands:
			if other_frame!=frame: others[other_frame]=other_frame.angle
		await expect_here(m.state=="brocade" and display.fabric==frame.robe and not m.minimal,"look at "+key_name)
		await drag_light(-.76,.754)
		await frames(132)
		await photo("14_style_"+str(style))
		await press(KEY_SPACE)
		await frames(33)
		await shine([.769,-.4,-.74,.374][style])
		await photo("14_close_"+str(style))
		await press(KEY_SPACE)
		await frames(38)
		if style!=3:
			await flip_silk(frame)
			await expect_here(frame.robe.back,"turn "+key_name)
			if style==0:
				await drag_light(-.79,.79)
				await frames(62)
				await photo("progress")
				if logbook.data.woven:
					await expect_here(logbook.emblems().size()==12,"all twelve visible emblems "+str(logbook.emblems()))
			await photo("14_back_"+str(style))
			await flip_silk(frame)
		for other_frame in others:
			await expect_here(is_equal_approx(other_frame.angle,others[other_frame]),"only the inspected light moves")
		await press(KEY_ESCAPE)
		await frames(36)
		await expect_here(m.state=="day" and feet.distance_to(player.global_position)<.035,"back in aisle")
	if logbook.data.woven:
		await press(KEY_TAB)
		await frames(18)
		await photo("map_recap")
		await press(KEY_R)
		await frames(22)
		await photo("chapter_log")
		await press(KEY_TAB)
		await expect_here(logbook.data.silk.count("weave")==1 and logbook.data.silk.count("gold/weave")==1 and "red/weave" in logbook.data.silk,"one weave under two lights")

func shine(value:float) -> void:
	var at:Vector2=m.hud.origin+Vector2(960.+671.*value,481.)*m.hud.zoom
	pick(at,true)
	await frames(3)
	pick(at,false)
	await frames(123)

func return_to_her() -> void:
	await approach(-3.728,2.996)
	await approach(-3.63,1.56)
	await look(m.to_global(Vector3(-3.971,.872,-.53)))
	await at_time(128.)
	await photo("15_firemark")
	if embroidery and not logbook.known("pat"):
		await expect_here(m.focus=="drape","take the other edge")
		await press(KEY_E)
		await frames(23)
		await photo("15_together")
	await at_time(132.75)
	await photo("16_smothers")
	await expect_here(logbook.known("rescue_cloth"),"see what she did")
	if plain: await expect_here(not logbook.known("pat"),"watching alone did not grant an extra flower")
	if embroidery: await expect_here(logbook.known("pat"),"held the cloth with her")
	await morning(3)

func west() -> void:
	await outside()
	await approach(-11.47,8.95)
	await approach(-11.52,-5.92)
	await look(m.to_global(m.inquiry.spots.brazier))
	await photo("17_brazier")
	if smother:
		await press(KEY_E)
		await frames(45)
		await photo("17_hood")
	await approach(-7.18,-6.19)
	await look(m.to_global(m.inquiry.spots.wind))
	await at_time(121.45)
	await press(KEY_Q)
	await photo("18_window")
	await press(KEY_Q)
	await at_time(123.1)
	if smother:
		await expect_here(stage.west.patch.visible and m.day.hooded,"hood")
	elif prepared:
		await expect_here(stage.west.patch.visible and m.day.impact_blocked,"previous prevention")
	else:
		await expect_here(stage.west.hole.visible,"wind through paper")
		await visit("wind")
		await expect_here(logbook.data.shutter and stage.west.hole.visible,"late")
		if continuous:
			await frames(125)
			await expect_here(m.day.time<122.,"wind returns without a second command")
		else:
			await button(KEY_Q,68)
			await expect_here(m.day.time<122. and m.day.frozen,"earlier")
			await press(KEY_Q)
		await at_time(122.3)
		await expect_here(stage.west.patch.visible and m.day.impact_blocked,"protected")
	await photo("19_closed")
	await approach(-11.203,-5.85)
	await approach(-11.24,.03)
	await approach(-7.383,.03)
	await look(m.to_global(m.inquiry.spots.gate))
	send(KEY_E,true)
	await frames(31)
	await photo("19_pin")
	if not continuous:
		send(KEY_E,false)
		await frames(7)
		await expect_here(m.pinned and not m.bridged,"door")
		await press(KEY_ESCAPE)
		await visit("gate")
		send(KEY_E,true)
	await frames(54)
	await photo("19_beam")
	await frames(65)
	send(KEY_E,false)
	await expect_here(m.bridged,"rescue")
	await frames(22)
	await photo("20_cross")
	await frames(41)
	await photo("20_exit")
	await approach(-7.44,-2.145)
	await look(m.to_global(m.inquiry.spots.window))
	await photo("21_inside")
	if linger:
		await at_time(132.49)
		await press(KEY_Q)
		var clock:float=m.day.time
		var man:Vector3=stage.worker.position
		await frames(331)
		await expect_here(m.day.frozen and m.day.time==clock and stage.worker.position==man,"rescue respects Q")
		await press(KEY_Q)
		await frames(302)
		await expect_here(stage.woman.visible and stage.worker.visible and stage.worker.position.z<12. and stage.west.patch.visible,"wait together at the landing")
		await morning(4)
		return
	await approach(-7.403,.08)
	await look(m.to_global(Vector3(-3.22,1.39,2.91)))
	await photo("21_beckon")
	await approach(-4.08,1.05)
	await look(m.to_global(Vector3(-2.755,1.273,3.42)))
	await photo("21_assist")
	await approach(-3.63,3.35)
	await approach(.011,3.88)
	await look(m.to_global(Vector3(.0,1.,24.)))
	await approach(.05,8.44)
	await at_time(132.09)
	await photo("21_south")
	await until("siege",957)
	await frames(157)
	await photo("21_jiashen")
	await frames(293)
	await photo("21_walls")
	await morning(4)

func remember() -> void:
	await outside()
	await approach(2.24,10.06)
	# Reach the foot of the steps on foot, without an interaction key.
	key(KEY_W,true)
	await until("trace",430)
	key(KEY_W,false)
	await frames(57)
	await photo("22_return")
	await frames(141)
	await photo("22_climb")
	await expect_here(stage.remnants.keeper.visible and logbook.data.steps,"returning without a prompt")
	await frames(98)
	await photo("22_heel")
	await frames(81)
	await photo("23_recognise")
	await until("truth")
	await frames(238)
	await photo("24_return_to_fire")
	await frames(145)
	await photo("24_left")
	await frames(232)
	await photo("24_turn")
	await frames(245)
	await photo("24_last")
	await frames(158)
	await photo("24_reach")
	await frames(46)
	await photo("24_hand")
	await morning(5)

func farewell() -> void:
	await expect_here(not m.inquiry.can_track("wind") and m.inquiry.can_track("farewell"),"last morning has no shutter task")
	if "--sip" in options:
		await visit("tea")
		await until("sip")
		await frames(53)
		await photo("25_cup")
		await frames(54)
		await photo("25_inhands")
		await frames(55)
		await photo("25_sip")
		await frames(98)
		await photo("25_down")
		await until("day")
		await expect_here(logbook.known("warm"),"cup")
	await outside()
	await approach(1.318,19.81)
	await look(m.to_global(Vector3(0.,5.5,.24)))
	if "--weather" in options:
		for i in 1300:
			if m.day_age>16.: break
			await frames(1)
		await photo("25_drizzle")
		await expect_here(stage.shower.amount>.44 and stage.shower.overcast>.99 and stage.eras.sky.get_node("Sun").light_energy<.14,"clouds cover rain")
		await look(m.to_global(Vector3(8.,9.,8.9)))
		await photo("25_cloud")
		await look(m.to_global(Vector3(0.,5.5,.24)))
	var keep:=KEY_E if "--press-through" in options else KEY_Q
	if continuous:
		send(keep,true)
		await frames(121)
		await expect_here(m.state=="restore" and m.grip!="","hold from the square")
	else:
		await press(KEY_E)
		await until("restore")
		await press(KEY_ESCAPE)
		await expect_here(m.state=="day","return to farewell")
		await press(KEY_E)
		await frames(137)
		await photo("25_bases")
		await button(KEY_Q,37)
		await expect_here(m.state=="restore" and not m.part.whole,"early release")
		if keep==KEY_E:
			await press(KEY_ESCAPE)
			send(keep,true)
			await frames(121)
			await expect_here(m.state=="restore" and m.grip=="E","one gesture")
		else: send(keep,true)
	await frames(98)
	if not continuous:
		await press(KEY_H)
		await expect_here(not m.part.whole and not m.tip.contains("松手") and m.tip.contains("按住"),"no release instruction mid-build")
	await photo("25_roof")
	await frames(73)
	await photo("25_hall")
	await frames(220)
	await photo("25_yesterday")
	await frames(419)
	await expect_here(m.state=="restore" and m.part.whole,"unlimited")
	await photo("25_hold")
	send(keep,false)
	await frames(127)
	await expect_here(logbook.data.modern==1,"release has committed the return to today")
	await photo("26_autumn")
	await frames(66)
	await photo("26_years")
	await frames(71)
	await photo("26_rain")
	await frames(91)
	await photo("26_winter")
	await until("today")
	await frames(131)
	await photo("27_today")
	# Leave all controls alone after the last release. Pausing must
	# stop the voice and the photographs on the same frame.
	await frames(399)
	await photo("28_rebuilt")
	if not continuous:
		var before:float=m.age
		await press(KEY_ESCAPE)
		await frames(26)
		await expect_here(m.modal=="pause" and absf(m.age-before)<.071,"coda pause")
		await press(KEY_ESCAPE)
	await frames(560)
	await photo("29_bases")
	await expect_here(logbook.data.modern==1,"do not skip the photographs on resume")
	for i in m.coda.PLATES.size():
		var target:float=m.coda.turn+(850.+m.coda.STEP*i)/m.coda.SPEED
		await frames(maxi(1,roundi(60.*(target-m.age))))
		await expect_here(m.state=="today" and m.coda.images.size()>i and m.coda.images[i]!=null,"archive plate "+str(i))
		await photo("30_"+m.coda.PLATES[i][0])
	await until("end",1280)
	await frames(100)
	await expect_here(logbook.data.modern==3,"complete when the ending is visible")
	await photo("31_end")
	pump()
	await press(KEY_ENTER)
	await expect_here(m.state=="after","revisit")
	if plain: await expect_here(not logbook.known("robe") and "pat" not in logbook.data.silk,"finished without the display")
	if embroidery: await expect_here(logbook.data.silk.count("weave")==1 and logbook.data.silk.count("pat")==1,"two distinct flowers across all five mornings")

func route() -> void:
	await initial()
	if prepared: await close_first()
	if other: await workshop()
	await lamp()
	if prepared: await close_first()
	await workshop()
	await return_to_her()
	await west()
	await remember()
	await farewell()
