extends "res://integration/tests/walk.gd"
## Adversarial input in the normal opening, then isolated geometry tolerances.

func menu(code: Key) -> void:
	for down in [true,false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		screen.push_input(ev,true)
		await frames(2)

func route() -> void:
	var rig: Node3D = memory.rig
	var loom: Node3D = memory.prologue.loom
	var count := game.find_children("*","",true,false).size()
	key(KEY_J,true)
	await frames(71)
	expect(memory.pulling and rig.slide>.1,"keyboard alternate")
	await menu(KEY_ESCAPE)
	expect(paused and not memory.pulling,"pause cancels grasp")
	var age: float = memory.age
	await frames(103)
	expect(memory.age==age,"paused physics clock")
	await menu(KEY_ESCAPE)
	await frames(154)
	expect(not paused and memory.stage==&"opening" and not memory.pulling,"resume while held")
	key(KEY_J,false)
	await frames(11)
	mouse(true)
	key(KEY_SPACE,true)
	await frames(153)
	expect(memory.stage==&"opening" and not memory.pulling,"no bimanual bypass")
	key(KEY_SPACE,false)
	mouse(false)
	await frames(24)
	mouse(true)
	await frames(426)
	expect(memory.stage==&"morning" and not memory.pulling,"hold across cut")
	mouse(false)
	await frames(12)
	await walk(-.34,3.42)
	await look(memory.at("Threshold")+Vector3.UP*1.45)
	key(KEY_W,true)
	await frames(104)
	key(KEY_W,false)
	await frames(8)
	await capture("closed")
	expect(memory.to_local(player.position).z<4.12 and rig.slide==0.,"touch cannot raise a closed gate")
	for i in 3:
		await menu(KEY_ESCAPE)
		await menu(KEY_R)
		await frames(22)
		expect(memory.stage==&"opening" and not paused and memory.pull==0.,"restart in place")
		expect(game.find_children("*","",true,false).size()==count,"restart leaked a scene")
	var occupied := Vector3(.09,.0,4.42)
	rig.set_load(1.,0.,Vector3.ZERO)
	rig.set_load(.0,0.,occupied)
	expect(rig.gate.position.y>1.79,"safety pawl")
	rig.set_load(.0,0.,Vector3.ZERO)
	expect(rig.gate.position.y<.001,"released pawl")
	rig.set_load(1.,1.,Vector3.ZERO)
	expect(rig.bearing,"wedge touches strap")
	rig.wedge.position.x += .116
	expect(not rig.bearing,"unseated wedge cannot support the gate")
	rig.set_load(1.,1.,Vector3.ZERO)
	rig.wedge.hide()
	expect(not rig.bearing,"missing support")
	for i in 2:
		loom.row = i
		for delta in [-.06,-.05,.0,.05,.06]:
			loom.x = loom.edge(i)+delta
			expect(loom.fits()==(absf(delta)<=.05),"inclusive edges")
		var target: Vector3 = [rig.SINGLE,rig.DOUBLE][i]
		for length in [.089,.091]:
			rig.ring.position = target+Vector3.RIGHT*length
			for rotation in [14.99,15.01]:
				rig.latch.rotation.z = deg_to_rad(rotation)
				expect((rig.seated()==i)==(length<=.09 and rotation<15.),"ring position and angle")
	print("SAFETY / pause, lockout, passage, three restarts, gate, weft and latch")
