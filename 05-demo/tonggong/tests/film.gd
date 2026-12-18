extends "res://tests/journey.gd"
## Deterministic viewport events for a continuous real-time playthrough.
var frames:int=0
func _process(_delta:float)->bool:
	frames+=1
	if frames>30*150:fail("150 s recording limit")
	return false

func wait_for(seconds:float)->void:
	for i:int in roundi(seconds*30.):await process_frame

func at_stage(n:int)->void:
	step=PHASES[n]
	while game.phase!=n or game.lock>0.:
		await process_frame
	print("FILM ",frames," ",step)
	await wait_for(1.68)

func drift(dest:Vector2,seconds:float,holding:bool=false)->void:
	var origin:Vector2=cursor
	var ticks:int=maxi(1,roundi(seconds*30.))
	for i:int in ticks:
		var p:float=smoothstep(0.,1.,float(i+1)/ticks)
		move(origin.lerp(dest,p),holding)
		await process_frame

func tap(id:String,t:float=.46)->void:
	await drift(pos(id),t)
	button(true)
	await wait_for(.1)
	button(false)
	await wait_for(.28)

func slide_to(id:String,to:String,seconds:float=.88,by:Vector2=Vector2.ZERO)->void:
	await drift(pos(id),.55)
	var dest:Vector2=pos(to) if to!="" else cursor+by
	button(true)
	await wait_for(.15)
	await drift(dest,seconds,true)
	button(false)
	await wait_for(.36)

func run()->void:
	if FileAccess.file_exists("user://rain.save") and not OS.get_user_data_dir().contains("journey-sandbox"):
		fail("use isolated HOME")
		return
	if change_scene_to_file("res://Main.tscn")!=OK:
		quit(1)
		return
	await scene_changed
	game=current_scene as Node3D
	cursor=Vector2(800,450)
	await at_stage(0)
	await tap("pad",.3)
	await tap("pad",.22)
	await tap("pad",.92)
	await at_stage(1)
	await slide_to("lamp","",2.45,Vector2(0,190))
	await at_stage(2)
	await tap("record")
	await wait_for(1.12)
	await slide_to("brush","stone")
	for i:int in 3:
		if game.phase==2 and game.lock==0.:await slide_to("brush","stone",.49)
	await at_stage(3)
	await slide_to("stone","left",1.58)
	await wait_for(1.33)
	key(KEY_SPACE)
	await wait_for(.68)
	await slide_to("stone","right",1.32)
	await at_stage(4)
	await slide_to("stone","",.71,Vector2(-92,-84))
	await wait_for(.45)
	await slide_to("rule","",1.12,Vector2(0,165))
	await at_stage(5)
	await slide_to("glass","tile_a")
	await wait_for(1.3)
	await slide_to("glass","tile_b")
	await wait_for(1.52)
	await tap("glass")
	await slide_to("keep","tile_a")
	await slide_to("check","tile_b")
	await slide_to("tile_c","store")
	await at_stage(6)
	await tap("portrait")
	await wait_for(1.1)
	await tap("hunt")
	await wait_for(1.2)
	await tap("robe")
	await drift(Vector2(1090,386),1.4)
	await slide_to("bar","",1.62,Vector2(283,0))
	await wait_for(1.65)
	await tap("visitor")
	await at_stage(7)
	await slide_to("sample","left",1.16)
	await wait_for(1.53)
	await slide_to("rail","",1.53,Vector2(290,0))
	await wait_for(.93)
	key(KEY_SPACE)
	await wait_for(2.65)
	await slide_to("sample","return",1.17)
	await tap("archive")
	await at_stage(8)
	await slide_to("seal","book",1.3)
	await at_stage(9)
	await slide_to("lamp","",2.4,Vector2(0,188))
	await wait_for(1.95)
	await tap("water")
	await at_stage(11)
	await wait_for(2.)
	print("FILM COMPLETE ",frames," knocks ",game.knocks," echoes ",game.echoes)
	var result:int=0 if game.echoes==3 else 1
	# Movie Maker mixes in successive video frames, even on silent macOS captures.
	for i:int in 20:
		AudioServer.set_bus_volume_db(0,-.14*float(i*i))
		await process_frame
	for track:Node in game.get_node("Sound").get_children():
		if track is AudioStreamPlayer:
			track.stop()
			track.stream=null
	await wait_for(.4)
	quit(result)
