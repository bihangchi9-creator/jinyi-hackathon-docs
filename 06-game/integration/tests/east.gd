extends "res://integration/tests/morning.gd"
## The east rack is in the morning, its evidence in a later recollection.
## Walk there after the first proof, then come back to the same place.
var denied := 0
var live_checks := 0
var reverse := false
var observed := 0
var transitions := 0

func _first_frame(tag: String, examining: bool) -> void:
	# Observe the engine's own first presentation after input. Immediate
	# force_draw() inside input would precede CanvasItem's queued redraw.
	var marked: bool = m.hud.choices.has("back")
	expect(marked==examining and stage.shop.sample.is_visible_in_tree()==examining,"text and beam together "+tag)
	if not snaps.is_empty():
		var image := screen.get_texture().get_image()
		expect(image.save_jpg(snaps.path_join(tag+".jpg"),.95)==OK,"transition "+tag)
	transitions+=1

func _transition(code: Key, examining: bool, tag: String) -> void:
	await frames(2)
	var prior := RenderingServer.render_loop_enabled
	var count := transitions
	screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	RenderingServer.render_loop_enabled = true
	RenderingServer.frame_post_draw.connect(_first_frame.bind(tag,examining),CONNECT_ONE_SHOT)
	send(code,true)
	if not examining:
		_normal("close input")
	await frames(3)
	send(code,false)
	RenderingServer.render_loop_enabled = prior
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	expect(transitions==count+1,"automatic draw "+tag)
	await frames(3)

func _presented() -> void:
	if screen.render_target_update_mode==SubViewport.UPDATE_DISABLED:
		return
	var later: bool = m.state=="search" and m.modal=="object" and m.inquiry.item=="block"
	expect(stage.shop.sample.is_visible_in_tree()==later,"east trace limited to the recollection")
	observed+=1

func _normal(label: String) -> void:
	expect(not stage.shop.sample.is_visible_in_tree(),"future fragment visible in "+label)
	expect(stage.shop.fragments.collision_layer==4,"east table remains solid "+label)
	live_checks+=1

func _record() -> Array:
	var id: int = m.last_pic
	var photo: Dictionary = logbook.find_pic(id)
	var bytes := Marshalls.base64_to_raw(photo.bytes)
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	digest.update(bytes)
	var texture: Image = logbook.pictures[id].get_image()
	return [id,photo.at,photo.k,digest.finish().hex_encode(),texture.get_data(),logbook.data.serial,
		logbook.data.photos.size(),logbook.data.proofs.duplicate(true),logbook.selected.duplicate(),
		logbook.data.verified.duplicate(),logbook.data.hints.duplicate()]

func _reject(before: Array, tag: String, word: String) -> void:
	await press(KEY_ENTER)
	expect(m.modal=="" and m.state=="oil" and not m.capture_pending and word in m.tip,"rejected "+tag)
	expect(before==_record(),"nonempty print, id and proof unchanged "+tag)
	_normal(tag)
	await super.capture(tag)
	print("DENIED ",tag," #",before[0]," time ",before[1]," digest ",before[3])
	denied+=1

func capture(tag: String) -> void:
	if tag in ["01-morning","02-blame","04h-tea","05-shards","07-oil","10-removed"]:
		_normal(tag)
		await super.capture(tag)
	if tag!="09-denied":
		return
	_normal(tag)
	await super.capture(tag)
	expect("供桌" in m.tip and "灯盏" in m.tip,"check the lamp on the table after a wrong answer")
	var before := _record()
	if not snaps.is_empty():
		var image := FileAccess.open(snaps.path_join("sealed-1.jpeg"),FileAccess.WRITE)
		image.store_buffer(Marshalls.base64_to_raw(logbook.find_pic(1).bytes))
		image.close()
	expect(before[0]==1 and before[1]==500 and before[2]=="oil" and not before[4].is_empty(),"first print present")
	await press(KEY_V)
	await frames(16)
	expect(m.immersed and stage.framed("oil"),"enter the frozen frame")
	_normal("inside")
	await super.capture("inside")
	await look(m.to_global(stage.shop.BLOCK))
	expect(not stage.framed("oil"),"view without curtain")
	await _reject(before,"miss","入画")
	await press(KEY_V)
	await frames(9)
	await swipe(243)
	await _reject(before,"early","太早")
	await swipe(715)
	await _reject(before,"late","太迟")
	for tick in [500,845,846,973,846,845,500]:
		await swipe(tick)
		var broken: bool = tick>=846
		expect(stage.offering.lamp.visible!=broken and stage.offering.shards.visible==broken,"correct lamp "+str(tick))
		expect(stage.offering.shards.get_child_count()==26,"real lamp fragments preserved")
		_normal("return "+str(tick))
		await super.capture(("reverse-" if reverse else "forward-")+str(tick))
		if tick==973:
			reverse=true
	expect(before==_record(),"timeline did not overwrite the photograph")

