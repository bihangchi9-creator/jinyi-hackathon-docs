extends "res://integration/tests/inquest.gd"
## Sample the whole shot, not only the subtitle frame. Projection alone cannot
## catch an interior column standing between the lens and the fabric.
func route() -> void:
	await press(KEY_ENTER)
	await until("opening",360)
	var samples := 0
	var obscured := 0
	var start := -1
	var last_hit := -1
	var check := PhysicsShapeQueryParameters3D.new()
	check.shape = SphereShape3D.new()
	check.shape.radius = .146
	check.collision_mask = 5
	var space := eye.get_world_3d().direct_space_state
	while m.state=="opening" and samples<395:
		await frames(1)
		if m.state!="opening":
			break
		check.transform = Transform3D(Basis.IDENTITY,eye.global_position)
		if not stage.framed("opening") or not space.intersect_shape(check,1).is_empty():
			if start<0:
				start = samples
				await capture("bad-first")
			last_hit = samples
			obscured+=1
		if samples in [1,43,97,148,181,221,252,296,318]:
			await capture("opening-%03d" % samples)
		samples+=1
	print("BLAME checks ",samples," hidden ",obscured," first ",start," last ",last_hit)
	expect(samples>300 and obscured==0,"opening sight")
