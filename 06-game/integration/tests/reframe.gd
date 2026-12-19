extends "res://integration/tests/morning.gd"
## Return to the same instant after walking into it. The book must show the
## photographer's framing without awarding a second moment of evidence.
const Ledger = preload("res://integration/embers/ledger.gd")
var disk := "user://qa-reframe-%d-%d.json" % [OS.get_process_id(),Time.get_ticks_usec()]
var originals := {}
var moved := {}
var copies := 0

func route() -> void:
	if not metal:
		print("SKIP reframe requires rendered pictures")
		return
	if logbook.writable or FileAccess.file_exists(disk):
		expect(false,"isolated photo test only")
		return
	logbook.path = disk
	logbook.writable = true
	screen.msaa_3d = Viewport.MSAA_2X
	await super.route()
	expect(originals.size()==4 and moved.size()==4 and copies==5,"four positions plus lateral walk")
	var copy := Ledger.new(false)
	copy.path = disk
	expect(copy.load_file() and copy.data.photos==logbook.data.photos,"reload all prints")
	if clean:
		expect(copy.data.photos.size()==6 and copy.data.serial==6,"exactly six ids")
		expect(copy.data.proofs==[[1],[2,4,3],[6,5]],"unchanged evidence and order")
	for k in originals:
		var picture: Dictionary = copy.find_pic(originals[k].id)
		expect(picture.bytes!=moved[k],"fixed lens retaken on return "+k)
		var before: String = picture.bytes
		copy.record(k,picture.at,Marshalls.base64_to_raw(moved[k]),[Transform3D.IDENTITY])
		expect(picture.bytes==before,"verified print sealed "+k)
	logbook.writable = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(disk))

func _show_print(label: String) -> void:
	if not snaps.is_empty():
		var photo: Image = logbook.pictures[m.last_pic].get_image()
		expect(photo.save_png(snaps.path_join(label+".png"))==OK,"print "+label)
	await super.capture(label)

func _retake(label: String) -> void:
	var k: String = m.state
	var ticket: Dictionary = originals[k]
	var id: int = ticket.id
	var prior: String = logbook.find_pic(id).bytes
	var size_before: int = logbook.data.photos.size()
	expect(m.immersed and stage.framed(k) and ticket.at==m.frame_at,"framed "+label)
	await super.capture(label+"-live")
	pick(Vector2(936,532),true)
	pump()
	pick(Vector2(936,532),false)
	await frames(6)
	expect(m.last_pic==id and logbook.data.photos.size()==size_before,"still a single negative "+label)
	var current: Dictionary = logbook.find_pic(id)
	expect(current.bytes!=prior,"new angle registered "+label)
	moved[k] = current.bytes
	var copy := Ledger.new(false)
	copy.path = disk
	expect(copy.load_file() and copy.find_pic(id).bytes==current.bytes,"new crop saved "+label)
	expect(copy.pictures[id].get_image().get_data()==logbook.pictures[id].get_image().get_data(),"visible JPEG matches file "+label)
	copies+=1
	print("RETAKE ",k," ",ticket.at," id ",id," count ",size_before," eye ",eye.global_position)
	await _show_print(label)
	if k=="oil":
		expect(m.modal=="oil","visible in first question")
		await press(KEY_3)
		expect(m.modal=="" and m.immersed,"return to same field")

func capture(tag: String) -> void:
	if tag not in ["09-denied","20-up","46-char","48-outside"]:
		return
	var k: String = m.state
	if k!="oil":
		await press(KEY_ENTER)
	originals[k] = logbook.find_pic(m.last_pic).duplicate()
	await _show_print(k+"-fixed")
	await press(KEY_V)
	await frames(16)
	await _retake(k+"-inside")
	if k=="oil":
		var start := eye.global_position
		key(KEY_D,true)
		await frames(5)
		key(KEY_D,false)
		await frames(12)
		expect(start.distance_to(eye.global_position)>.06,"real sidestep")
		await _retake(k+"-step")
	await press(KEY_V)
	await frames(9)
	expect(not m.immersed and k==m.state and m.frame_at==originals[k].at,"back to fixed lens")
