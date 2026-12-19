extends "res://integration/tests/inquest.gd"
## Real high resolution wheel input on either side of the last visible
## flame. At the contact plane, the billboard's root stays on the wick
## even while the vessel rotates away from the viewer.
const POINTS := [.382,.410,.427,.432726,.432926,.460,.47392,.474062879,.5,.54,.626]
var seen := {}
var error := .0
var bell_anchor: Vector3
var cord_anchor: Vector3

func turn(u: float, tag: String) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_WHEEL_UP if u>m.rebuild else MOUSE_BUTTON_WHEEL_DOWN
	ev.factor = absf(u-m.rebuild)/.026
	ev.pressed = true
	screen.push_input(ev,true)
	ev.pressed = false
	screen.push_input(ev,true)
	await frames(32)
	var o = stage.offering
	expect(absf(u-m.rebuild)<.000001,"wheel sample "+str(u))
	expect(stage.hand.bell.position==bell_anchor and stage.hand.thread.position==cord_anchor,"knots hold on the moving wrist")
	expect(o.wick.visible==(u>.47392),"wick visibility "+str(u))
	var tip: Vector3 = o.lamp.to_global(Vector3.UP*.358)
	var quad := o.wick.mesh as QuadMesh
	var base: Vector3 = o.wick.global_position
	var shift: float = o.flame_mat.get_shader_parameter("base_shift")
	var life: float = o.flame_mat.get_shader_parameter("life")
	base += eye.global_basis.y*(shift-quad.size.y*.18)*(.125+.875*life)
	var point := eye.unproject_position(tip)
	var screen_diff := point.distance_to(eye.unproject_position(base))
	var diff := base.distance_to(tip)
	if o.wick.visible:
		error = maxf(error,screen_diff)
		expect(diff<.00001 and screen_diff<.15,"root stays on wick "+str(u))
	var now: Array = [o.shards.visible,o.wick.visible,o.lamp.global_transform,o.fragments[17].global_transform if o.shards.visible else Transform3D.IDENTITY,stage.scene_time,o.pool.light_energy]
	if seen.has(u):
		var prior: Array = seen[u]
		expect(now[0]==prior[0] and now[1]==prior[1] and now[2].is_equal_approx(prior[2]) and now[3].is_equal_approx(prior[3]) and absf(now[4]-prior[4])<.00001 and absf(now[5]-prior[5])<.0001,"same light and pose")
	else:
		seen[u]=now
	print("WICK ",tag," ",u," hit ",o.hit," visible ",o.wick.visible," root px ",screen_diff," point ",point)
	await capture(tag+"-%09d"%roundi(u*1000000000.))

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	await press(KEY_ENTER)
	await until("rewind",1320)
	await frames(51)
	bell_anchor = stage.hand.bell.position
	cord_anchor = stage.hand.thread.position
	for u in POINTS:
		await turn(u,"rewind")
	for i in range(POINTS.size()-2,-1,-1):
		await turn(POINTS[i],"return")
	print("TIP drift pixels ",error," positions ",seen.size())
