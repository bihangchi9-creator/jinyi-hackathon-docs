extends "res://integration/tests/fly.gd"
## The whole route uses the public inputs. Hold and revisit instants from
## both sides of ignition, impact, and puncture. All times came from the
## displayed ruler. No direct calls to enter(), move_time() or Light3D.
var porcelain := 0
var sampled := 0
var impact_error := INF
var tea := 0
var prior := {}

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	game.cue.connect(_listen)
	await super.route()
	expect(logbook.chapter()==3 and m.state=="identity","kept three questions intact")
	expect(impact_error<.0001,"impact and sound on the same physics tick")
	print("EVIDENCE repeat ",sampled," opening strikes ",porcelain," tea ",tea," contact error ",impact_error)

func _listen(id: StringName, _at: Vector3, _volume: float) -> void:
	if m.state in ["wake","opening","kill"]:
		if id==&"porcelain":
			porcelain += 1
			if m.state=="opening":
				impact_error = absf(m.age-stage.Incident.IMPACT)
				var contact_time: float = m.age
				await frames(1)
				expect(stage.offering.shards.visible and not stage.offering.lamp.visible,"lamp hit at "+str(contact_time))
		if id==&"tea":
			tea += 1

func _values() -> Array:
	var o = stage.offering
	var sky = stage.eras.sky
	var env: Environment = sky.environment
	return [stage.scene_time,o.flame.moment,o.flame.fuel,o.flame.halo.global_transform,
		o.flame.halo.light_energy,o.flame.cast.global_transform,o.flame.cast.light_energy,
		stage.sunbeam.spill.light_energy,o.pool.light_energy,o.lamp.transform,o.fragments[6].transform if o.shards.visible else Transform3D.IDENTITY,
		o.splinter.transform,stage.light.light_energy,sky.get_node("Sun").global_transform,
		env.tonemap_exposure,env.fog_density,env.volumetric_fog_density,
		stage.panel.dominant,stage.panel.other,stage.west.core.position,
		stage.west.patch.visible,stage.west.hole.visible]

func _same(a: Array,b: Array,what: String) -> void:
	for i in a.size():
		var equal: bool = a[i]==b[i]
		if typeof(a[i]) in [TYPE_TRANSFORM3D,TYPE_VECTOR3]:
			equal = a[i].is_equal_approx(b[i])
		elif typeof(a[i])==TYPE_FLOAT:
			equal = absf(a[i]-b[i])<.0008
		expect(equal,"%s at %s #%d : %s vs %s" % [what,m.frame_at,i,a[i],b[i]])
	sampled+=1

func _scan(id: String, points: Array) -> void:
	var initial: int = m.frame_at
	var o = stage.offering
	var west = stage.west
	for t in points:
		await swipe(t)
		var tick := id+str(t)
		var signal_at := _values()
		prior[tick]=signal_at
		if id=="oil":
			if t<238:
				expect(o.flame.fuel==0. and not o.flame.visible,"drape still cold")
			elif t>=244 and t<715:
				expect(o.flame.visible and o.hit==0. and o.wick.visible,"intact lamp before the fall")
			if t>=846:
				expect(o.shards.visible and o.pool.light_energy==0.,"no light from broken lamp")
		if id=="west":
			expect(west.hole.visible==(t>=420) and west.patch.visible==(t<420),"puncture")
			expect(west.core.is_visible_in_tree()==(t>=420),"no exposed core on intact paper")
			if west.wake.is_visible_in_tree():
				expect(west.tail_point.z>=west.WINDOW.z,"trail entered with spark")
		if t in [244,475,500,781,286,420,542,815]:
			await super.capture(tick)
			await frames(55)
			_same(signal_at,_values(),"stopped "+tick)
	for i in range(points.size()-1,-1,-1):
		var t: int = points[i]
		await swipe(t)
		_same(prior[id+str(t)],_values(),"returned "+id)
	await swipe(initial)

func capture(label: String) -> void:
	if label in ["05-shards","08-leaf","10-removed","20-up","27-down","29-proof","30-replay","49-reason","51-late","53-block"]:
		await super.capture(label)
	match label:
		"03-crash":
			expect(porcelain==1 and tea==1,"distinct tea and lamp at opening")
		"07-oil":
			await _scan("oil",[0,230,244,255,500,714,715,781,845,846,965])
		"10-removed":
			var o = stage.offering
			expect(o.pool.light_energy==0. and not o.wick.is_visible_in_tree(),"no light from removed lamp")
			expect(o.flame.halo.light_energy>.1 and o.flame.visible,"fire persists without local light")
		"20-up":
			await _scan("red",[220,244,475,659,765,815,921])
		"47-motion":
			await _scan("west",[0,110,286,419,420,421,468,542,680,980])
		"53-block":
			expect(not stage.west.core.is_visible_in_tree(),"sealed copper blocks centre")
