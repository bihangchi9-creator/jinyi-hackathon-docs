extends "res://integration/tests/morning.gd"
## A full input route to the last object. Also exercise the global hint budget
## at the plinth and compare the child's skinned fingertip to the record.
const Record = preload("res://integration/embers/kesi/record.gd")
var checks := 0
var worst := .0
var closest := 9999.
var claims := {}

func _rejected(index: int, why: String) -> void:
	expect(m.modal=="book" and m.error=="这组推断与留影不符。"+why,"reject without counting incorrect fields")
	expect(logbook.selected==claims[index] and logbook.data.proofs[index].is_empty(),"keep photos without recording the answer")
	print("DENY ",index," ",logbook.parts," ",logbook.selected," ",m.error)

func _revise(index: int, key: Key) -> void:
	await press(key)
	expect(m.error.is_empty() and logbook.selected==claims[index] and logbook.data.proofs[index].is_empty(),"clear feedback on revision only")

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	await super.route()
	for i in [1,2]:
		expect(claims.has(i) and logbook.data.proofs[i]==claims[i],"record only the successful selection for "+str(i))
	expect(checks>=2,"checked gesture through ending")
	print("VISITOR ",checks," worst miss mm ",worst*1000.," nearest knot px ",closest)

func _pointing(label: String) -> void:
	var t = stage.tomorrow
	var p = t.pointer
	var tip: Vector3 = p.form.ends[0].global_position
	var joint: Vector3 = p.form.bones[3].global_position
	var ray := joint.direction_to(tip)
	var origin: Vector3 = t.paper.to_local(tip)
	var axis: Vector3 = t.paper.global_basis.inverse()*ray
	var target := Vector3(Record.CENTRE.x,Record.LEVEL,Record.CENTRE.y-.04*Record.SIZE.y)
	var distance_ := (target.y-origin.y)/axis.y if absf(axis.y)>.00001 else -1.
	var hit := origin+axis*distance_
	var on_page := hit.distance_to(target)
	var finger_px := eye.unproject_position(tip)
	var mark_px := eye.unproject_position(t.paper.to_global(target))
	var knot_px := eye.unproject_position(t.knot.global_position)
	var gap := Geometry2D.get_closest_point_to_segment(knot_px,mark_px,finger_px).distance_to(knot_px)
	var miss := .0
	for i in range(1,4):
		var skin: Quaternion = p.form.skeleton.get_bone_pose_rotation(i)
		var bone: Quaternion = p.form.bones[i].quaternion
		miss = maxf(miss,skin.angle_to(bone))
	print("AIM ",label," skin ",miss," hit ",hit," dist ",distance_," tip ",finger_px," centre ",mark_px," knot ",knot_px," gap ",gap)
	if m.age>=2.746 or m.state=="end":
		var elbow_px := eye.unproject_position(t.elbows[0].global_position)
		var hand_px := eye.unproject_position(p.global_position)
		var angle := absf(rad_to_deg((hand_px-elbow_px).angle_to(mark_px-hand_px)))
		var eyes: Vector3 = t.head.to_global(Vector3(0.,t.EYE_LEVEL,.113))
		var look := rad_to_deg(t.head.global_basis.z.angle_to(eyes.direction_to(t.paper.to_global(target))))
		var span := INF
		for link in t.cord:
			var a := eye.unproject_position(link.global_position)
			var b := eye.unproject_position(link.to_global(Vector3.UP))
			for pixel in [finger_px,hand_px,elbow_px]:
				span=minf(span,pixel.distance_to(Geometry2D.get_closest_point_to_segment(pixel,a,b)))
		print("SLEEVE ",label," angle ",angle," gaze ",look," rope px ",span," mark ",mark_px)
		expect(angle<.25 and look<.25,"sleeve and eyes converge on the recorded motif")
		expect(span>36.,"sleeve and fingertip clear of the rope")
		checks+=1
		worst=maxf(worst,on_page)
		closest=minf(closest,gap)
		expect(miss<.0015,"three index bones agree with the skin")
		expect(distance_>.0 and on_page<.047,"index aligned to the right fire")
		expect(gap>48.,"pointing line misses the knot")

func capture(label: String) -> void:
	if label=="28-deny":
		var why := "请比较手中的轮廓和压下去后的火势。"
		claims[1]=logbook.selected.duplicate()
		_rejected(1,why)
		await super.capture(label)
		await _revise(1,KEY_6)
		await press(KEY_ENTER)
		_rejected(1,why)
		await super.capture("28b-both")
		await _revise(1,KEY_4)
		await press(KEY_ENTER)
		_rejected(1,why)
	elif label=="29-proof":
		expect(m.error=="" and logbook.parts==[3,1] and logbook.selected==claims[1] and logbook.data.proofs[1].is_empty(),"correct only the first row")
	elif label=="49-reason":
		var why := "注意倒放与正放的方向相反。"
		claims[2]=logbook.selected.duplicate()
		await _revise(2,KEY_3)
		await _revise(2,KEY_4)
		await press(KEY_ENTER)
		_rejected(2,why)
		await super.capture("49a-both")
		await _revise(2,KEY_1)
		await press(KEY_ENTER)
		_rejected(2,why)
		await super.capture("49b-deny")
		await _revise(2,KEY_5)
		expect(logbook.parts==[1,2],"correct only the second row")
		await super.capture(label)
	if label in ["21-burnt","25-sample","27-down","29-proof","59-one","63-stitch","74-archive","75-wrong","76-secure","77-hoist","78-held","79-children","80-dawn","81-end"]:
		await super.capture(label)
	match label:
		"59-one":
			expect(stage.remnants.scrap.is_visible_in_tree(),"register shows the repaired cloth")
			expect(not stage.remnants.has_node("FoldedShoulder"),"no unrelated regalia beside the register")
		"73-today":
			await super.capture(label)
			await press(KEY_H)
			expect(m.modal=="help" and logbook.data.hints.is_empty(),"open help free")
			await press(KEY_1)
			expect(logbook.data.hints.size()==1 and "记录台" in logbook.data.hints[0],"plinth")
			await press(KEY_1)
			expect(logbook.data.hints.size()==2 and "最后一梭" in logbook.data.hints[1],"a single last pass")
			await super.capture("73b-heard")
			await press(KEY_ESCAPE)
			await press(KEY_H)
			expect(logbook.data.hints.size()==2 and "护栏" in logbook.next_hint(4),"free re-read")
			await press(KEY_ESCAPE)
		"74-archive":
			var mat = stage.tomorrow.paper.get_node("Drawing").get_active_material(0)
			var fabric = stage.tomorrow.paper.get_node("Relic/Silk").get_active_material(0)
			var backing = stage.tomorrow.paper.get_node("Backing").get_active_material(0)
			expect(mat.get_shader_parameter("diagram") and not backing.get_shader_parameter("diagram"),"diagram only on the right")
			expect(backing.get_shader_parameter("scorch")==stage.panel.SCAR,"edge shadow follows the left remnant")
			expect(mat.get_shader_parameter("plate")==stage.panel.silk.get_shader_parameter("plate") and mat.get_shader_parameter("plate")==fabric.get_shader_parameter("plate"),"one pattern")
			expect(fabric.get_shader_parameter("scorch")==stage.panel.SCAR,"same char line")
			expect(not stage.tomorrow.seal.visible,"no early seal")
		"76-secure":
			expect(stage.tomorrow.seal.visible and logbook.data.hints.size()==2,"correct record sealed")
		"79-children","80-dawn","81-end":
			_pointing(label)
