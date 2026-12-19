extends "res://integration/tests/safety.gd"
## Load a real JSON slot through the pause menu for every milestone. Use a
## unique scratch file, never overwrite the slot owned by a real visitor.

func route() -> void:
	var w: RefCounted = memory.waypoints
	var r: RefCounted = memory.prologue
	var nodes := game.find_children("*","",true,false).size()
	expect(not w.writable,"the embedded fixture is isolated")
	w.path = "user://qa-waypoints-%d-%d.json" % [OS.get_process_id(),Time.get_ticks_usec()]
	if FileAccess.file_exists(w.path):
		failures += 1
		return
	w.writable = true
	var ids: Array = w.TITLES.keys()
	ids.reverse()
	for id in ids:
		await menu(KEY_ESCAPE)
		w.elapsed = 133.66
		w.slot = &""
		w.record(id)
		w.load_slot()
		expect(w.slot==id and absf(w.saved_seconds-133.7)<.014,"round trip "+str(id))
		if id==&"seen":
			await capture("paused")
		await menu(KEY_C)
		await frames(19)
		var target: StringName = {&"first_row":&"weave",&"tension":&"switch",&"seen":&"sync",&"end":&"today"}.get(id,id)
		expect(memory.stage==target and not paused,"menu resume "+str(id))
		expect(w.elapsed>=133.6 and w.elapsed<135.,"timer "+str(id))
		expect(not memory.pulling and not memory.raising and not r.steering,"no stale hold")
		expect(player.is_on_floor() and player.position.is_finite(),"legal spawn")
		expect(game.find_children("*","",true,false).size()==nodes,"no duplicate actor on load")
		match id:
			&"first_row",&"carry":
				expect(r.loom.row==(1 if id==&"first_row" else 2),"saved weft")
			&"switch",&"tension",&"leave":
				expect(r.first and not r.second and r.rig.slide==1.,"first rescue")
				expect(r.rig.seated()==(0 if id==&"switch" else 1),"physical latch")
				if id==&"tension":
					expect(r.rack.relief==1. and not r.rack.secured,"slack reset")
					await capture("return-tension")
			&"third":
				expect(r.first and r.second and not r.rig.bearing,"proof is not physical support")
			&"retract",&"sync",&"seen":
				expect(r.rig.bearing and r.rack.secured and memory.tied==2,"second rescue")
				expect(memory.seen==(id==&"seen") and memory.echo.visible==(id==&"retract"),"echo restored")
			&"last":
				expect(not memory.guard.visible and memory.blocker.collision_layer==0 and player.anchored,"return A")
			&"ashes",&"today",&"end":
				expect(memory.eras.hall.collision_layer==0 and memory.eras.bases.collision_layer==4,"ruins")
				expect(memory.desk.visible==(id!=&"ashes"),"paper visible")
		print("RESUME ",id," / ",memory.stage," / ",player.position)
	await menu(KEY_ESCAPE)
	await menu(KEY_G)
	await menu(KEY_M)
	await menu(KEY_4)
	await menu(KEY_5)
	await capture("preferences")
	var note: String = memory.feedback.pause_note.text
	expect("声音 关" in note and "画质 轻量" in note and "提示 关" in note and "回梭辅助 开" in note,"pause choices")
	await menu(KEY_R)
	expect(w.slot==&"morning" and w.elapsed==0.,"opening keeps existing progress")
	w.elapsed = 7.1
	w.record(&"morning")
	w.load_slot()
	expect(absf(w.saved_seconds-7.1)<.014,"same milestone in a fresh run")
	var scratch := FileAccess.open(w.path,FileAccess.WRITE)
	scratch.store_string("{\"format\":\"tianyi-v1\",\"at\":\"unknown\",\"time\":-27}")
	scratch.close()
	w.load_slot()
	expect(w.slot==&"" and not w.resume(),"invalid slot rejected")
	w.writable = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w.path))
