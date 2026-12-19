extends "res://integration/tests/red.gd"
## Same player route as Red. Also inspect the raw archive and finger contacts.
const Loom = preload("res://integration/embers/kesi/loom.gd")
var desk: Loom
var close_ups := false

func capture(label: String) -> void:
	if close_ups:
		await super.capture(label)

func inspect_grip(frame: int) -> void:
	var index: Vector3 = stage.hand.form.ends[0].global_position
	var thumb: Vector3 = stage.hand.form.ends[4].global_position
	var other: Vector3 = desk.left.form.ends[0].global_position
	var pinch := desk.shuttle.to_local(index.lerp(thumb,.5))
	var fall := desk.to_local(stage.hand.bell.to_global(Vector3.DOWN*.0612))
	expect(other.distance_to(desk.to_global(desk.pin))<.001,"tension finger")
	expect(pinch.distance_to(Loom.Tools.PINCH)<.009,"shuttle grip")
	expect(fall.y>=Loom.Frame.BED+.012,"bell rim above the silk")
	for tip in stage.hand.form.ends:
		expect(desk.to_local(tip.global_position).y>Loom.Frame.BED+.004,"right finger under silk")
	if is_equal_approx(desk.x,Loom.EDGE):
		var ring := eye.unproject_position(desk.marker.global_position)
		expect(ring.distance_to(eye.unproject_position(desk.shuttle.global_position))<3.,"tip at centre")
	if frame in [0,23,48,86,148]:
		var tips := []
		for j in 5:
			tips.append((desk.shuttle.to_local(stage.hand.form.ends[j].global_position)*1000.).round())
		print("GRIP ",frame," tips mm ",tips," rim ",snappedf(fall.y-.872,.0001)," diff ",eye.unproject_position(desk.marker.global_position)-eye.unproject_position(desk.shuttle.global_position))
		await capture("grip-%03d"%frame)

func route() -> void:
	await oil()
	await walk(-2.982,2.929)
	await walk(-2.934,1.36)
	await walk(-3.78,1.107)
	desk = stage.shop.loom
	close_ups = true
	await look(m.to_global(m.inquiry.spots.loom))
	await frames(14)
	await capture("01-loom")
	await approach("loom")
	await press(KEY_2)
	await until("cloth",35)
	for at in [1000,765,507,323,88]:
		await swipe(at)
		await capture("silk-%04d"%at)
	await press(KEY_ENTER)
	await until("motif",32)
	await capture("02-missing")
	await press(KEY_2)
	await until("thread",20)
	await frames(13)
	await capture("03-take")
	await press(KEY_F2)
	send(KEY_E,true)
	for i in 149:
		await frames(1)
		await inspect_grip(i)
	expect(desk.fits() and m.inquiry.hot,"held inside the edge")
	send(KEY_E,false)
	pump()
	await frames(25)
	await capture("04-stitched")
	expect(logbook.data.woven and m.state=="cloth","completed sample")
	expect(logbook.data.photos.size()==2 and logbook.data.photos[1].k=="cloth","one sample recorded")
	if metal and logbook.data.photos.size()==2:
		var p: Dictionary = logbook.data.photos[1]
		var photo: Image = logbook.pictures[p.id].get_image()
		expect(photo.get_size()==Vector2i(704,396),"evidence dimensions")
		# The shutter comes on the same input as releasing the shuttle. Compare
		# with the settled view without interface, including the bottom of the flame.
		pump()
		var still := screen.get_texture().get_image()
		still.resize(704,396,Image.INTERPOLATE_LANCZOS)
		var errors := .0
		var n := 0
		for y in range(6,396,5):
			for x in range(6,704,5):
				var a := photo.get_pixel(x,y)
				var b := still.get_pixel(x,y)
				errors += absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
				n += 3
		print("SHUTTER mean absolute error ",snappedf(errors/n,.0001))
		expect(errors/n<.035,"archive uses the full motif, with no hands or overlay")
		if not snaps.is_empty():
			expect(photo.save_png(snaps.path_join("record.png"))==OK,"keep archive view")
	await press(KEY_F2)
	await press(KEY_TAB)
	await capture("05-book")
