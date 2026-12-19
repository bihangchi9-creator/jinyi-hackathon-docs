extends "res://integration/tests/morning.gd"
## Check the complete hair and bun silhouette, including fade-in and fade-out.
## Reading projections from the live camera avoids a screen-position fixture.
var counts := {}
var clearance := INF
var intrusions := 0
var under_veil := 0
var lines := 0
var head_mesh: MeshInstance3D

func route() -> void:
	screen.msaa_3d = Viewport.MSAA_2X
	head_mesh = stage.woman.head.get_node("Profile")
	physics_frame.connect(_inspect_morning)
	await super.route()
	physics_frame.disconnect(_inspect_morning)
	print("DAWN ",counts," text margin ",clearance," intersections ",intrusions," veil ",under_veil," with speech ",lines)
	expect(counts.keys()==[1,2,3,4,5] and counts.values().min()>=200,"five complete mornings")
	expect(lines>500 and clearance>60. and intrusions==0 and under_veil==0,"clear of the face, hair and dialogue")

func _inspect_morning() -> void:
	if m.state!="wake" or m.modal!="":
		return
	var morning: int = logbook.data.n
	var i: int = counts.get(morning,0)
	counts[morning] = i+1
	var bounds := head_mesh.get_aabb()
	var head := Rect2()
	for j in 8:
		var v := eye.unproject_position(head_mesh.to_global(bounds.get_endpoint(j)))
		v = (v-m.hud.origin)/m.hud.zoom
		head = Rect2(v,Vector2.ZERO) if j==0 else head.expand(v)
	var hud = m.hud
	var bottom: float = maxf(hud.DAWN_TITLE.y+hud.font.get_descent(hud.DAWN_SIZE),hud.DAWN_SUB.y+hud.font.get_descent(hud.DAWN_NOTE))+5.
	clearance = minf(clearance,head.position.y-bottom)
	if head.position.y<=bottom or bottom>=718.:
		intrusions+=1
	if head.position.y<=hud.DAWN_VEIL.y+hud.DAWN_RADIUS.y:
		under_veil+=1
	if m.line!="":
		lines+=1
	if i in [47,97] or (morning==1 and i in [2,19,71,148,176,191,201]):
		await super.capture("dawn-%d-%03d"%[morning,i])

func capture(tag: String) -> void:
	if tag in ["02-blame","04h-tea"]:
		await super.capture(tag)
