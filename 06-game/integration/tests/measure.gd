extends SceneTree
## Optional native-window performance sampler. No synthetic controls or camera.
## Run with --script res://integration/tests/measure.gd -- --seconds=60 [--lite]
const MAIN = preload("res://Main.tscn")
const WARMUP_USEC := 5_000_000
var game: Node
var player: CharacterBody3D
var warmup_end := 0
var duration := 60_000_000
var last_tick := 0
var total := 0
var frames := PackedInt32Array()
var traveled := 0.
var steps := 0
var hitches := 0
var changed := false
var lite := false
var resolution := Vector2i.ZERO
var last := Vector3.ZERO
var draw_at_start := 0
var complete := false

func _initialize() -> void:
	if DisplayServer.get_name()=="headless":
		printerr("Rendering requires a window. Use check_world.gd for headless tests.")
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seconds="):
			var seconds := arg.trim_prefix("--seconds=")
			if not seconds.is_valid_int() or int(seconds)<1 or int(seconds)>3600:
				printerr("Choose --seconds=1 through --seconds=3600.")
				quit(2)
				return
			duration = int(seconds)*1_000_000
	game = MAIN.instantiate()
	root.add_child(game)
	current_scene = game
	player = game.get_node("Player")
	game.footstep.connect(_on_step)
	RenderingServer.frame_post_draw.connect(_after_draw)

func _on_step(_at: Vector3, _surface: StringName, _speed: float, _landed: bool) -> void:
	if last_tick!=0 and not complete:
		steps+=1

func _after_draw() -> void:
	if complete or not is_instance_valid(player):
		return
	if paused:
		last_tick = 0
		return
	var now := Time.get_ticks_usec()
	if warmup_end==0:
		warmup_end = now+WARMUP_USEC
		print("First draw %d ms. Sampling starts in 5 s. Play normally." % (now/1000))
		return
	if now<warmup_end:
		return
	if last_tick==0:
		if frames.is_empty():
			lite = game.economy
			resolution = root.size
			draw_at_start = int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))
			print("Recording %s, %s, scale %.2f, vsync mode %s" % [
				resolution, "lite" if lite else "full", root.scaling_3d_scale, DisplayServer.window_get_vsync_mode()])
		last_tick = now
		last = player.global_position
		return
	changed = changed or game.economy!=lite or resolution!=root.size
	var us := now-last_tick
	last_tick = now
	total += us
	frames.append(us)
	if us>33333:
		hitches+=1
	var d := player.global_position.distance_to(last)
	if d<3.:
		traveled += d
	last=player.global_position
	if total>=duration:
		complete = true
		call_deferred("_report")

func _ms(p: float) -> float:
	var i := p*(frames.size()-1)
	return lerpf(frames[floori(i)],frames[ceili(i)],i-floorf(i))*.001

# Count completed draws in consecutive, full seconds. Ignore the partial tail.
func _lowest_second() -> int:
	var elapsed := 0
	var count := 0
	var lowest := frames.size()
	for us in frames:
		elapsed += us
		while elapsed >= 1_000_000:
			lowest = mini(lowest, count)
			count = 0
			elapsed -= 1_000_000
		count += 1
	return lowest

func _report() -> void:
	var lowest := _lowest_second()
	frames.sort()
	var draw := int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))-draw_at_start
	print("%.2f s / %d frames / %.1f FPS / %.1f m / %d footfalls" % [
		total*.000001,frames.size(),frames.size()*1e6/total,traveled,steps])
	print("Frame intervals ms: p50 %.2f p95 %.2f p99 %.2f max %.2f / >33.33 ms %d / draw pipeline compilations %d" % [
		_ms(.5),_ms(.95),_ms(.99),_ms(1.),hitches,draw])
	print("Fewest draws in a full second: %d" % lowest)
	if changed:
		print("Resolution or quality changed mid-run. Repeat for a single-setting comparison.")
	quit()
