extends "res://integration/tests/morning.gd"
## Measure the heel and toe against the surviving terrace in desk space.
## No direct access to the walk targets, poses or camera controls.
var previous := {}
var slip := .0
var error := .0
var lowest := INF
var highest := .0
var both_up := 0
var frames_seen := 0
var contacts := 0
var last_tick := -1

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	physics_frame.connect(sample)
	await super.route()
	print("GAIT frames ",frames_seen," planted intervals ",contacts," drift mm ",slip*1000.,
			" min/max height mm ",lowest*1000.," ",highest*1000.," rig mm ",error*1000.,
			" no contact ",both_up)
	expect(frames_seen>290 and contacts>350,"arrived, turned and stopped")
	expect(slip<.0003 and lowest>.0 and lowest<.006 and highest>.04,"ground contact and swing clearance")
	expect(both_up==0 and error<.0003,"supported, with the skin at the shoe")

func capture(_label: String) -> void:
	pass

func sample() -> void:
	if m.state!="tomorrow" or not stage.tomorrow.child.visible:
		return
	var frame := roundi(m.age*60.)
	if last_tick==frame:
		return
	last_tick = frame
	frames_seen+=1
	var visitor = stage.tomorrow
	var support := false
	for i in 2:
		var step = visitor.steps[i]
		var shoe: Node3D = step.shoe
		var heel: Vector3 = visitor.to_local(shoe.to_global(Vector3(0,-.055,-.056)))
		var toe: Vector3 = visitor.to_local(shoe.to_global(Vector3(0,-.055,.101)))
		var bone: Transform3D = step.rig.get_bone_global_pose(1)
		var ankle: Vector3 = step.leg.to_global(bone*(Vector3.DOWN*step.CALF))
		error = maxf(error,ankle.distance_to(shoe.global_position))
		var level := minf(heel.y,toe.y)
		lowest = minf(lowest,level)
		highest = maxf(highest,level)
		if level<.006:
			support = true
		if maxf(heel.y,toe.y)<.0036 and absf(heel.y-toe.y)<.00008:
			var contact := heel.lerp(toe,.5)
			if previous.has(i):
				slip = maxf(slip,contact.distance_to(previous[i]))
				contacts+=1
			previous[i] = contact
		else:
			previous.erase(i)
	if not support:
		both_up+=1
	if metal and not snaps.is_empty() and frame in [11,34,49,64,80,91,126,145,164,202]:
		screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		for k in 2:
			RenderingServer.force_draw(false)
		screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
		var image := screen.get_texture().get_image()
		expect(image.save_jpg(snaps.path_join("walk-%03d.jpg"%frame),.96)==OK,"step frame")
