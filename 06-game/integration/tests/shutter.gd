extends "res://integration/tests/fly.gd"
## Render after the player's physics step, like the continuous frame loop.
## Immediate draw on key delivery can miss an investigation lens being reset.
var count := 0
var checked := 0
var delaying := false
var negatives := {}

func pump() -> void:
	if not metal or not m.capture_pending:
		super.pump()
		return
	if not delaying:
		_delayed()

func _before_draw(pose: Transform3D,fov: float,label: String,time: int) -> void:
	var travel_error := pose.origin.distance_to(eye.global_position)
	var turn_error := absf(1.-pose.basis.z.dot(eye.global_basis.z))
	var zoom_error := absf(fov-eye.fov)
	expect(not m.hud.visible and m.frame_at==time,"waiting for "+label)
	expect(travel_error<.0002 and turn_error<.00001 and zoom_error<.001,"shutter drift "+label)
	print("LENS ",label," drift ",travel_error," turn ",turn_error," fov error ",zoom_error)
	checked+=1

func _delayed() -> void:
	delaying = true
	screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var label: String = m.state+"-"+str(m.frame_at)
	var exposure_at: int = m.frame_at
	RenderingServer.frame_pre_draw.connect(_before_draw.bind(eye.global_transform,eye.fov,label,m.frame_at),CONNECT_ONE_SHOT)
	await process_frame
	if m.capture_pending:
		super.pump()
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	expect(not m.capture_pending and m.hud.visible,"restore controls "+label)
	expect(player.is_physics_processing(),"release motor "+label)
	var id: int = m.last_pic
	expect(logbook.has_exposure(m.state,exposure_at) and logbook.pictures.has(id),"physical exposure "+label)
	if negatives.has(label):
		expect(negatives[label]==[id,logbook.pictures.get(id)],"retake keeps the original negative "+label)
	else:
		negatives[label] = [id,logbook.pictures.get(id)]
	if not snaps.is_empty() and logbook.pictures.has(m.last_pic):
		var photo: Image = logbook.pictures[m.last_pic].get_image()
		expect(photo.get_size()==Vector2i(704,396),"JPEG size "+label)
		expect(photo.save_png(snaps.path_join(label+".png"))==OK,"save "+label)
	count+=1
	expect(count==checked,"lens measured on first render")
	delaying = false

func capture(label: String) -> void:
	if label in ["07-oil","08-leaf","20-up","24-thread","25-sample","27-down","29-proof","46-char","48-outside","49-reason"]:
		await super.capture(label)
	if label=="54-case" and metal:
		expect(count==(7 if clean else 8),"all shutter delays including identical re-take")
