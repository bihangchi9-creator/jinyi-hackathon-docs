extends Node3D
## Feed, flush, wheel above the trees, then settle when the path is quiet.
## Call track with the player's feet each physics tick. Output is world space.
signal startled(at: Vector3, count: int)

const Land = preload("res://world/terrain/land.gd")
const Bird = preload("res://world/flora/songbird.gd")
const Forms = preload("res://world/flora/bird_mesh.gd")
const PLACES := [
	[Vector2(-1.32,43.35),Vector2(.57,42.2),Vector2(1.57,41.58),Vector2(-.44,40.87)],
	[Vector2(14.31,39.65),Vector2(15.35,38.83),Vector2(16.47,38.09)],
	[Vector2(-23.86,29.55),Vector2(-23.17,28.16),Vector2(-23.91,27.36)]
]
# Lateral rank in each of the three flight corridors. Keep takeoff
# stagger separate from lane assignment so no bird crosses its neighbour.
const LANES := [[-1.5,.5,1.5,-.5],[1.,0.,-1.],[1.,-1.,0.]]
const FLUSH := 4.65
const RETURN := 30.
var _groups := []
var _swallows: Array[Bird] = []
var _centres := PackedVector3Array()
var _player := Vector3(0.,1000.,0.)
var _clock := 0.

func _ready() -> void:
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://world/flora/plumage.gdshader")
	var magpie := Forms.new().build(surface,false)
	var swallow := Forms.new().build(surface,true)
	for site in PLACES.size():
		var flock: Array[Bird] = []
		var sum := Vector3.ZERO
		var total: int = PLACES[site].size()
		for j in total:
			var spot: Vector2 = PLACES[site][j]
			var h := Land.height(spot.x,spot.y) + (.03 if site == 0 else .0)
			var p := Vector3(spot.x,h,spot.y)
			var member := Bird.new()
			member.mesh = magpie
			add_child(member)
			member.perch_at(p,site,j,LANES[site][j],.96+sin(j*1.5+site)*.08)
			flock.append(member)
			sum += p
		_groups.append(flock)
		_centres.append(sum/total)
	for i in 2:
		var swift := Bird.new()
		swift.mesh = swallow
		swift.scale = Vector3.ONE * .66
		swift.extra_cull_margin = .4
		swift.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(swift)
		swift.sweep(0.,i,.02)
		_swallows.append(swift)

func track(p: Vector3) -> void:
	_player = to_local(p)
	for i in _groups.size():
		if _player.distance_squared_to(_centres[i]) > 49.:
			continue
		for bird: Bird in _groups[i]:
			if bird.airborne or _player.distance_squared_to(bird.perch) > FLUSH*FLUSH:
				continue
			if absf(_player.y-bird.perch.y) > 2.4:
				continue
			var sight := PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.15,to_global(bird.perch)+Vector3.UP*.04,1)
			if get_world_3d().direct_space_state.intersect_ray(sight).is_empty():
				var count := 0
				for member: Bird in _groups[i]:
					if not member.airborne:
						member.lift_off(_player)
						count += 1
				startled.emit(to_global(_centres[i]),count)
				break

func _physics_process(dt: float) -> void:
	_clock += dt
	for i in _groups.size():
		var separation := _player.distance_squared_to(_centres[i])
		var clear := separation > RETURN*RETURN
		for member: Bird in _groups[i]:
			if member.airborne:
				member.wing(dt,clear,separation < 16.*16.)
			elif not clear or Engine.get_physics_frames() % 5 == 0:
				member.feed(_clock,dt*5. if clear else dt)
	for i in _swallows.size():
		_swallows[i].sweep(_clock,i,dt)
