extends RefCounted
## Save only completed events. A moving gate, an active grip, and animated
## transforms are never serialized. Embedded tests never touch a player's slot.
const FILE := "user://tianyi-resume-v1.json"
const TITLES := {
	&"morning":"同一个清晨", &"first_row":"第二梭", &"carry":"织成的火纹",
	&"repeat":"第一次回来", &"switch":"第二根绳", &"tension":"双结",
	&"leave":"取下木楔", &"third":"两枚腕结", &"retract":"回望",
	&"sync":"门里的人", &"seen":"举腕", &"last":"最后一只手",
	&"ashes":"空阶", &"today":"今天", &"end":"再看今天"
}
var slot := &""
var elapsed := 0.
var saved_seconds := 0.
var running := false
var reading := false
var new_run := true
var writable := false
var path := FILE
var story: Node3D

func _init(host: Node3D) -> void:
	story = host
	var args := OS.get_cmdline_user_args()
	writable = host.get_viewport() is Window and DisplayServer.get_name()!="headless" and not (
		"--no-save" in args or "--door" in args or "--today" in args or "--route" in args)
	if writable:
		load_slot()

func load_slot() -> void:
	slot = &""
	saved_seconds = 0.
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>512:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if not data is Dictionary or data.get("format")!="tianyi-v1":
		return
	var id: Variant = data.get("at")
	var seconds: Variant = data.get("time")
	if not id is String or not TITLES.has(StringName(id)) or typeof(seconds) not in [TYPE_INT,TYPE_FLOAT]:
		return
	if not is_finite(seconds) or seconds<0 or seconds>9999999:
		return
	slot = StringName(id)
	saved_seconds = seconds

func tick(dt: float, stage: StringName) -> void:
	if not running and (story.pulling or stage!=&"opening"):
		running = true
	if running and stage!=&"end":
		elapsed += dt

func describe() -> String:
	var t := floori(elapsed)
	var row := "游玩　%02d:%02d" % [t/60,t%60]
	if slot!=&"":
		row += "　　　 C   继续上次进度 · "+TITLES[slot]
	return row

func record(id: StringName) -> void:
	if reading or not TITLES.has(id) or (slot==id and not new_run):
		return
	new_run = false
	slot = id
	saved_seconds = elapsed
	if not writable:
		return
	var pending := ProjectSettings.globalize_path(path+".tmp")
	var f := FileAccess.open(pending,FileAccess.WRITE)
	if not f:
		push_warning("Cannot open local save slot. Resume remains available this session.")
		return
	f.store_string(JSON.stringify({"format":"tianyi-v1","at":String(slot),"time":snappedf(saved_seconds,.1)}))
	f.flush()
	var ok := f.get_error()==OK
	f.close()
	if not ok or DirAccess.rename_absolute(pending,ProjectSettings.globalize_path(path))!=OK:
		push_warning("Cannot replace local save slot. Resume remains available this session.")

func resume() -> bool:
	if reading or not TITLES.has(slot):
		return false
	reading = true
	story.restart()
	elapsed = saved_seconds
	running = true
	var r: RefCounted = story.prologue
	if slot in [&"morning",&"first_row",&"carry"]:
		r._morning(false)
		if slot!=&"morning":
			r.loom.row = 1 if slot==&"first_row" else 2
			r.loom.update_model()
			r.a.position = r.B
			r.path = 1 if slot==&"first_row" else 0
			story._change(&"weave" if slot==&"first_row" else &"carry")
			story.player.set_spawn(story.to_global(Vector3(-3.38,0,.63)))
			story.orbit.set_sight(.254,-.354)
	elif slot in [&"repeat",&"switch",&"tension",&"leave"]:
		r.first = true
		r.activate(true)
		r._morning(true)
		if slot!=&"repeat":
			r.loom.row = 2
			r.loom.update_model()
			r.a.position = r.OUT
			r.a.rotation.y = PI-.31
			r.pass_line = 2
			r.slide = 1.
			r.hook = 0 if slot==&"switch" else 1
			story.rig.steer(-1. if r.hook==0 else 1.,1.)
			story.rig.set_load(1.,0.,Vector3.ZERO)
			r.rack.relief = float(r.hook)
			r.rack.model()
			story.eras.present(1)
			story.light.light_energy = 1.24
			if slot==&"leave":
				r.rack.secured = true
				r.pass_line = 0
				r.path = 0
			story._change(&"leave" if slot==&"leave" else &"switch")
			if r.hook==1:
				story.player.set_spawn(story.to_global(Vector3(3.42,0,.59)))
				story.orbit.set_sight(-.69,-.62)
			else:
				story.player.set_spawn(story.to_global(Vector3(.86,0,2.71)))
				story.orbit.set_sight(-2.91,-.21)
	else:
		r.first = true
		r.second = true
		r.activate(false)
		r.a.position = r.OUT
		r.b.position = r.SAFE
		r.a.bag.show()
		r.a.show()
		r.b.show()
		r.a.rotation.y = PI-.31
		r.b.rotation.y = -PI+.31
		r.hook = 1
		r.slide = 1.
		r.seat = 1.
		r.struck = 2
		r.pass_line = 2
		r.rack.secured = true
		story.rig.set_load(1.,1.,Vector3.ZERO)
		story.rig.steer(1.,1.)
		story.guard.show()
		story.blocker.collision_layer = 4
		if slot==&"third" or not story.rig.bearing:
			r.activate(true)
			r._third(2.)
		elif slot==&"ashes":
			story._ashes()
		elif slot in [&"today",&"end"]:
			story._today()
		elif slot==&"last":
			story.guard.hide()
			story.blocker.collision_layer = 0
			story._change(&"last")
			story.place("A",PI,-.15)
			story.seen = true
		else:
			story._change(&"retract" if slot==&"retract" else &"sync")
			story.place("D")
			story.seen = slot==&"seen"
			story.pull = 0. if slot==&"retract" else 1.
	story.locked = true
	story.feedback.fade.color.a = 0.
	new_run = false
	reading = false
	return true
