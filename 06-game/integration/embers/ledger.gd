extends RefCounted
## The keeper remembers people and actions across mornings. Saves are small,
## versioned and separate from both earlier editions of the game.
const FILE := "user://tianyi-mornings-1.json"
const ARCHIVES := ["user://tianyi-wind-1.json","user://tianyi-fire-1.json"]
# The twelve sewn emblems on a single imperial robe. A paired motif is
# one design. The hare coat and green jacket keep their separate memories.
const EMBLEMS := ["日","月","星辰","山","龙","华虫","宗彝","藻","火","粉米","黼","黻"]
var data:Dictionary
var writable:=false
var saved:=false
var write_failed:=false
var previous:=false
var elapsed:=0.
# A tour borrows the scene, never the player's slot. Keep the original
# dictionaries intact so even an unsaved play session resumes exactly.
var story_slot:Dictionary={}

func open_court() -> void:
	if not story_slot.is_empty(): return
	story_slot={"data":data,"elapsed":elapsed,"saved":saved,"previous":previous,"failed":write_failed}
	var sewn:Array=data.silk.duplicate()
	var known_emblems:=emblems()
	fresh()
	data.silk=sewn
	for k in known_emblems: data.views.append("chapter/"+k)
	data.notes=[
		"祾恩殿原称享殿，供奉帝后牌位，也是上陵祭祀之所。",
		"定陵祾恩殿在兵火后曾经重建。今日留存的台基、石阶和柱础，勾勒出大殿的轮廓。",
		"东织房是故事里的地方。四件衣样依展陈创作，织金的明暗随光而变。",
		"缂丝通经断纬。经线贯通，织不同颜色的纬线在各自的色界折返。"]
	write_failed=false

func close_court() -> void:
	if story_slot.is_empty(): return
	data=story_slot.data
	elapsed=story_slot.elapsed
	saved=story_slot.saved
	previous=story_slot.previous
	write_failed=story_slot.failed
	story_slot={}

var path:=FILE
var last_disk:=""

func _disk_text() -> String:
	if not FileAccess.file_exists(path): return ""
	var f:=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>16000000: return ""
	return f.get_as_text()

func _init(persist:=false) -> void:
	writable=persist
	fresh()
	if not persist: return
	last_disk=_disk_text()
	saved=load_file()
	if not saved:
		for archive in ARCHIVES:
			if FileAccess.file_exists(archive): previous=true

func fresh() -> void:
	data={"format":"mornings-1","n":0,"notes":[],"silk":[],"views":[],"woven":false,"steps":false,"book":false,
		"truth":false,"lamp_place":[],"keepsake":"","modern":0,"elapsed":0.,"day":0.,"shutter":false,
		"brazier":false,"pinned":false,"crossed":false,"moved":false,"start":0}
	elapsed=0.
	saved=false
	previous=false

func chapter() -> int:
	return clampi(data.n-1,0,4)

func known(key:String) -> bool:
	return key in data.views

func recognized(motif:String) -> bool:
	# Pre-existing saves have the actual shoulder observations and loom
	# result. The two fire stitches never count as different chapters.
	if known("chapter/"+motif): return true
	match motif:
		"日": return known("sun") or known("gold") or "sun" in data.silk
		"月": return known("moon") or known("gold") or "moon" in data.silk
		"火": return data.woven or known("pat") or "weave" in data.silk or "pat" in data.silk
	return false

func emblems() -> PackedStringArray:
	var result:=PackedStringArray()
	for motif in EMBLEMS:
		if recognized(motif): result.append(motif)
	return result

func gained(motifs:Array) -> void:
	var change:=false
	for motif in motifs:
		if motif in EMBLEMS and not recognized(motif):
			data.views.append("chapter/"+motif)
			change=true
	if change: save()

func tally() -> String:
	var count:=emblems().size()
	return "衣上辨纹　已认全 12 / 12" if count==12 else "衣上辨纹　已认出 %d　还差 %d"%[count,12-count]

