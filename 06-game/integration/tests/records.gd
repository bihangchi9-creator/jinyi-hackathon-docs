extends "res://integration/tests/morning.gd"
## Use a temporary directory entry and real JPEGs. Load the same file as a
## fresh instance by clearing the in-memory cache before each load.
var disk := "user://qa-embers-%d-%d.json" % [OS.get_process_id(),Time.get_ticks_usec()]
var nodes := 0

func route() -> void:
	if not metal:
		print("SKIP: save test needs actual Metal images")
		return
	if logbook.writable or FileAccess.file_exists(disk):
		expect(false,"user save isolated")
		return
	logbook.path = disk
	logbook.writable = true
	nodes = game.find_children("*","",true,false).size()
	await oil()
	await reload_as("search")
	await red()
	await press(KEY_H)
	await press(KEY_1)
	await press(KEY_ESCAPE)
	await reload_as("search")
	await fly()
	await reload_as("identity")
	await reveal()
	await reload_as("today")
	await future()
	await reload_as("end")
	await press(KEY_1)
	await until("restore",24)
	send(KEY_E,true)
	await frames(321)
	await press(KEY_ESCAPE)
	send(KEY_E,false)
	await frames(43)
	expect(m.modal=="pause" and m.state=="restore" and m.rebuild==1. and m.grip=="","never release while paused")
	await press(KEY_ESCAPE)
	expect(m.state=="restore" and m.rebuild==1.,"resume keeps yesterday")
	await press(KEY_E)
	await until("end",430)
	await press(KEY_3)
	expect(m.modal=="restart","confirm before erasing yesterday")
	await press(KEY_3)
	expect(m.state=="end" and m.modal=="ending","back to ending")
	await press(KEY_2)
	await until("title",21)
	await press(KEY_1)
	await press(KEY_1)
	await until("wake",22)
	expect(logbook.data.n==1 and logbook.data.photos.is_empty() and logbook.data.hints.is_empty() and not logbook.data.truth,"fresh case")
	logbook.writable = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(disk))

func reload_as(id: String) -> void:
	var count: int = logbook.data.photos.size()
	var keys: Array = logbook.data.proofs.duplicate(true)
	var hints: Array = logbook.data.hints.duplicate()
	var time: float = logbook.elapsed
	if m.state=="end":
		await press(KEY_2)
	else:
		await press(KEY_ESCAPE)
		await press(KEY_4)
	await until("title",55)
	expect(not logbook.write_failed,"file written")
	logbook.fresh()
	expect(logbook.load_file(),"file decoded at "+id)
	expect(logbook.data.proofs==keys and logbook.data.hints==hints and logbook.pictures.size()==count,"photos, arguments and hints survived at "+id)
	expect(absf(time-logbook.elapsed)<.35,"active stopwatch saved "+id)
	expect(game.find_children("*","",true,false).size()==nodes,"no duplicate geometry")
	await press(KEY_2)
	await until(id,660)
	await frames(39)
	await capture("loaded-"+id+"-"+str(count))
