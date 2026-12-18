extends "res://instruments/craft.gd"

const KAI: Font = preload("res://art/LXGWWenKai-Regular.ttf")

func tray(anchor: Node3D) -> void:
	# The stone sits 0.109 above the origin. Its underside is at 0.034.
	var lining: Material = finish("27413e", 4)
	slab(wood, Vector3(0,-.011,0), Vector3(1.334,.068,.696), .064, .012)
	slab(wood, Vector3(0,.013,0), Vector3(1.38,.039,.74), .063, .014)
	trim(dark, Vector3(0,.035,0), 1.33, .690, .053, .020)
	trim(wood, Vector3(0,.033,0), 1.339, .699, .061, .020)
	trim(gold, Vector3(0,.052,0), 1.347, .707, .057, .0027)
	trim(bronze, Vector3(0,.007,0), 1.378, .738, .063, .001)
	trim(gold, Vector3(0,.035,0), 1.274, .634, .034, .0026)
	slab(lining, Vector3(0,.0325,0), Vector3(1.256,.003,.615), .032, .0007)
	for x: float in [-1., 1.]:
		for z: float in [-1., 1.]:
			var foot: Vector3 = Vector3(.55 * x, -.048, .261 * z)
			slab(dark, foot, Vector3(.16,.014,.091), .012, .005)
			var a: Vector3 = Vector3(x * .602, .035, z * .280)
			var u: Vector3 = Vector3.LEFT * x
			var v: Vector3 = Vector3.FORWARD * z
			band(gold, [a + v * .077, a, a + u * .143], .0021)
			band(bronze, [a + u * .018 + v * .077, a + u * .018 + v * .018, a + u * .107 + v * .018,
				a + u * .107 + v * .036, a + u * .081 + v * .036], .002)
			oval(gold, a + u * .038 + v * .039, Vector3(.011,.002,.011), 12)
			oval(jade, a + u * .038 + v * .039, Vector3(.007,.004,.007), 12)
	mount(anchor, true)

func book(anchor: Node3D) -> void:
	var cloth: Material = finish("203c43", 4)
	var pages: Material = finish("cfb183", 5)
	var sheet: Material = finish("eddab0", 5)
	var rule: Material = finish("ac6d51", 4)
	slab(cloth, Vector3(0,-.021,0), Vector3(1.48,.023,.96), .023, .004)
	trim(gold, Vector3(0,-.009,0), 1.448,.927,.015,.0018)
	for sign_x: float in [-1., 1.]:
		var cx: float = sign_x * .364
		for leaf: int in 6:
			var drift: float = sin(leaf * 17.) * .003
			slab(pages if leaf % 2 == 0 else sheet, Vector3(cx + drift, -.006 + .005 * leaf, drift),
				Vector3(.691 - .002 * leaf, .005, .897 - .002 * leaf), .009, .001)
		slab(sheet, Vector3(cx,.024,0), Vector3(.684,.006,.887), .008,.001)
		trim(rule, Vector3(cx,.0273,0), .611,.814,.003,.00165)
		trim(rule, Vector3(cx,.0273,0), .584,.789,.003,.00078)
		if sign_x < 0.:
			for x: float in [-.225,-.397,-.536]:
				var z: float = .117 if x < -.39 else .393
				band(rule, [Vector3(x,.0275,-.393), Vector3(x,.0275,z)], .00075, 4)
		else:
			for side: float in [-1.,1.]:
				band(rule, [Vector3(cx,.0275,.393*side), Vector3(cx,.0275,.044*side)], .0012, 4)
		for s: float in [-1.,1.]:
			var corner: Vector3 = Vector3(sign_x * .683, -.005, s * .456)
			slab(bronze, corner, Vector3(.106,.009,.034), .006,.002)
			oval(gold, corner, Vector3(.007,.007,.007), 10)
	# Sewn spine with pairs of gilt end caps.
	band(cloth, [Vector3(0,.009,-.47),Vector3(0,.009,.47)], .0235, 20)
	for z: float in [-.439,-.291,0.,.291,.439]:
		band(bronze, [Vector3(0,.009,z-.006), Vector3(0,.009,z+.006)], .0235, 20)
		for s: float in [-1.,1.]:
			band(gold, [Vector3(s*.009,.029,z), Vector3(s*.036,.026,z+.01)], .0015)
	# Leave a 0.21 square at (-0.51, 0.273) for the host's actual seal.
	_column(anchor, "景陵祾恩殿", .510, -.284, .130, .116)
	_column(anchor, "·", .364, 0, 0, .095)
	_column(anchor, "勘察记", .218, -.138, .139, .106)
	_column(anchor, "原件归安，", -.145, -.296, .126, .104)
	_column(anchor, "缺处暂留", -.309, -.196, .133, .108)
	mount(anchor, true)

func _column(anchor: Node3D, words: String, x: float, z: float, spacing: float, size: float) -> void:
	for i: int in words.length():
		var text: Label3D = Label3D.new()
		text.font = KAI
		text.font_size = 96
		text.pixel_size = size / 96.
		text.modulate = Color("362621")
		text.text = words[i]
		text.position = Vector3(x, .030, z + spacing * i)
		if words[i] == "，":
			text.position += Vector3(.031, 0, -.024)
		text.rotation.x = -PI * .5
		text.outline_size = 0
		text.double_sided = false
		text.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		anchor.add_child(text)
