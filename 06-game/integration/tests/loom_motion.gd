extends "res://integration/tests/atelier.gd"
## The same sweep in Metal before and after material edits. The four probes
## at each end describe the projected upper shed. Used for shimmer checks.
var film := "--sequence" in OS.get_cmdline_user_args()
var frame_id := 0
var probes: FileAccess

func route() -> void:
	await oil()
	await walk(-2.982,2.929)
	await walk(-2.934,1.36)
	await walk(-3.78,1.107)
	desk = stage.shop.loom
	close_ups = true
	await look(m.to_global(m.inquiry.spots.loom))
	await frames(12)
	if metal and film:
		probes = FileAccess.open(snaps.path_join("probes.csv"),FileAccess.WRITE)
		probes.store_line("frame,ax,ay,bx,by,cx,cy,dx,dy")
	# A sideways step crosses the field of fine warp. Watch until fully still.
	key(KEY_D,true)
	await roll(9,true)
	key(KEY_D,false)
	await roll(19,true)
	key(KEY_A,true)
	await roll(9,true)
	key(KEY_A,false)
	await roll(22,true)
	if probes:
		probes.close()
	await capture("side-rest")
	await approach("loom")
	await press(KEY_2)
	await until("cloth",34)
	await roll(9)
	await swipe(88)
	await roll(14)
	await press(KEY_ENTER)
	await until("motif",35)
	await press(KEY_2)
	await until("thread",20)
	await roll(14)
	# A real click on the bamboo. A short pass and an overrun must both be
	# recoverable. The last pass uses no assistance and is released by hand.
	var pos := eye.unproject_position(desk.shuttle.to_global(Loom.Tools.PINCH))
	pick(pos,true)
	await roll(25)
	var slip := desk.shuttle.position
	pick(pos,false)
	await roll(5)
	await capture("slack-short")
	expect(m.grip=="" and not logbook.data.woven and "还没" in m.tip,"too short with mouse")
	expect(desk.shuttle.position.distance_to(slip)<.027,"short recoil starts at the released point")
	await roll(29)
	await press(KEY_G)
	expect(not m.assist,"manual")
	send(KEY_E,true)
	await roll(88)
	await capture("inside-edge")
	await roll(121)
	await capture("beyond-edge")
	expect(not m.inquiry.hot and desk.x<.01,"allow overrun")
	send(KEY_E,false)
	await roll(9)
	await capture("slack-long")
	expect("越界" in m.tip and not logbook.data.woven,"long pass rebounds")
	await roll(30)
	send(KEY_E,true)
	await roll(84)
	await capture("manual")
	expect(desk.fits() and m.inquiry.hot,"manual edge")
	send(KEY_E,false)
	pump()
	await roll(31)
	expect(m.state=="cloth" and logbook.data.woven and logbook.data.photos.size()==2,"one good return")
	await capture("returned")
	await press(KEY_TAB)
	await roll(23)
	await capture("result")

func roll(count: int,measure := false) -> void:
	for i in count:
		await frames(1)
		if m.state=="thread":
			var gap := INF
			for right in stage.hand.form.ends:
				var tip: Vector3 = right.global_position
				for left_tip in desk.left.form.ends:
					gap = minf(gap,tip.distance_to(left_tip.global_position))
			expect(gap>.022,"fingertips intersect")
		if not film or not metal:
			continue
		if measure:
			var row := PackedStringArray([str(frame_id)])
			for z in [-.231,.055]:
				var level: float = Loom.Frame.BED+Loom.Frame.RISE*(Loom.Frame.FELL-z)/.399
				for x0 in [-.296,.296]:
					var uv := eye.unproject_position(desk.to_global(Vector3(x0,level,z)))
					row.append(str(uv.x))
					row.append(str(uv.y))
			probes.store_csv_line(row)
		screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		RenderingServer.force_draw(false)
		var img := screen.get_texture().get_image()
		screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
		expect(img.save_jpg(snaps.path_join("take-%04d.jpg"%frame_id),.963)==OK,"sequence")
		frame_id+=1
