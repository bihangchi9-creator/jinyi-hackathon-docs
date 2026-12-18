extends "res://museum/carver.gd"
## The lip deliberately stops at the two joints. All foundation caps end at y = .46.
const BAYS: Array[float] = [-3.30,-2.08,-0.74,0.74,2.08,3.30]
const ROWS: Array[float] = [-0.07,-0.69,-2.43,-3.05]

func make() -> ArrayMesh:
	block(Vector3(0,.201,-1.456), Vector3(8.66,.402,4.088), DARK.darkened(.35))
	for course: Vector4 in [Vector4(.0,.075,1.18,0), Vector4(.075,.21,.72,.02),
			Vector4(.21,.34,1.04,.02), Vector4(.34,.402,1.42,0)]:
		var left: float = -4.35
		while left < 4.349:
			var right: float = left + course.z * rng.randf_range(.8,1.31)
			if right > 4.02:
				right = 4.35
			slab(Vector3((left+right)/2,course.x,.41-course.w),right-left-.006,
				course.y-course.x,.42, STONE.darkened(.23) if course.w>0 else STONE,.009)
			left = right
	for row: int in 10:
		var left: float = -4.35
		while left < 4.349:
			var right: float = left+rng.randf_range(.59,1.10)
			if right>4.02:
				right = 4.35
			slab(Vector3((left+right)/2,.401,.414-row*.412), right-left-.004,
				.059,.412,STONE.darkened(.12),.007)
			left = right
	for sign_x: int in [-1,1]:
		for ends: Vector2 in [Vector2(1.20,1.42),Vector2(2.52,3.39),Vector2(3.39,4.35)]:
			slab(Vector3(sign_x*(ends.x+ends.y)*.5,.46,.43),ends.y-ends.x-.004,.15,.44,PALE,.017)
		for j: int in 5:
			slab(Vector3(4.18*sign_x,.46,-.16-.74*j),.34,.15,.733,STONE,.015)
		slab(Vector3(3.43*sign_x,.46,-3.37),1.11,.15,.25,STONE,.015)
		rubble(sign_x)
		rail(sign_x)
	for x: float in BAYS:
		for z: float in ROWS:
			pedestal(Vector3(x,.46,z))
	stairway()
	for i: int in verts.size():
		var v: Vector3 = verts[i]
		if v.y<0 or v.z>1.58:
			verts[i] = Vector3(v.x,maxf(0,v.y),minf(1.58,v.z))
	return build()

func slab(base: Vector3, w: float, h: float, d: float, tint: Color, lip: float) -> void:
	var color: Color = tint.darkened(rng.randf_range(0,.16))
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var c := PackedVector3Array()
	for s: Vector2 in [Vector2(-1,-1), Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var v := Vector3(s.x*w*.5,0,s.y*d*.5)
		var cut: float = lip*rng.randf_range(.6,1.54)
		a.append(base+v)
		b.append(base+v+UP*(h-cut))
		c.append(base+v+UP*h-Vector3(s.x,0,s.y)*cut)
	for i: int in 4:
		var j: int = (i+1)%4
		var face: Vector3 = ((a[i]+a[j])*.5-base).normalized()
		quad(a[i],a[j],b[j],b[i],color,face)
		quad(b[i],b[j],c[j],c[i],color.lightened(.06),face+UP)
	quad(c[0],c[1],c[2],c[3],color,UP)

func pedestal(p: Vector3) -> void:
	slab(p,.402,.049,.402,STONE,.012)
	drum(p,.048,.033,.187,.177,PALE)
	drum(p,.081,.019,.16,.14,DARK)
	drum(p,.1,.033,.128,.166,STONE)
	drum(p,.133,.029,.166,.151,PALE)
	drum(p,.162,.014,.135,.135,DARK)
	for i: int in 12:
		var v := Vector3(cos(TAU*i/12),0,sin(TAU*i/12))
		tube(p+v*.133+UP*.10,p+v*.161+UP*.143,.01,.016,PALE,5)

func stairway() -> void:
	for j: int in 7:
		var h: float = .46*(j+1)/7
		var front: float = 1.58-j*.96/7
		slab(Vector3(0,0,front-.069),2.19,h,.138,PALE,.008)
	var angle: float = atan2(.46,.96)
	var slope := Basis(X,angle)
	var center := Vector3(0,.258,1.10)
	block(center,Vector3(.68,.074,1.066),DARK,slope)
	for sign_x: int in [-1,1]:
		block(center+X*.355*sign_x,Vector3(.063,.112,1.066),PALE,slope)
		block(center+X*.31*sign_x,Vector3(.019,.091,1.066),STONE,slope)
		block(center+X*1.119*sign_x,Vector3(.162,.148,1.066),STONE,slope)
		block(center+X*1.119*sign_x+UP*.072,Vector3(.136,.047,1.066),PALE,slope)

func rail(side: int) -> void:
	var p := Vector3(side*1.11,0,1.49)
	var delta := Vector3(0,.395,-.809)
	for i: int in 3:
		var foot: Vector3 = p+delta*i*.5
		slab(foot,.179,.156,.18,STONE,.012)
		slab(foot+UP*.147,.118,.249,.118,PALE,.011)
		slab(foot+UP*.385,.15,.048,.15,STONE,.009)
		drum(foot,.43,.039,.056,.053,PALE,8)
		drum(foot,.47,.074,.052,.081,STONE,8)
		drum(foot,.544,.054,.081,.023,PALE,8)
		bead(foot+UP*.603,.028,PALE)
	for i: int in 2:
		var mid: Vector3 = p+delta*(.25+.5*i)
		var slope := Basis(X,atan2(.395,.809))
		block(mid+UP*.255,Vector3(.072,.148,.378),STONE,slope)
		block(mid+UP*.362,Vector3(.096,.067,.452),PALE,slope)
		block(mid+UP*.40,Vector3(.072,.021,.452),STONE,slope)
		block(mid+UP*.23,Vector3(.084,.033,.425),DARK,slope)

func rubble(side: int) -> void:
	for i: int in 71:
		var p := Vector3(rng.randf_range(3.53,3.99)*side,.467,rng.randf_range(-3.13,-.14))
		var r: float = rng.randf_range(.018,.11)
		tube(p-UP*.012,p+UP*r*.68+X*.016,r,r*.7,DARK if i%3==0 else STONE,5,true)
	for i: int in 4:
		var p := Vector3(4.16*side,.61,-.004-.933*i)
		slab(p,.252,.067,.273,PALE,.012)
		drum(p,.063,.05,.115,.096,STONE,8)
		slab(p+UP*.107,.15,rng.randf_range(.055,.22),.154,STONE,.018)
	for i: int in 20:
		var p := Vector3(side*rng.randf_range(3.56,4.05),.472,rng.randf_range(-2.2,-.12))
		for j: int in 9:
			var v := Vector3(rng.randf_range(-.086,.086),rng.randf_range(.03,.135),rng.randf_range(-.08,.08))
			tube(p,p+v,.008,.001,Color("777340"),3)
