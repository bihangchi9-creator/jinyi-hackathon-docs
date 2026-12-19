extends "res://integration/tests/red.gd"
## 1080p 2x MSAA. Fixed simulation cost only, never a real-time FPS reading.
## Each sample submits one render of this viewport including physics,
## animation, audio and UI. A hidden macOS window may skip or add outer draws.
var submissions := 0
var keep := false
var empty := 0

func submitted() -> void:
	if screen.render_target_update_mode == SubViewport.UPDATE_DISABLED:
		return
	submissions+=1
	if screen.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)<2:
		empty+=1

func draw_once() -> void:
	screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	RenderingServer.force_draw(false,1./60.)
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED

func capture(label: String) -> void:
	if keep:
		await super.capture(label)

func _sample(tag: String, n: int, warm := 18) -> void:
	for i in warm:
		await process_frame
		draw_once()
	var durations := PackedInt64Array()
	var total := 0
	var prior := submissions
	var blank := empty
	var start := Time.get_ticks_usec()
	for i in n:
		await process_frame
		draw_once()
		var now := Time.get_ticks_usec()
		durations.append(now-start)
		total+=now-start
		start=now
	var drawn := submissions-prior
	expect(drawn==n,"unexpected draw count during "+tag)
	expect(empty==blank,"empty sample during "+tag)
	expect(screen.size==Vector2i(1920,1080),"fixed resolution")
	durations.sort()
	var median := durations[n/2]*.001
	var p95 := durations[ceili(n*.95)-1]*.001
	var p99 := durations[ceili(n*.99)-1]*.001
	print("PROFILE ",tag," ticks ",n," draws ",drawn," avg %.2f p50 %.2f p95 %.2f p99 %.2f ms"%[total*.001/n,median,p95,p99])
	keep = true
	await capture(tag)
	keep = false

func route() -> void:
	if not metal:
		expect(false,"a graphics session is required")
		return
	screen.msaa_3d = Viewport.MSAA_2X
	RenderingServer.render_loop_enabled = false
	RenderingServer.frame_post_draw.connect(submitted)
	await oil()
	await walk(-2.982,2.929)
	await walk(-2.934,1.36)
	await walk(-3.78,1.107)
	await look(m.to_global(m.inquiry.spots.loom))
	await _sample("01-floor",180)
	await approach("loom")
	await press(KEY_2)
	await until("cloth",35)
	await swipe(360)
	await _sample("02-cloth",180)
	await swipe(88)
	await press(KEY_ENTER)
	await until("motif",32)
	await press(KEY_2)
	await until("thread",20)
	await _sample("03-hands",180)
	send(KEY_E,true)
	await _sample("04-return",120,0)
	expect(m.inquiry.hot,"helper catches at the colour boundary")
	send(KEY_E,false)
	pump()
	await frames(22)
	expect(m.state=="cloth" and logbook.data.woven,"one successful return")
	await _sample("05-woven",180)
	await press(KEY_TAB)
	expect(m.modal=="book","pause for the album")
	await _sample("06-record",120)
