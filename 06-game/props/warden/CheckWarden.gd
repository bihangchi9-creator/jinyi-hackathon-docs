extends SceneTree
## 独立运行此脚本，测试无需主场景、相机、玩家输入或全局事件。
var failures := 0
var checks := 0
var hits := 0
var full_turns := 0
var last_value := 0.0
var reliable := true

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
	else:
		print("PASS ", label)

func wait_steps(count: int) -> void:
	for step in count:
		await physics_frame

func _run() -> void:
	var sample = load("res://props/warden/PickupSample.tscn").instantiate()
	root.add_child(sample)
	await process_frame
	await process_frame
	var w = sample.actor
	var p: AnimationPlayer = w.player
	var case_obj = sample.item
	var sk: Skeleton3D = w.skeleton
	var seat: Marker3D = sample.stand.get_node("Seat")
	var shape: CollisionShape3D = case_obj.get_node("Body/Shell")
	var start: Vector3 = Vector3(0.0, 555.0 / 540.0, -360.0 / 540.0)
	check(sk.get_bone_count() == 37 and sk.find_bone("Relic") == w.socket.bone_idx, "skeleton + attachment")
	check(Transform3D.IDENTITY.is_equal_approx(w.transform) and w.get_node("Rig").transform.is_equal_approx(Transform3D.IDENTITY), "unscaled identity root")
	check(sk.get_bone_global_pose(sk.find_bone("LeftToes")).origin.z < sk.get_bone_global_pose(sk.find_bone("LeftFoot")).origin.z, "forward -Z")
	for part in [sk.get_node("Visage"), sk.get_node("Bronze"), sk.get_node("Garment"), case_obj.ring, case_obj.get_node("Visual/Vessel"), sample.stand.get_node("Visual/Stone")]:
		var ok := true
		for surface in part.mesh.get_surface_count():
			var mat: StandardMaterial3D = part.mesh.surface_get_material(surface)
			ok = ok and mat != null and mat.albedo_texture != null and mat.albedo_texture.get_width() > 0
		check(ok, "materials " + str(part.name))
	var frames := {"Walk":64, "Patrol":100, "Jump":108, "Retrieve":156, "Carry":72, "Swim":126, "Idle":204, "Hold":192}
	for name in frames:
		var anim := p.get_animation(name)
		var looping: bool = name not in ["Jump", "Retrieve"]
		var ok := anim.get_track_count() == 40 and anim.loop_mode == (Animation.LOOP_LINEAR if looping else Animation.LOOP_NONE)
		for t in anim.get_track_count():
			var last := anim.track_get_key_count(t) - 1
			ok = ok and last == frames[name] and absf(anim.track_get_key_time(t, last) - last / 60.0) < 0.0001
			if looping:
				ok = ok and anim.track_get_key_value(t, 0).is_equal_approx(anim.track_get_key_value(t, last))
		check(ok, "sampling and loop " + name)
	w.play_clip(&"Walk")
	p.seek(16.0 / 60.0, true)
	w.play_clip(&"Patrol")
	check(absf(p.current_animation_position * 60.0 - 25.0) < 0.01, "gait phase")
	w.play_clip(&"Idle", 0.0, true)
	var lid := sk.find_bone("UpperLid")
	var neutral := sk.get_bone_pose_position(lid).y
	p.seek(74.0 / 60.0, true)
	check(sk.get_bone_pose_position(lid).y < neutral - 0.004, "blink")
	sample.reset_sample()
	case_obj.state_changed.connect(func(id, value):
		reliable = reliable and id == &"warden_ring" and value >= 0 and value <= 1 and is_equal_approx(value, case_obj.ring_value())
		last_value = value
		if is_equal_approx(value, 1.0):
			full_turns += 1)
	w.grip_closed.connect(func(): hits += 1)
	check(case_obj.global_position.is_equal_approx(start) and absf(seat.global_position.y - 37.0 / 540.0 - 518.0 / 540.0) < 0.00001, "seated")
	case_obj.blocked = true
	check(not case_obj.drive_ring(1.0) and not sample.start_pickup(), "blocked")
	await wait_steps(6)
	check(case_obj.ring_value() == 0.0, "blocked ring held")
	case_obj.blocked = false
	case_obj.drive_ring(1.0)
	await wait_steps(8)
	check(case_obj.ring_value() > 0.05 and case_obj.ring_value() < 0.9 and not sample.start_pickup(), "partial turn")
	case_obj.release_ring()
	await wait_steps(20)
	check(case_obj.ring_value() < 0.001, "release returns")
	for frame in 35:
		case_obj.drive_ring(1.0)
		await physics_frame
	check(full_turns == 1 and last_value > 0.999 and reliable and absf(case_obj.ring.rotation_degrees.x - 75.0) < 0.001, "one limit event per turn")
	case_obj.reset_prop()
	w.position.x += 0.1
	check(not sample.start_pickup(), "wrong stance")
	sample.reset_sample()
	check(sample.start_pickup() and not sample.start_pickup(), "start, no reentry")
	await wait_steps(35)
	check(hits == 0 and case_obj.global_position.is_equal_approx(start), "no premature transfer")
	sample.reset_sample()
	check(not sample.taking and not case_obj.carried and w.clip == &"Idle", "cancel before grip")
	sample.start_pickup()
	var deviation := 0.0
	for frame in 91:
		await physics_frame
		if p.current_animation_position <= 1.2:
			deviation = maxf(deviation, sk.get_bone_global_pose(sk.find_bone("Relic")).origin.distance_to(start))
	check(deviation < 0.0001, "no sink through frame 72")
	check(hits == 1 and shape.disabled and case_obj.get_parent() == w.socket and not case_obj.drive_ring(1.0), "transfer exactly once")
	check(case_obj.global_position.y > 1.065, "lift above seat")
	await wait_steps(90)
	check(w.clip == &"Hold" and not sample.taking and hits == 1, "retrieve into hold")
	w.play_clip(&"Carry")
	await wait_steps(40)
	check(case_obj.global_position.distance_to(w.global_position + Vector3(0, 1.12, -0.34)) < 0.06, "follow while carrying")
	sample.reset_sample()
	await wait_steps(3)
	check(case_obj.get_parent() == sample and not shape.disabled and case_obj.global_position.is_equal_approx(start) and not case_obj.carried, "reset restores collision")
	case_obj.operate(&"pressed", 0.6, 0.016)
	await wait_steps(16)
	check(is_equal_approx(case_obj.ring_value(), 0.6) and case_obj.contact_position().is_finite(), "contact operation")
	case_obj.operate(&"released", 0.0, 0.016)
	await wait_steps(15)
	check(is_zero_approx(case_obj.ring_value()), "contact released")
	var figure = load("res://models/warden/DoorPose.tscn").instantiate()
	root.add_child(figure)
	figure.position = Vector3(0.2, 7.20, -39.55)
	figure.rotation.y = PI
	var max_error := 0.0
	var bone: int = figure.rig.find_bone("RightHand")
	for t in [0.0, 0.4, 0.4, 1.0, 0.3, 0.0]:
		figure.set_lift(t)
		await wait_steps(3)
		var tip: Vector3 = figure.rig.to_global(figure.rig.get_bone_global_pose(bone).origin)
		var height: Vector3 = Vector3.UP * 0.38 * t
		max_error = maxf(max_error, tip.distance_to(Vector3(-0.105, 8.35, -39.25) + height))
		max_error = maxf(max_error, figure.grip.global_position.distance_to(Vector3(-0.105, 8.43, -39.11) + height))
	check(max_error < 0.001, "doorway lift, pause and release")
	figure.queue_free()
	sample.queue_free()
	await process_frame
	print("WARDEN ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)