func route() -> void:
	if not metal:
		print("SKIP east requires a nonempty in-game print")
		return
	screen.msaa_3d = Viewport.MSAA_2X
	RenderingServer.frame_pre_draw.connect(_presented)
	await oil()
	expect(denied==3 and logbook.data.proofs==[[1],[],[]] and logbook.data.serial==1,"second answer used the original print")
	_normal("search")
	await walk(.64,.74)
	await walk(1.31,-1.116)
	var witness_first := OS.get_cmdline_user_args().has("--witness-first")
	if witness_first:
		await _witness()
	await walk(3.76,-1.39)
	await look(stage.to_global(stage.shop.BLOCK))
	expect(m.focus=="block" and stage.offering.lamp.visible,"east table in a restored morning")
	var origin := player.global_position
	var heading := Vector2(orbit.yaw,orbit.pitch)
	_normal("near rack")
	await super.capture("rack")
	for close in [KEY_ESCAPE,KEY_1]:
		await _transition(KEY_E,true,"enter-first" if close==KEY_ESCAPE else "enter-again")
		expect(m.modal=="object" and m.inquiry.item=="block" and stage.shop.sample.is_visible_in_tree(),"only inspect under memory label")
		expect(m.inquiry.sheet.options==[["back","返回"]],"exit is not a second recording action")
		expect(logbook.data.notes.filter(func(n):return "青釉" in n).size()==1,"entry added on examine, before closing")
		expect(not stage.offering.lamp.is_visible_in_tree() or not eye.is_position_in_frustum(stage.offering.lamp.global_position),"intact lamp outside close view")
		await super.capture("wood" if close==KEY_ESCAPE else "wood-again")
		await _transition(close,false,"return-first" if close==KEY_ESCAPE else "return-again")
		await frames(8)
		expect(m.modal=="" and m.state=="search" and m.focus=="block","close the east inspection")
		expect(player.global_position.distance_to(origin)<.01 and Vector2(orbit.yaw,orbit.pitch).distance_to(heading)<.01,"restore viewpoint")
		_normal("after rack")
	await super.capture("shelf")
	if not witness_first:
		await _witness()
	expect(logbook.data.notes.filter(func(n):return "青釉" in n).size()==1,"fragment note recorded once")
	expect(logbook.data.notes.filter(func(n):return "工匠" in n).size()==1,"carpenter note preserved")
	await press(KEY_TAB)
	expect(m.modal=="book" and logbook.data.proofs==[[1],[],[]] and logbook.data.photos.size()==1,"optional witness does not add a print")
	await super.capture("east-book")
	await press(KEY_ESCAPE)
	print("EAST ",live_checks," checks, 3 denied, 2 inspections, 1 sealed print ",logbook.data.proofs)
	RenderingServer.frame_pre_draw.disconnect(_presented)
	expect(observed>100,"checked drawn frames")
	print("VISIBLE ",observed," renders, carpenter first ",witness_first)

func _witness() -> void:
	await walk(4.89,-1.35)
	await approach("man")
	expect("瓷响" in m.inquiry.sheet.body and "架上" in m.inquiry.sheet.body,"carpenter account")
	await super.capture("witness")
	await press(KEY_1)
	_normal("after witness")
