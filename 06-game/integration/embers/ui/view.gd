extends RefCounted
## Views hold no game state. Case and Ledger remain authoritative while a
## sheet is open, even when the world is paused or the window is resized.
const Brush = preload("res://integration/embers/ui/brush.gd")
const GOLD := Brush.GOLD
const GLOW := Brush.GLOW
const PEARL := Brush.PEARL
const MUTE := Brush.MUTE
const NIGHT := Brush.NIGHT
const BLUE := Brush.BLUE
const RED := Brush.RED
const INK := Brush.INK
const FAINT := Brush.FAINT
const FLAKE := Brush.FLAKE
const HEI := Brush.HEI
const SONG := Brush.SONG
const ORDINAL := Brush.ORDINAL
var b: Brush
var m: Node3D
var d: RefCounted

func _init(canvas: Brush) -> void:
	b = canvas
	m = b.host
	d = b.book
