extends "res://integration/tests/red.gd"

func route() -> void:
	await oil()
	await walk(-2.982,2.929)
	await walk(-2.934,1.36)
	await approach("woman")
	await press(KEY_1)
	await walk(-3.78,1.107)
	await approach("loom")
	await press(KEY_1)
	await until("gesture",35)
	var fabric: MeshInstance3D = stage.panel
	var seen := []
	for at in [0,167,249,340,455,521,611,655,687,723,761,830,980]:
		await swipe(at)
		await capture("motion-%03d"%at)
		var p: Vector3 = stage.woman.right.to_global(Vector3(-.017,-.022,-.121))
		var q: Vector3 = fabric.hand.to_global(Vector3(-.017,-.022,-.121))
		expect(p.distance_to(fabric.to_global(fabric.dominant))<.002 and q.distance_to(fabric.to_global(fabric.other))<.002,"two grips in contact")
		for j in [p,q]:
			var center := eye.unproject_position(j)
			expect(Rect2(272,168,1355,682).has_point(center),"grips out of frame "+str(at)+" "+str(center))
		seen.append([p,q])
	await swipe(455)
	expect(seen[4][0].distance_to(fabric.to_global(fabric.dominant))<.0001,"same grip when stepping backwards")
	await capture("motion-back")
