extends "res://integration/tests/morning.gd"
## Keep one roll while changing the projector shape. Exercise the real plate,
## small print, book and turn-back links with viewport mouse events.
const Surface = preload("res://integration/embers/surface.gd")
const DISPLAYS := [Vector2i(1280,960),Vector2i(1512,982),Vector2i(1600,1000),Vector2i(2520,1080),Vector2i(1920,1080)]
var taps := 0
var proofs := 0
var prints := 0
var max_error := .0

func _resize(sz: Vector2i) -> void:
	screen.size = sz
	await frames(3)
	pump()
	var ui := Rect2(m.hud.origin,Vector2(1920,1080)*m.hud.zoom)
	expect(ui.get_center().distance_to(Vector2(sz)*.5)<.5 and m.hud.size==Vector2(sz),"centred layout "+str(sz))

func _click(cmd: String) -> void:
	pump()
	for pair in m.hud.regions:
		if pair[1]==cmd:
			var where: Vector2 = pair[0].get_center()*m.hud.zoom+m.hud.origin
			expect(Rect2i(Vector2i.ZERO,screen.size).has_point(Vector2i(where)),"click inside "+cmd)
			pick(where,true)
			pump()
			await frames(3)
			pick(where,false)
			await frames(4)
			taps+=1
			return
	expect(false,"no link "+cmd+" at "+str(screen.size))

func _plate(id: int,label: String) -> void:
	var img: Image = logbook.pictures[id].get_image()
	var dim := Vector2(img.get_size())
	var target := Vector2(screen.size)
	var err := absf(dim.aspect()/target.aspect()-1.)
	max_error = maxf(max_error,err)
	expect(err<.002 and dim.x<=704 and dim.y<=563,"print geometry "+label)
	for rect in [Rect2(489,256,942,530),Rect2(193,252,317,178),Rect2(1543,158,289,163)]:
		var mounted := Surface.fit_print(rect,dim)
		expect(rect.grow(.01).encloses(mounted) and rect.get_center().distance_to(mounted.get_center())<.01,"inside mount "+label)
		expect(absf(mounted.size.aspect()/dim.aspect()-1.)<.004,"faithful print "+label)
	prints+=1
	print("PLATE ",label," #",id," display ",screen.size," source ",img.get_size()," err ",err)
	if not snaps.is_empty():
		expect(img.save_png(snaps.path_join(label+".png"))==OK,"original "+label)
	await super.capture(label)

func _field(tag: String,id: int) -> void:
	var stage_id: String = m.state
	var stamp: int = m.frame_at
	var oil_: bool = m.state=="oil"
	await _click("inside")
	await frames(14)
	expect(m.immersed and stage.framed(m.state),"walk into "+tag)
	if oil_:
		key(KEY_D,true)
		await frames(5)
		key(KEY_D,false)
		await frames(12)
	for sz in DISPLAYS:
		await _resize(sz)
		var name := tag+"-"+str(sz.x)
		var p := Vector2(sz)*.5
		expect(stage.framed(stage_id),"in view "+name)
		pick(p,true)
		pump()
		pick(p,false)
		await frames(12)
		expect(m.last_pic==id and logbook.data.photos.size()==id and m.frame_at==stamp,"same ticket "+name)
		await _plate(id,name)
		if oil_:
			expect(m.modal=="oil","oil photo")
			await _click("back")
		else:
			await press(KEY_TAB)
			expect(m.modal=="book" and id in logbook.selected,"latest is selected")
			await super.capture("book-"+name)
			await _click("pick:"+str(id))
			expect(id not in logbook.selected,"unpick")
			await _click("pick:"+str(id))
			expect(id in logbook.selected,"repick")
			await _click("zoom:"+str(id))
			expect(m.modal=="page" and m.inquiry.sheet.photo==id,"zoom")
			await super.capture("zoom-"+name)
			await _click("book")
			await _click("book")
			expect(m.modal=="" and m.immersed and m.state==stage_id and m.frame_at==stamp,"leave book at same instant")
		proofs+=1
	await press(KEY_V)
	await frames(9)
	expect(not m.immersed and m.frame_at==stamp and m.state==stage_id,"restore fixed view")

func route() -> void:
	if not metal:
		print("SKIP mounted prints require the renderer")
		return
	if not clean or logbook.writable:
		expect(false,"needs --no-save --clean")
		return
	screen.msaa_3d = Viewport.MSAA_2X
	await super.route()
	expect(logbook.data.proofs==[[1],[2,4,3],[6,5]] and logbook.data.photos.size()==6,"original IDs and order")
	expect(proofs==20 and prints==20,"five shapes at four viewpoints")
	print("MOUNT ",proofs," visits ",taps," clicks, largest relative error ",max_error)

func capture(tag: String) -> void:
	match tag:
		"09-denied":
			await _field("oil",1)
		"20-up":
			await _field("cloth",2)
		"46-char":
			await _field("window",5)
		"48-outside":
			await _field("track",6)
			for sz in DISPLAYS:
				await _resize(sz)
				await _click("switch")
				expect(m.state=="paper" and m.frame_at==299,"switch to window")
				await _click("switch")
				expect(m.state=="track" and m.frame_at==299,"return to chip")
		"29-proof","49-reason":
			for sz in DISPLAYS:
				await _resize(sz)
				await super.capture(tag+"-"+str(sz.x))
