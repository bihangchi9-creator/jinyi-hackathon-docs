extends Node3D
## Static archaeology and the speculative reconstruction share a single local reference frame.
const Ruins := preload("res://museum/ruins.gd")
const Relief := preload("res://museum/relief.gd")
const Cypress := preload("res://museum/cypress.gd")
const Hall := preload("res://museum/hall.gd")
const Canopy := preload("res://museum/canopy.gd")
const Carver := preload("res://museum/carver.gd")
const EMBERS := preload("res://museum/embers.gdshader")
const STONE := preload("res://museum/stone.gdshader")
const MEMORY := preload("res://museum/memory.gdshader")

var _amount: float = 0.0
var _memory := ShaderMaterial.new()
var _hall: Node3D
var _embers: MeshInstance3D
var _gold := ShaderMaterial.new()

func _ready() -> void:
	var anchor := Node3D.new()
	anchor.name = "ModelAnchor"
	add_child(anchor)
	var stone := ShaderMaterial.new()
	stone.shader = STONE
	_memory.shader = MEMORY
	_batch(anchor, "Terrace", Ruins.new().make(), stone)
	_batch(anchor, "Dragons", Relief.new().make(), stone)
	_batch(anchor, "Cypresses", Cypress.new().make(), stone)
	_hall = Node3D.new()
	_hall.name = "Reconstruction"
	anchor.add_child(_hall)
	var timber := Hall.new()
	var roofs := Canopy.new()
	_batch(_hall, "Timber", timber.make(), _memory)
	_batch(_hall, "GlazedRoofs", roofs.make(), _memory)
	_sparks(timber.verts,roofs.verts)
	set_memory(_amount)

func set_memory(amount: float) -> void:
	_amount = clampf(amount,0.0,1.0)
	if is_instance_valid(_embers):
		_hall.visible = _amount>0.0
		_memory.set_shader_parameter(&"amount",_amount)
		_embers.visible = _amount>0.0 and _amount<1.0
		_gold.set_shader_parameter(&"amount",_amount)

func _batch(parent: Node3D, title: String, mesh: ArrayMesh, material: Material) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	model.name = title
	model.mesh = mesh
	model.material_override = material
	parent.add_child(model)
	return model

func _sparks(timber: PackedVector3Array, roofs: PackedVector3Array) -> void:
	# Seed every mote on the actual geometry. Only the moving edge lights them up.
	var dust := Carver.new()
	for i: int in 2400:
		var source: PackedVector3Array = timber if i%2==0 else roofs
		var p: Vector3 = source[dust.rng.randi_range(0,source.size()-1)]
		var seed := Color(dust.rng.randf(),0,0)
		var n: int = dust.verts.size()
		for uv: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			dust.point(p,Vector3.BACK,seed,uv)
		dust.connect_quad(n,n+1,n+2,n+3,false)
	_gold.shader = EMBERS
	_embers = _batch(_hall,"Fireflies",dust.build(),_gold)
	_embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_embers.extra_cull_margin = .52
