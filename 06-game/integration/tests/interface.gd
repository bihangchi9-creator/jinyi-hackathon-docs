extends "res://integration/tests/morning.gd"
## Exercise the mouse regions, shortcuts, proof readiness and optional
## walk-through by way of the production viewport. No changes to save data.
const Surface = preload("res://integration/embers/surface.gd")
var visits := 0

func click_action(id: String) -> void:
	pump()
	for r in m.hud.regions:
		if r[1]==id:
			var at: Vector2 = r[0].get_center()*m.hud.zoom+m.hud.origin
			pick(at,true)
			pump()
			await frames(3)
			pick(at,false)
			await frames(3)
			return
	expect(false,"missing action "+id)

func _labels() -> void:
	var bad := 0
	var count := 0
	var cell := Rect2(0.,0.,293.,139.)
	for j in 16:
		var head := Vector2.UP.rotated(j*TAU/16.)*39.
		for x in range(-45,339,5):
			for y in range(-45,185,5):
				var point := Vector2(x,y)
				var box := Surface.map_label(cell,point,head)
				if not cell.encloses(box) or box.intersects(Rect2(point,head).abs().grow(20.)):
					bad+=1
				count+=1
	print("MAP ",count," overlaps ",bad)
	expect(bad==0,"pointer or margin intersects place name")

func _sun(closeup: bool) -> void:
	var sun: DirectionalLight3D = stage.eras.sky.get_node("Sun")
	var narrow: bool = closeup and not game.economy
	var depth := lerpf(eye.near,100.,sun.directional_shadow_split_1) if narrow else (66. if game.economy else 100.)
	expect(sun.visible and sun.shadow_enabled,"sun stays live")
	expect(is_equal_approx(sun.directional_shadow_max_distance,depth),"valid sunlight depth in "+m.state)
	expect(sun.directional_shadow_mode==(DirectionalLight3D.SHADOW_ORTHOGONAL if narrow else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS),"restore shadows during movement")

func _inside() -> void:
	var lens: String = m.state
	var west := lens in ["paper","track"]
	_sun(west)
	var at: int = m.frame_at
	var place := player.global_position
	var pictures: int = logbook.data.photos.size()
	await click_action("inside")
	await frames(16)
	visits+=1
	expect(m.immersed and m.state==lens and player.is_on_floor(),"stand inside "+lens)
	_sun(false)
	await super.capture("inside-"+lens)
	print("WALK IN ",lens," ",at," visible ",stage.framed(lens))
	send(KEY_E,true)
	await frames(8)
	send(KEY_E,false)
	expect(m.frame_at<at,"backward while inside")
	send(KEY_Q,true)
	await frames(8)
	send(KEY_Q,false)
	await frames(2)
	expect(absi(m.frame_at-at)<2,"forward while inside")
	var stable := player.global_position
	key(KEY_D,true)
	await frames(7)
	key(KEY_D,false)
	await frames(9)
	expect(stable.distance_to(player.global_position)>.01,"real walk in "+lens)
	if lens=="oil":
		await look(eye.global_position+Vector3.BACK)
		await frames(11)
		expect(not stage.framed(lens),"exhibit out of view")
		pick(Vector2(850,562),true)
		pump()
		pick(Vector2(850,562),false)
		await frames(4)
		expect(logbook.data.photos.size()==pictures and "入画" in m.tip,"out-of-view photo rejected")
	await press(KEY_ESCAPE if visits%2==0 else KEY_V)
	await frames(7)
	expect(not m.immersed and m.state==lens,"back to "+lens)
	_sun(west)
	expect(player.global_position.distance_to(place)<.015,"back to previous stance")
	await swipe(at)

func _chime_bounds(bell: Node3D) -> Rect2:
	# Project the bail, crown and widest section of the cast rim. The bail
	# and lip can be on opposite sides of the ruler as the hand rises.
	var rect := Rect2(eye.unproject_position(bell.global_position),Vector2.ZERO)
	for span in [Vector2(15.,14.),Vector2(28.,18.),Vector2(61.2,25.63)]:
		for i in 24:
			var a := TAU*i/24.
			var rim := Vector3(cos(a)*span.y,-span.x,sin(a)*span.y)*.001
			rect = rect.expand(eye.unproject_position(bell.to_global(rim)))
	return rect

func _chime() -> void:
	for at in range(1000,-1,-25):
		await swipe(at)
		await frames(6)
		var keep: Rect2 = m.hud.RAIL.grow(31.)
		for wrist in [stage.hand,stage.remnants.keeper.right]:
			var box := _chime_bounds(wrist.bell)
			expect(not keep.intersects(box),"ruler crosses the bell at "+str(at))
			for r in m.hud.regions:
				if r[1] in ["exit","snap"]:
					expect(not box.intersects(r[0]),"button intersects the bell at "+str(at))
		if at in [500,425,300,0]:
			await super.capture("bell-%04d"%at)

func capture(label: String) -> void:
	if not metal:
		return
	match label:
		"00-cover":
			_labels()
			pump()
			expect(m.hud.choices[0]=="start","unlabelled title key")
			await click_action("pause")
			expect(m.modal=="pause","title pause")
			await press(KEY_ESCAPE)
		"07-oil","20-up","46-char","48-outside":
			await _inside()
		"26-choose":
			expect(not m.hud._ready_to_seal(),"incomplete case")
		"21-burnt","22-motif","24-thread","25-sample":
			_sun(true)
			if label=="21-burnt":
				await press(KEY_F4)
				expect(game.economy,"change quality while inspecting")
				_sun(true)
				await press(KEY_F4)
				expect(not game.economy,"restore detail before the last weft")
				_sun(true)
		"28-deny","29-proof","49-reason":
			expect(m.hud._ready_to_seal(),"highlight completeness only, "+label)
		"63-stitch":
			await _chime()
			await swipe(350)
			await super.capture("350-obscured")
			await swipe(349)
			await super.capture("349-visible")
			await swipe(88)
			await frames(30)
			await click_action("snap")
			expect(m.modal=="page","mouse compare")
			await press(KEY_ESCAPE)
		"81-end":
			_sun(false)
			pump()
			expect(m.hud.choices==["watch","home","start"],"ending keys")
			expect(visits==4 and logbook.data.photos.size()==6,"all four frozen lenses")
	if label in ["00-cover","17-map","26-choose","29-proof","63-stitch","81-end"]:
		await super.capture(label)
