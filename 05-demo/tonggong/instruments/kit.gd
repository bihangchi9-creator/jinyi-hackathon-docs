extends RefCounted

const Lantern: GDScript = preload("res://instruments/lantern.gd")
const Desk: GDScript = preload("res://instruments/desk.gd")
const HandTools: GDScript = preload("res://instruments/handtools.gd")

static func make(id: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = id
	var anchor: Node3D = Node3D.new()
	anchor.name = "ModelAnchor"
	root.add_child(anchor)
	match id:
		"lamp": Lantern.new().build(anchor)
		"tray": Desk.new().tray(anchor)
		"book": Desk.new().book(anchor)
		"seal": HandTools.new().seal(anchor)
		"brush": HandTools.new().brush(anchor)
		_: push_error("Unknown instrument %s" % id)
	return root
