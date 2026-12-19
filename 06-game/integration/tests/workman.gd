extends "res://integration/tests/morning.gd"
## Inspect the carpenter from the floor, first across the bench, then from
## each side of the same aisle. Only navigation and the ordinary use key.
var observations := 0

func _one_note(word: String) -> void:
	expect(logbook.data.notes.filter(func(note):return word in note).size()==1,"one entry per observation "+word)

func _check_sleeves() -> void:
	var actor: Node3D = stage.worker
	var hand: Node3D = stage.work_coat.left
	var socket: Vector3 = actor.left.to_global(Vector3(.039,-.496,.119))
	expect(not actor.left.get_node("SleeveL").is_visible_in_tree(),"retire the oval hand")
	expect(not actor.upper.visible and not actor.lower.visible,"no doubled right sleeve")
	expect(hand.form.palm.is_visible_in_tree() and hand.form.skeleton.get_bone_count()==16,"articulated bare hand")
	expect(hand.global_position.distance_to(socket)<.00001,"unchanged left wrist")
	expect(hand.basis.determinant()<-.999 and hand.form.ends.size()==5,"mirrored left hand")
	var tips: Array[Vector2] = []
	for tip in hand.form.ends:
		expect(tip.global_position.y<socket.y-.022,"fingers hang under the wrist")
		tips.append(eye.unproject_position(tip.global_position))
	var separation := tips[4].distance_to(tips[0])
	expect(separation>4.,"visible thumb separate from index")
	for i in 2:
		var sleeve: MeshInstance3D = actor.get_node("WorkSleeveR" if i==0 else "WorkSleeveL")
		var mat: ShaderMaterial = sleeve.material_override
		var cuff: Vector3 = mat.get_shader_parameter("cuff")
		var end: Vector3 = actor.right.global_position if i==0 else socket
		expect(sleeve.is_visible_in_tree() and sleeve.to_global(cuff).distance_to(end)<.00001,"joined at cuff")
	print("SOCKET ",eye.unproject_position(socket)," thumb gap px ",separation)


func _at_rack() -> void:
	await look(m.to_global(stage.shop.BLOCK))
	await frames(6)
	expect(m.focus=="block" and m.state=="search","rack focus")
	expect(not stage.shop.sample.is_visible_in_tree(),"no later evidence")
	var origin := player.global_position
	var orientation := Vector2(orbit.yaw,orbit.pitch)
	await super.capture("00-rack")
	await press(KEY_E)
	await frames(8)
	expect(m.modal=="object" and stage.shop.sample.is_visible_in_tree(),"later recollection")
	_one_note("青釉")
	expect(m.inquiry.sheet.options==[["back","返回"]],"already recorded before exit")
	await super.capture("01-timber")
	await press(KEY_ESCAPE)
	await frames(8)
	expect(m.modal=="" and m.focus=="block","back at bench")
	expect(origin.distance_to(player.global_position)<.01,"return to original footprint")
	expect(orientation.distance_to(Vector2(orbit.yaw,orbit.pitch))<.01,"return gaze")
	await super.capture("02-return")

func _inspect(target: Vector3, label: String) -> void:
	var actor: Node3D = stage.worker
	await look(actor.to_global(target))
	await frames(7)
	var shoulder: Vector3 = actor.to_global(actor.body.transform*Vector3(-.187,.42,0.))
	var elbow: Vector3 = actor.to_global(actor.lower.position)
	var wrist: Vector3 = actor.right.global_position
	var camera_pos: Vector3 = stage.to_local(eye.global_position)
	_check_sleeves()
	print("OBSERVER ",label," eye ",camera_pos," aim ",orbit.yaw," ",orbit.pitch," focus ",m.focus," shoulder ",eye.unproject_position(shoulder)," elbow ",eye.unproject_position(elbow)," wrist ",eye.unproject_position(wrist))
	expect(actor.is_visible_in_tree() and not stage.shop.sample.is_visible_in_tree(),"only morning figure "+label)
	expect(actor.position.distance_to(stage.WORKER)<.001 and absf(actor.rotation.y+.55)<.001,"carpenter mark")
	expect(eye.is_position_in_frustum(shoulder) and eye.is_position_in_frustum(wrist),"shoulder and wrist framed "+label)
	expect(shoulder.distance_to(elbow)<.37 and elbow.distance_to(wrist)<.37,"natural reach "+label)
	expect(m.focus=="man" and m.state=="search","witness from "+label)
	await super.capture(label)
	observations+=1

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	await oil()
	expect(m.state=="search" and logbook.data.proofs==[[1],[],[]],"enter third dawn")
	await walk(.64,.74)
	await walk(1.31,-1.116)
	await walk(3.76,-1.39)
	await _at_rack()
	var sites := [Vector2(3.76,-1.39),Vector2(4.29,-1.55),Vector2(4.86,-1.37),Vector2(4.92,-1.76),Vector2(5.01,-1.99)]
	for i in sites.size():
		var p: Vector2 = sites[i]
		await walk(p.x,p.y)
		await _inspect(Vector3(-.067,1.265,.017),"hand-%02d"%i)
		await _inspect(Vector3(.0,1.427,.04),"look-%02d"%i)
	# Look down at the resting hand without moving the worker or the arm.
	await look(stage.worker.to_global(Vector3(.22,.872,.17)))
	await frames(8)
	await super.capture("wrist-close")
	await look(stage.worker.to_global(Vector3(-.242,1.02,.10)))
	await frames(8)
	await super.capture("cuff-close")
	await approach("man")
	expect(m.modal=="page" and "瓷响" in m.inquiry.sheet.body and "架上" in m.inquiry.sheet.body,"unchanged testimony")
	await super.capture("03-page")
	await press(KEY_1)
	expect(logbook.data.notes.filter(func(note):return "工匠" in note).size()==1,"single testimony")
	expect(logbook.data.notes.filter(func(note):return "青釉" in note).size()==1,"single fragment")
	expect(observations==10 and logbook.data.serial==1 and logbook.data.proofs==[[1],[],[]],"no extra print or proof")
	print("WORKMAN ",observations," views / one plate / original answer")
	if OS.get_cmdline_user_args().has("--hands-only"):
		return

	# Revisit in the other order and close each interaction with the other key.
	await approach("man")
	await press(KEY_ESCAPE)
	await walk(4.86,-1.37)
	await walk(3.76,-1.39)
	await approach("block")
	_one_note("青釉")
	expect(m.inquiry.sheet.options==[["back","返回"]],"same prompt after returning")
	await super.capture("04-again")
	await press(KEY_1)
	for i in 2:
		await press(KEY_TAB)
		expect(m.modal=="book","reopen notebook")
		_one_note("工匠")
		_one_note("青釉")
		await super.capture("05-notes-%d"%i)
		await press(KEY_ESCAPE)
	await walk(1.31,-1.116)
	await walk(.64,.74)
	await walk(.24,2.81)
	await red()
	await fly()
	await reveal()
	await future()
	_one_note("工匠")
	_one_note("青釉")
	expect(m.state=="end" and logbook.data.verified==[true,true,true],"optional notes through ending")
	if clean:
		expect(logbook.data.proofs==[[1],[2,4,3],[6,5]] and logbook.data.photos.size()==6,"original evidence ids")
	print("NOTES one pot fragment and one carpenter at ending ",logbook.data.proofs)

func capture(tag: String) -> void:
	if tag in ["01-morning","02-blame","04h-tea","07-oil","29-proof","50-proof","63-stitch","81-end"]:
		await super.capture(tag)
