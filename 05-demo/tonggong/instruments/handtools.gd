extends "res://instruments/craft.gd"

func brush(anchor: Node3D) -> void:
	var bamboo: Material = finish("ad6734", 2)
	var fibre: Material = finish("f5e3b2", 6)
	var ochre: Material = finish("c19e69", 6)
	var down: Material = finish("fff4d4", 6)
	var silver: Material = finish("d2c6a5", 1)
	lathe(bamboo, [Vector2(0,-.131), Vector2(.039,-.131), Vector2(.039,-.091),
		Vector2(.032,-.057), Vector2(.029,.017), Vector2(.031,.17), Vector2(.032,.204),
		Vector2(.027,.245), Vector2(.024,.284), Vector2(.021,.29), Vector2(0,.29)], 24,true)
	lathe(dark, [Vector2(0,.267), Vector2(.026,.267),Vector2(.026,.285),
		Vector2(.022,.292),Vector2(.012,.295),Vector2(0,.295)], 24,true)
	lathe(silver, [Vector2(0,-.167), Vector2(.047,-.167), Vector2(.047,-.150),
		Vector2(.041,-.112), Vector2(.041,-.086), Vector2(0,-.086)], 28,true)
	for x: float in [-.155,-.139,-.102,-.087,.212,.267]:
		var r: float = .048 if x < -.12 else (.042 if x < 0 else (.033 if x < .25 else .027))
		lathe(gold if x > 0. else bronze, [Vector2(r-.003,x-.004), Vector2(r,x-.002),
			Vector2(r,x+.002), Vector2(r-.003,x+.004)], 24, true)
	lathe(fibre, [Vector2(0,-.291),Vector2(.036,-.289),Vector2(.046,-.262),
		Vector2(.042,-.163), Vector2(0,-.163)], 24, true)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 319
	for i: int in 42:
		var t: float = TAU * i / 84.
		var radial: Vector3 = Vector3(0, cos(t), sin(t))
		var tip: float = -.294996 if i == 0 else rng.randf_range(-.294,-.276)
		var spread: Vector3 = radial * rng.randf_range(.043,.055)
		spread.z *= 1.24
		var mat: Material = [ochre, down, fibre, down, fibre][i % 5]
		for s: float in [-1., 1.]:
			band(mat, [Vector3(-.167,0,0) + radial * s * .042, Vector3(-.221,0,0) + radial * s * .045,
				Vector3(-.259,0,0) + spread * s * .985, Vector3(tip,0,0) + spread * s], .00285, 6, .00024)
	mount(anchor, true)

func seal(anchor: Node3D) -> void:
	var pale: Material = finish("a5c29d", 3)
	var stone: Material = finish("296356", 3)
	slab(silk, Vector3(0,-.159,0), Vector3(.20,.002,.20), .006,.0005)
	slab(jade, Vector3(0,-.094,0), Vector3(.21,.130,.206), .008,.004)
	slab(stone, Vector3(0,-.024,0), Vector3(.210,.017,.210), .01,.005)
	slab(jade, Vector3(0,-.011,0), Vector3(.182,.016,.182), .011,.006)
	for y: float in [-.145,-.045]:
		trim(gold, Vector3(0,y,0), .207,.207,.008,.0015)
	trim(gold, Vector3(0,-.020,0), .20,.20,.013,.0022)
	# A pierced, serpentine chi finial with a swept crest and bifurcated horns.
	var spine: PackedVector3Array = []
	for j: int in 41:
		var angle: float = j * PI / 40.
		spine.append(Vector3(.055*cos(angle),.017+.101*sin(angle),-.015+.028*cos(angle*2.)))
	band(jade, spine,.035,18,.03)
	for sign_z: float in [-1.,1.]:
		var ridges: PackedVector3Array = []
		for j: int in 33:
			var p: Vector3 = spine[4+j]
			ridges.append(p + Vector3(0,.006,.030*sign_z))
		band(stone, ridges,.004,8)
	for j: int in 11:
		var p: Vector3 = spine[10+j*2]
		var crest: float = .009 + .005 * sin(PI * j / 10.)
		oval(pale, p+Vector3(0,.028,0),Vector3(.009,crest,.009),12)
	oval(jade, Vector3(-.052,.049,.025), Vector3(.043,.042,.047),20)
	oval(pale, Vector3(-.059,.024,.060), Vector3(.032,.022,.027))
	oval(stone, Vector3(-.059,.032,.081), Vector3(.019,.008,.009))
	for side: float in [-1.,1.]:
		var eye: Vector3 = Vector3(-.052 + side*.021,.056,.062)
		oval(stone,eye,Vector3(.009,.006,.006),12)
		oval(gold,eye + Vector3(0,0,.005),Vector3(.004,.003,.003),10)
		band(pale,[eye + Vector3(-side*.01,.006,.002),eye+Vector3(side*.009,.014,0),
			eye+Vector3(side*.019,.021,-.016)],.006,8,.002)
		var root: Vector3 = Vector3(-.052 + side*.019,.074,.028)
		var tip: Vector3 = root + Vector3(side*.011,.042,-.011)
		band(pale,[root, root + Vector3(side*.004,.019,-.016),tip,tip+Vector3(.015,.012,-.012)],.008,9,.002)
		band(pale,[tip,tip+Vector3(side*.005,.01,.007)],.004,7,.001)
		for k: int in 3:
			var tuft: Vector3 = Vector3(-.052 + side*.034,.057-k*.012,.031)
			band(jade,[tuft,tuft+Vector3(side*.01,.009,-.013),tuft+Vector3(side*.006,.013,-.033)],.007,7,.001)
	# A continuous curl runs from the right haunch to the front edge.
	var curl: PackedVector3Array = []
	for j: int in 40:
		var a: float = j * .185
		var r: float = lerpf(.046,.005,j/39.)
		curl.append(Vector3(.034 + sin(a)*r,.018+.015*j/39.,.04-cos(a)*r))
	band(jade,curl,.021,12,.008)
	# Gold cloud incision on the front of the plinth.
	for s: float in [-1.,1.]:
		var line: PackedVector3Array = []
		for j: int in 36:
			var a: float = j * .17
			var r: float = lerpf(.032,.004,j/35.)
			line.append(Vector3(s*(.032 - r*cos(a)),-.094 + r*sin(a),.1033))
		band(gold,line,.0017)
	mount(anchor, true)
