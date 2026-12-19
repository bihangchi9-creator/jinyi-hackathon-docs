extends "res://integration/tests/red.gd"
## Compare the two gesture photographs and the woven return at the actual
## proof size. All scrubs in both directions are pointer drags.
var samples := {}
var contacts := 0

func inspect_contact() -> void:
	for w in [stage.woman.right,stage.panel.hand]:
		var low := INF
		for tip in w.form.ends:
			low = minf(low,stage.to_local(tip.global_position).y)
		expect(low>=stage.panel.HEM_LIMIT and low<=.042,"finger at the paving "+str(m.frame_at)+" "+str(low))
	contacts+=1

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	await oil()
	await red()
	expect(logbook.data.verified[1] and logbook.chapter()==2,"red proof accepted")
	print("PRESSURE contacts ",contacts," photographs 3")

func capture(label: String) -> void:
	if label in ["02-blame","04h-tea","19-loom","21-burnt","24-thread","25-sample","26-choose","30-replay"]:
		await super.capture(label)
	match label:
		"20-up":
			var mat: ShaderMaterial = stage.panel.silk
			expect(mat.get_shader_parameter("plate")==stage.shop.loom.fabric.silk.get_shader_parameter("plate"),"one dye plate")
			for k in range(775,1001,3):
				await swipe(k)
				inspect_contact()
			for value in [180,315,451,475,550,660,715,757,777,815,881,922,999]:
				await swipe(value)
				var pins := []
				for w in [stage.woman.right,stage.panel.hand]:
					var low := INF
					for tip in w.form.ends:
						low = minf(low,stage.to_local(tip.global_position).y)
					pins.append(snappedf(low,.0001))
				print("GLOVE ",value," ",pins," / ",stage.panel.dominant.snapped(Vector3.ONE*.001)," / ",stage.panel.other.snapped(Vector3.ONE*.001))
				samples[value] = [stage.panel.dominant,stage.panel.other,mat.get_shader_parameter("scorch")]
				if value>=881:
					expect(samples[value][2]==stage.panel.SCAR,"pressed cloth reaches the surviving edge")
				elif value<=660:
					expect(samples[value][2]==0.,"clean before contact")
				await super.capture("at-%03d"%value)
			for value in [881,757,715,451]:
				await swipe(value)
				expect(samples[value][0].is_equal_approx(stage.panel.dominant) and samples[value][1].is_equal_approx(stage.panel.other),"same grips")
				expect(samples[value][2]==mat.get_shader_parameter("scorch"),"same heat front")
				await super.capture("rev-%03d"%value)
			await super.capture("10-silk")
		"21-burnt":
			expect(stage.shop.loom.fabric.silk.get_shader_parameter("scorch")==stage.panel.SCAR,"loom opens at the same burn")
		"25-sample":
			expect(stage.shop.loom.fabric.silk.get_shader_parameter("scorch")==0.,"woven record is intact")
			await super.capture("13-pattern")
		"27-down":
			await swipe(881)
			await super.capture("14-down")
		"29-proof":
			await super.capture("15-book")
			if metal and not snaps.is_empty():
				for j in range(1,logbook.data.photos.size()):
					var p: Dictionary = logbook.data.photos[j]
					var photo: Image = logbook.pictures[p.id].get_image()
					expect(photo.get_size()==Vector2i(704,396),"stored still")
					expect(photo.save_png(snaps.path_join("actual-"+str(j)+".png"))==OK,"read original "+str(j))
					photo.resize(317,178,Image.INTERPOLATE_LANCZOS)
					expect(photo.save_png(snaps.path_join("small-"+str(j)+".png"))==OK,"reduced proof")
