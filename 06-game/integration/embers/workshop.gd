extends Node3D
## The fragment, rolled cloth and local return all share a single loom.
const Timber = preload("res://integration/embers/east_timber.gd")
const Loom = preload("res://integration/embers/kesi/loom.gd")
const Table = preload("res://integration/embers/offering.gd")
const BLOCK := Vector3(3.68,1.22,-2.69)
var loom: Loom
var fragments: StaticBody3D
var m: Node3D
var sample: Node3D

func build(host: Node3D, pos: Vector3) -> void:
	m = host
	loom = Loom.new()
	loom.name = "Silk"
	add_child(loom)
	loom.position = pos
	loom.build()
	fragments = Table.table(self,Vector3(BLOCK.x,0,BLOCK.z),1.91,.79,.89,"EastTable")
	sample = Timber.install(self,Vector3(BLOCK.x,.89,BLOCK.z))

func set_shuttle(x: float) -> void:
	loom.x = x
	loom.update_model()

func apply(s: String,t: float,enabled: bool,occupied: bool) -> void:
	var display := enabled
	if loom.visible!=display:
		loom.activate(display)
	fragments.collision_layer = 4 if enabled else 0
	# The carpenter salvages this timber after the crash. Even a fully
	# shattered lamp in the living scene does not put it on the rack.
	sample.visible = enabled and m.ledger.data.n>=2
	if not display:
		return
	var row := 2 if m.ledger.data.woven else 1
	if loom.row!=row or (s!="thread" and loom.moving):
		loom.row = row
		if row<2 or s!="thread" or loom.finishing<.0: loom.cancel()
	loom.present(s,t,m.clock,occupied)
