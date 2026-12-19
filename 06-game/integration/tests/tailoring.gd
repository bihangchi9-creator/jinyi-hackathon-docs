extends "res://integration/tests/morning.gd"
## Reach the weaver from nine sight lines. Both passes of the same instant
## must drive the same gaze, sleeves, hands and cloth without changing the case.

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	await oil()
	var actor: Node3D = stage.woman
	var measurements := {}
	var visits := 0
	await walk(-2.982,2.929)
	await walk(-2.934,1.36)
	for v in [Vector3(-2.934,1.36,1.319), Vector3(-2.56,.694,1.292), Vector3(-2.55,.409,1.416), Vector3(-1.979,.33,1.374), Vector3(-1.904,-.265,1.392), Vector3(-2.021,.276,1.084), Vector3(-2.704,.551,1.267), Vector3(-2.94,.591,1.396), Vector3(-2.815,.249,1.365)]:
		await walk(v.x,v.y)
		var target: Vector3 = stage.to_global(Vector3(actor.position.x,v.z,actor.position.z+.058))
		await look(target)
		await frames(10)
		var gap := eye.global_position.distance_to(target)
		print("NEAR ",visits," ",stage.to_local(eye.global_position)," target ",v.z," gap ",gap," focus ",m.focus)
		var label := "visit-%02d"%visits
		expect(m.state=="search" and m.focus=="woman","reach weaver "+label)
		visits+=1
		await super.capture(label)
	expect(visits==9 and logbook.data.photos.size()==1,"camera changes only")
	await walk(-2.994,1.255)
	await approach("woman")
	await press(KEY_1)
	await walk(-3.78,1.107)
	await approach("loom")
	await press(KEY_1)
	await until("gesture",35)
	for frame in [42,216,426,480,526,715,779,888,779,715,526,480,426,216,42]:
		await swipe(frame)
		var grip := [stage.panel.dominant, stage.panel.other, actor.body.transform, actor.head.transform]
		for key in ["glance","blink","worry","speak"]:
			var pose = actor.expression.get_shader_parameter(key)
			expect(pose!=null,"expression "+key)
			grip.append(pose)
		expect(stage.framed("gesture"),"gesture sight line "+str(frame))
		var returning := measurements.has(frame)
		if returning:
			expect(measurements[frame]==grip,"identical grip, head and expression "+str(frame))
		else:
			measurements[frame] = grip
		await super.capture(("back-" if returning else "lift-")+"%03d"%frame)
	for part in [actor.body.get_node("Robe"),actor.head.get_node("Profile")]:
		var mesh: Mesh = part.mesh
		var a := mesh.surface_get_arrays(0)
		var ns:PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var bad := 0
		for n in ns:
			if not n.is_finite() or n.length_squared()<.98:
				bad+=1
		print("FACE ",part.name," vertices ",ns.size()," normals out ",bad," bounds ",part.get_aabb())
		expect(bad==0,"finite normals "+part.name)
	expect(measurements.size()==8 and logbook.data.photos.size()==1, "no extra photos")
	print("DRAPE ",measurements.keys()," forward and return")

func capture(tag: String) -> void:
	if tag in ["01-morning","02-blame","04h-tea","07-oil"]:
		await super.capture(tag)