func visit(key:String) -> void:
	if key in data.views: return
	data.views.append(key)
	save()

func remember(key:String,line:String) -> void:
	if key in data.views: return
	data.views.append(key)
	if line!="": data.notes.append(line)
	save()

func note(line:String) -> void:
	if line not in data.notes:
		data.notes.append(line)
		save()

func morning(n:int) -> void:
	data.n=n
	data.day=0.
	# If this exact intervention already worked, carry it into the rescue.
	# Only one is needed. The player can still lift either and rewind.
	data.brazier=n==3 and known("covered")
	data.shutter=n==3 and not data.brazier and known("shield")
	data.pinned=false
	data.crossed=false
	data.moved=false
	save()

func save(closing:=false) -> void:
	if not story_slot.is_empty(): return
	saved=true
	if not writable: return
	# Two builds may share the slot at a demo. An older idle window
	# must never roll back the other player's progress on quit.
	var file:=ProjectSettings.globalize_path(path)
	var current:=_disk_text()
	if current!=last_disk:
		if closing: return
		if current!="":
			var copy:=file.get_basename()+".other-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
			if DirAccess.copy_absolute(file,copy)!=OK:
				write_failed=true
				return
	data.elapsed=snappedf(elapsed,.1)
	var payload:=JSON.stringify(data)
	var tmp:=file+".%d.tmp"%OS.get_process_id()
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	write_failed=true
	if not f: return
	f.store_string(payload)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	if ok: write_failed=DirAccess.rename_absolute(tmp,file)!=OK
	if not write_failed: last_disk=payload

func read(file:String) -> Dictionary:
	if not FileAccess.file_exists(file): return {}
	var f:=FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()>16000000: return {}
	var value:Variant=JSON.parse_string(f.get_as_text())
	if value is Dictionary: return value
	return {}

func load_file() -> bool:
	var d:=read(path)
	if d.get("format")!="mornings-1": return false
	for key in data:
		if not d.has(key): d[key]=data[key]
		if typeof(data[key]) in [TYPE_FLOAT,TYPE_INT]:
			if typeof(d[key]) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(d[key]) or d[key]<0: return false
			if typeof(data[key])==TYPE_INT: d[key]=int(d[key])
		elif typeof(d[key])!=typeof(data[key]): return false
	if d.n>5 or d.modern>3 or d.day>142.: return false
	if d.lamp_place.size() not in [0,3]: return false
	for value in d.lamp_place:
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value) or absf(value)>350.: return false
	for line in d.notes+d.views+d.silk:
		if not line is String or line.length()>512: return false
	data=d
	elapsed=d.elapsed
	saved=true
	return true

func import_previous() -> bool:
	# Translate only what a real player has already accomplished. Never
	# open an older slot for writing, nor ask for its old proof pages.
	if not previous: return false
	for archive in ARCHIVES:
		var prior:=read(archive)
		if prior.get("format")!="embers-1" or not prior.get("verified") is Array or prior.verified.size()!=3: continue
		if not prior.get("views") is Array or not prior.get("n") is float: continue
		fresh()
		for name in ["woven","book","steps","truth"]:
			data[name]=prior.get(name)==true
		for k in ["gold","sun","moon","robe","woman","brazier","man"]:
			if k in prior.views: data.views.append(k)
		var n:=0 if prior.n<2 else 1
		if prior.verified[0]==true:
			n=2
			remember("moved","我移走过供灯。火还是烧了起来。")
		if prior.verified[1]==true:
			n=3
			data.woven=true
			remember("rescue_cloth","她举起的织物上有一朵火。布落下，火势就小了。")
		if prior.verified[2]==true:
			remember("wind","西北窗，风把一粒火星吹进了殿。")
			n=4
		if data.truth: n=5
		morning(n)
		return true
	return false
