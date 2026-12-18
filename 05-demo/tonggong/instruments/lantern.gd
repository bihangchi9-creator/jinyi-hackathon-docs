extends "res://instruments/craft.gd"

func build(anchor: Node3D) -> void:
	# Turned, stepped foot. The broadest eave is precisely 0.38 across.
	lathe(dark, [Vector2(0,-.33), Vector2(.119,-.33), Vector2(.131,-.322),
		Vector2(.124,-.309), Vector2(.112,-.30), Vector2(.116,-.284),
		Vector2(.141,-.268), Vector2(.156,-.248), Vector2(0,-.248)], 32)
	lathe(gold, [Vector2(.128,-.325), Vector2(.134,-.319), Vector2(.13,-.314)], 32)
	lathe(bronze, [Vector2(0,-.278), Vector2(.14,-.278), Vector2(.17,-.264),
		Vector2(.18,-.258), Vector2(.18,-.248), Vector2(.16,-.239), Vector2(.16,-.217),
		Vector2(.17,-.211), Vector2(.17,-.204), Vector2(0,-.204)], 8, false, PI / 8.)
	lathe(gold, [Vector2(.179,-.254), Vector2(.182,-.252), Vector2(.179,-.246)], 8, false, PI / 8.)
	lathe(gold, [Vector2(.16,-.222), Vector2(.164,-.218), Vector2(.16,-.214)], 8, false, PI / 8.)
	lathe(bronze, [Vector2(0,.062), Vector2(.17,.062), Vector2(.17,.071),
		Vector2(.16,.078), Vector2(.16,.10), Vector2(.2056545,.11),
		Vector2(.2056545,.117), Vector2(.15,.129), Vector2(.12,.146),
		Vector2(.077,.156), Vector2(.077,.171), Vector2(0,.171)], 8, false, PI / 8.)
	lathe(gold, [Vector2(.196,.108), Vector2(.2056545,.111), Vector2(.2056545,.117)], 8, false, PI / 8.)
	lathe(dark, [Vector2(0,.167), Vector2(.081,.167), Vector2(.087,.176),
		Vector2(.058,.183), Vector2(.037,.185), Vector2(0,.185)], 24)
	oval(jade, Vector3(0,.19,0), Vector3(.027,.021,.027))
	for i: int in 8:
		var angle: float = TAU * i / 8. + PI / 8.
		var radial: Vector3 = Vector3(cos(angle), 0, sin(angle))
		var post: Vector3 = radial * .156
		band(bronze, [post + Vector3.DOWN * .207, post + Vector3.UP * .066], .0098, 10)
		for y: float in [-.196, .056]:
			oval(gold, post + Vector3.UP * y, Vector3(.012,.011,.012), 8)
		band(gold, [radial * .199 + Vector3.UP * .118, radial * .149 + Vector3.UP * .13,
			radial * .119 + Vector3.UP * .147, radial * .076 + Vector3.UP * .158], .0034)
		_window(angle + PI / 8.)
	_glass()
	_loop()
	mount(anchor, false)

func _window(angle: float) -> void:
	var axis: Vector3 = Vector3(cos(angle), 0, sin(angle))
	var hor: Vector3 = axis.cross(Vector3.UP)
	var mid: Vector3 = axis * .145 + Vector3.DOWN * .07
	var flower: PackedVector3Array = []
	for i: int in 33:
		var theta: float = TAU * i / 32.
		var radius: float = .038 + .008 * cos(theta * 4.)
		flower.append(mid + (hor * cos(theta) + Vector3.UP * sin(theta)) * radius)
	band(bronze, flower, .0038)
	for sign_y: float in [-1., 1.]:
		var v: Vector3 = Vector3.UP * sign_y
		for side: float in [-1., 1.]:
			var u: Vector3 = hor * side
			band(gold, [mid + u * .055 + v * .095, mid + u * .036 + v * .095,
				mid + u * .036 + v * .114, mid + u * .015 + v * .114, mid + u * .015 + v * .135], .0032)
			band(bronze, [mid + u * .052 + v * .03, mid + u * .021 + v * .065, mid + v * .079], .0031)
		band(bronze, [mid + v * .045, mid + v * .135], .0035)
		oval(gold, mid + v * .078, Vector3.ONE * .006, 8)
		oval(jade, mid + v * .16, Vector3(.009,.009,.009), 10)

func _loop() -> void:
	for s: float in [-1., 1.]:
		oval(bronze, Vector3(.117 * s,.151,0), Vector3(.016,.022,.016))
		oval(gold, Vector3(.117 * s,.151,.013), Vector3(.008,.008,.006))
	for wire: int in 2:
		var path: PackedVector3Array = []
		for j: int in 65:
			var a: float = PI * j / 64.
			var offset: float = .003 * sin(a * 24. + PI * wire)
			path.append(Vector3((.117 + offset) * cos(a), .151 + (.171 + offset) * sin(a), .003 * cos(24. * a + PI * wire)))
		band(gold if wire == 0 else bronze, path, .0045, 8)
	for j: int in range(-4, 5):
		var a: float = PI * .5 + j * .072
		var half: float = .03
		var a1: Vector3 = Vector3(.117 * cos(a - half), .151 + .171077 * sin(a - half), 0)
		var a2: Vector3 = Vector3(.117 * cos(a + half), .151 + .171077 * sin(a + half), 0)
		band(gold if absi(j) == 4 else silk, [a1, a2], .008, 10)

func _glass() -> void:
	var wick: StandardMaterial3D = StandardMaterial3D.new()
	wick.albedo_color = Color("ffe1a4")
	wick.emission_enabled = true
	wick.emission = Color("fff1ce")
	wick.emission_energy_multiplier = 3.7
	oval(wick, Vector3(0,-.071,0), Vector3(.071,.158,.071), 28)
	var screen: ShaderMaterial = ShaderMaterial.new()
	screen.shader = preload("res://instruments/horn.gdshader")
	lathe(screen, [Vector2(.129,-.208), Vector2(.138,-.126), Vector2(.138,-.01), Vector2(.129,.064)], 32)
