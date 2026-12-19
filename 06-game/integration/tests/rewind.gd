extends "res://integration/tests/inquest.gd"
## Inspect every physics sample along the gesture, including sightline and
## front of the sleeve in the passage between the pillar and the door leaf.
func route() -> void:
	await press(KEY_ENTER)
	var dawn: Transform3D = stage.woman.global_transform
	var cup: Vector3 = stage.tea.cup.global_position
	var palm: Vector3 = stage.woman.right.global_position
	await until("rewind",1320)
	var sphere := SphereShape3D.new()
	sphere.radius = .122
	var check := PhysicsShapeQueryParameters3D.new()
	check.shape = sphere
	check.collision_mask = 1|4
	var lab := eye.get_world_3d().direct_space_state
	var hits := 0
	var blocked := 0
	var count := 0
	var invalid := 0
	var off := 0
	var hand := 0
	var post := 0
	send(KEY_E,true)
	for i in 540:
		await frames(1)
		if m.rebuild>=1.:
			break
		count+=1
		var p := eye.global_position
		var point := eye.to_global(Vector3(0,0,-.484))
		var sight := PhysicsRayQueryParameters3D.create(p,point,5)
		check.transform = Transform3D(Basis.IDENTITY,p)
		var occupied := lab.intersect_shape(check,1)
		if not occupied.is_empty():
			if hits%3==0:
				print("EYE ",i," / ",stage.to_local(p)," / ",occupied[0].collider.name)
			hits+=1
		var contact := lab.intersect_ray(sight)
		if m.rebuild>.66:
			for x in [-.22,0.,.22]:
				var forward := eye.to_global(Vector3(x,0,-2.17))
				var hit := lab.intersect_ray(PhysicsRayQueryParameters3D.create(p,forward,1))
				if not hit.is_empty():
					if post<4:
						print("INTERIOR ",m.rebuild," ray ",x," / ",hit.collider.name)
					post+=1
		if not contact.is_empty():
			if blocked<3:
				print("OCCLUDED ",m.rebuild," / ",stage.to_local(p)," / ",contact.collider.name)
			blocked+=1
		var forearm := PhysicsRayQueryParameters3D.create(p,stage.hand.global_position,5)
		var sleeve := lab.intersect_ray(forearm)
		if not sleeve.is_empty():
			if hand%2==0:
				print("SLEEVE ",i," / ",stage.to_local(p)," / ",sleeve.collider.name)
			hand+=1
		if not p.is_finite() or not eye.global_basis.is_conformal():
			invalid+=1
		if m.rebuild>.472 and m.rebuild<.643:
			var center: Vector3 = stage.offering.lamp.to_global(Vector3.UP*.167)
			var aim := eye.unproject_position(center)
			if not Rect2(322.,187.,1276.,698.).has_point(aim):
				off+=1
				if off<=3:
					print("OFF CENTER ",m.rebuild," / ",aim)
		if i%12==0:
			await capture("reverse-%03d"%i)
	send(KEY_E,false)
	await frames(44)
	print("SPINDLE checks ",count," eye ",hits," sight ",blocked," hand ",hand," off ",off," invalid ",invalid)
	expect(hits+blocked+invalid+off+hand==0,"lens penetration or framing")
	expect(m.state=="rewind" and m.rebuild==1.,"await deliberate input")
	print("RETURN interior ",post," player to woman ",dawn.origin.distance_to(stage.woman.global_position)," cup ",cup.distance_to(stage.tea.cup.global_position))
	expect(post==0,"inner post during return")
	expect(not stage.panel.visible and dawn.is_equal_approx(stage.woman.global_transform),"weaver back at the start of the morning")
	expect(palm.distance_to(stage.woman.right.global_position)<.003 and cup.distance_to(stage.tea.cup.global_position)<.009,"hands and tea reset")
	send(KEY_RIGHT,true)
	await frames(48)
	send(KEY_RIGHT,false)
	await frames(5)
	var ankle: Transform3D = stage.stance.boots[1].global_transform
	await frames(49)
	expect(ankle.is_equal_approx(stage.stance.boots[1].global_transform),"no foot movement in a stopped frame")
	send(KEY_E,true)
	await frames(65)
	send(KEY_E,false)
	await frames(10)
	expect(m.rebuild==1. and not stage.panel.visible and dawn.is_equal_approx(stage.woman.global_transform),"repeatable dawn")
