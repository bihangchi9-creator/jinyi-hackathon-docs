extends "res://museum/carver.gd"
## Low relief of the kneeling artisan, local front is -X. Each articulated part
## is one colored mesh so the figure can move without rebuilding surfaces.
const CLOTH := Color("446272")
const FOLD := Color("273d4d")
const EDGE := Color("74969a")
const BELT := Color("392c28")
const SKIN := Color("945e3a")
const HAIR := Color("211e1f")
const LINEN := Color("dbc492")
const LARCH := Color("80512d")

func oval(p: Vector3, size: Vector3, color: Color, lean: float = 0) -> void:
	var start: int = verts.size()
	for i: int in 9:
		var angle: float = PI*(float(i)/8.0-.5)
		var y: float = sin(angle)
		var r: float = maxf(.007,cos(angle))
		for j: int in 16:
			var v := Vector3(r*cos(TAU*j/16),y,r*sin(TAU*j/16))
			var n: Vector3 = (v/size).normalized().rotated(Z,lean)
			point(p+(v*size).rotated(Z,lean),n,color,Vector2.ZERO)
			if i>0:
				var a: int = start+i*16+j
				var b: int = start+i*16+(j+1)%16
				connect_quad(a-16,a,b,b-16,false)

func kneel() -> ArrayMesh:
	for side: int in [-1,1]:
		var outward: Vector3 = Z*side
		oval(Vector3(.13,.091,.0)+outward*.102,Vector3(.26,.085,.092),HAIR,.12)
		oval(Vector3(-.132,.15,.0)+outward*.114,Vector3(.295,.111,.109),FOLD,-.06)
		oval(Vector3(-.231,.29,.0)+outward*.11,Vector3(.29,.14,.136),CLOTH,-.25)
	oval(Vector3(.006,.262,.0),Vector3(.221,.165,.248),FOLD)
	for i: int in 3:
		var p := Vector3(-.34,.279+.043*i,.226)
		chain([p-X*.074,p,p+X*.212-UP*.041,p+X*.378-UP*.115],.014,.004,EDGE,7)
	var block_center := Vector3(-.984,0,.17)
	block(block_center+UP*.085,Vector3(.57,.16,.38),BELT)
	block(block_center+UP*.191,Vector3(.54,.08,.41),LARCH)
	block(block_center+UP*.263,Vector3(.43,.078,.31),Color("7b817b"))
	for side: int in [-1,1]:
		block(block_center+UP*.15+X*side*.201,Vector3(.028,.17,.412),INK)
	return build()

func coat() -> ArrayMesh:
	oval(Vector3(-.067,.251,0),Vector3(.187,.322,.209),CLOTH,.25)
	oval(Vector3(-.117,.437,0),Vector3(.171,.142,.26),CLOTH,.14)
	oval(Vector3(-.033,.118,0),Vector3(.202,.073,.219),BELT,.175)
	tube(Vector3(-.105,.118,.21),Vector3(.048,.141,.221),.012,.012,LINEN)
	oval(Vector3(-.168,.522,0),Vector3(.111,.131,.12),SKIN)
	var collar := PackedVector3Array([Vector3(-.04,.567,-.06),Vector3(-.091,.573,.118),
		Vector3(-.221,.486,.17),Vector3(-.256,.334,.167),Vector3(-.25,.235,.076)])
	chain(collar,.047,.016,FOLD,10)
	for i: int in collar.size():
		collar[i] += Vector3(-.018,.019,.024)
	chain(collar,.019,.007,EDGE,7)
	# The far arm steadies the work, the near shoulder carries the swinging elbow.
	var support := PackedVector3Array([Vector3(-.123,.438,-.16),Vector3(-.375,.23,-.128),
		Vector3(-.636,.091,-.11),Vector3(-.787,.045,.03)])
	chain(support,.121,.058,FOLD,12)
	oval(Vector3(-.839,.025,.061),Vector3(.098,.046,.066),SKIN)
	oval(Vector3(-.123,.32,.194),Vector3(.123,.201,.122),CLOTH,-.103)
	for j: int in 3:
		var q := Vector3(-.183,.323+j*.045,.288)
		chain([q-X*.032,q,q+X*.096-UP*.032],.009,.005,EDGE,6)
	return build()

func face() -> ArrayMesh:
	oval(Vector3(-.026,.142,0),Vector3(.15,.172,.134),SKIN)
	oval(Vector3(-.079,.055,0),Vector3(.085,.104,.105),SKIN,-.36)
	oval(Vector3(-.094,.019,0),Vector3(.076,.075,.108),BELT,-.1)
	oval(Vector3(-.169,.11,0),Vector3(.034,.044,.037),SKIN,-.24)
	oval(Vector3(.014,.192,0),Vector3(.15,.151,.143),HAIR,.41)
	oval(Vector3(.087,.302,0),Vector3(.082,.075,.097),HAIR)
	oval(Vector3(.081,.269,0),Vector3(.086,.034,.096),FOLD)
	oval(Vector3(-.017,.208,0),Vector3(.173,.053,.151),FOLD,.14)
	for i: int in [-1,1]:
		var side: Vector3 = Z*i
		oval(Vector3(.021,.107,0)+side*.134,Vector3(.031,.049,.022),SKIN,-.16)
		oval(Vector3(-.137,.147,0)+side*.075,Vector3(.021,.008,.021),BELT,.18)
		oval(Vector3(-.157,.072,0)+side*.036,Vector3(.014,.018,.04),BELT)
		chain([Vector3(.103,.231,0),Vector3(.189,.149,0)+side*.03,
			Vector3(.223,.063,0)+side*.049,Vector3(.282,.016,0)+side*.074],.026,.008,FOLD)
	return build()

func swing() -> ArrayMesh:
	oval(Vector3(-.155,-.038,0),Vector3(.252,.117,.119),CLOTH,.205)
	for i: int in 4:
		var p := Vector3(-.242+i*.046,-.088+i*.021,.092)
		chain([p-Z*.033-UP*.052,p,p-X*.059+UP*.081],.012,.006,EDGE,6)
	tube(Vector3(-.279,-.065,0),Vector3(-.393,-.101,0),.104,.067,FOLD,16,true)
	for j: int in 2:
		var p := Vector3(-.319-j*.03,-.073-j*.011,0)
		tube(p,p-X*.009-UP*.003,.092-.008*j,.092-.008*j,LINEN,14)
	oval(Vector3(-.441,-.106,.003),Vector3(.091,.068,.064),SKIN,.32)
	for j: int in 4:
		var p := Vector3(-.41-j*.023,-.098,.051)
		tube(p-UP*.047,p+UP*.029,.011,.014,SKIN,7,true)
	tube(Vector3(-.321,-.111,0),Vector3(-.851,-.104,0),.021,.028,LARCH,11,true)
	var head := Vector3(-.791,-.102,0)
	tube(head-UP*.103,head+UP*.103,.076,.071,LARCH,14,true)
	for side: int in [-1,1]:
		var p: Vector3 = head+UP*.073*side
		tube(p,p+UP*.014,.078,.076,BELT,14,true)
	return build()
