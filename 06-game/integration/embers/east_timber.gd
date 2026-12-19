extends RefCounted
## The work surface exists at dawn. Its broken beam belongs exclusively to
## the carpenter's later account. All offsets are metres from the table top.
const K = preload("res://world/architecture/study.gd")
const Stock = preload("res://integration/embers/kesi/joinery.gd")
const Kiln = preload("res://integration/embers/kiln.gd")
const SPLIT := 32
const PERCH := .032
const Y := .070
const Z := .0925
const OUT := Vector3(0.,.707107,.707107)
const UP_EDGE := Vector3(0.,.707107,-.707107)

# x, position across the split, radius along and across the grain
const CHIPS: Array[Vector4] = [
	Vector4(.136,.53,.014,.008),Vector4(.196,.341,.029,.014),
	Vector4(.219,.712,.015,.009),Vector4(.283,.53,.042,.031),
	Vector4(.348,.34,.022,.018),Vector4(.394,.594,.012,.016)]

static func install(host: Node3D, surface: Vector3) -> Node3D:
	var rack := K.pivot(host,"EastBench",surface)
	_supports(rack)
	var sample := K.pivot(rack,"GlazedFracture",Vector3.UP*(PERCH+Y))
	sample.hide()
	var wood := Stock.new()
	var flakes := K.new()
	_beam(wood)
	_ceramic(wood,flakes)
	wood.attach(sample,"SplitOak",Stock.coat())
	var celadon := ShaderMaterial.new()
	celadon.shader = preload("res://integration/embers/celadon.gdshader")
	celadon.set_shader_parameter("broken",true)
	flakes.attach(sample,"EmbeddedGlaze",celadon)
	K.shadow(sample,Vector3(0.,-PERCH-Y+.002,0.),Vector2(1.56,.372))
	var fill := OmniLight3D.new()
	fill.name = "ReflectedDaylight"
	fill.position = Vector3(.29,.33,.24)
	fill.light_color = Color("ffebca")
	fill.light_energy = .058
	fill.omni_range = .862
	fill.light_volumetric_fog_energy = 0.
	sample.add_child(fill)
	return sample

static func _supports(rack: Node3D) -> void:
	var wood := Stock.new()
	var metal := Stock.new()
	for at: float in [-.299,.214]:
		wood.stave(Vector3(at,PERCH*.5,0.),Vector3(.078,.445,PERCH),Stock.ELM,Vector3.BACK,.005)
		for end: float in [-1.,1.]:
			var p := Vector3(at,PERCH+.017,end*.132)
			wood.stave(p,Vector3(.07,.034,.044),Stock.WOOD)
			wood.peg(p+Vector3.UP*.017,Vector3.UP,.0053)
		K.shadow(rack,Vector3(at,.001,0.),Vector2(.157,.841))
	# A carpenter's square and shallow knife marks, well clear of the trace.
	wood.stave(Vector3(-.597,.014,.0),Vector3(.042,.51,.028),Stock.PEAR,Vector3.BACK)
	wood.stave(Vector3(-.724,.008,.198),Vector3(.015,.221,.048),Stock.ELM,Vector3.RIGHT)
	metal.stave(Vector3(-.604,.014,.201),Vector3(.046,.03,.063),Stock.BRONZE)
	for i in 21:
		var z := -.234+.018*i
		wood.timber(Vector3(-.616,.0284,z),Vector3(-.607+(.009 if i%5==0 else 0.),.0284,z),.0012,.0013,Stock.END,.0002)
	for i in 37:
		var x := .026+.512*sin(201.35*i)
		var z := .225+.061*cos(i*17.05)
		wood.timber(Vector3(x,.0008,z),Vector3(x+.017+.013*cos(i*1.19),.0008,z+.007*sin(1.11*i)),.0008,.0018,Stock.PEAR,.0001)
	wood.attach(rack,"StopsAndRule",Stock.coat())
	metal.attach(rack,"Joint",Stock.coat(Stock.Coat.BRASS))

# The broken upper arris widens into the oak. Use the same surface to seat
# each fragment. UV.y remains longitudinal even across the broken fibres.
static func _groove(x: float, u: float) -> Vector3:
	var wear := smoothstep(.008,.334,x)
	var depth := .004+(.076+.002*sin(53.*x))*wear
	var g := sin(PI*u)
	var channel := wear*g*(-.006+.0012*sin(83.*u+4.*x)+.00066*cos(59.*u-x*7.))
	return Vector3(x,Y-(1.-u)*depth+channel,Z-u*depth+channel)

static func _profile(x: float) -> PackedVector3Array:
	var section := PackedVector3Array([Vector3(x,-Y+.005,Z)])
	for i in SPLIT+1:
		section.append(_groove(x,float(i)/SPLIT))
	section.append_array(PackedVector3Array([Vector3(x,Y,-Z+.004),Vector3(x,Y-.004,-Z),
		Vector3(x,-Y+.005,-Z),Vector3(x,-Y,-Z+.005),Vector3(x,-Y,Z-.005),section[0]]))
	if x>.36:
		for i in section.size():
			var p := section[i]
			var amount := .013*sin(297.*p.y+69.*p.z)+.009*cos(187.*p.z)+.01*sin(p.y*135.)
			section[i].x += amount*smoothstep(.36,.454,x)
	return section

static func _triangle(mesh: K, a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	var normal := (b-a).cross(c-a).normalized()
	var n := mesh.verts.size()
	for p: Vector3 in [a,b,c]:
		mesh.point(p,normal,color,Vector2(p.y+p.z*.5,p.x))
	mesh.faces.append_array(PackedInt32Array([n,n+2,n+1]))

# A recess is darker than the exposed end grain. Keep the falloff on the
# wood itself, so neither bright polygons nor a black outline halo the glaze.
static func _occlusion(p: Vector3, seats: PackedVector3Array) -> float:
	var depth := .0
	for i in CHIPS.size():
		var d := p-seats[i]
		var u := d.x/(CHIPS[i].z+.003)
		var v := d.dot(UP_EDGE)/(CHIPS[i].w+.003)
		depth = maxf(depth,1.-smoothstep(.39,2.,u*u+v*v))
	return depth*.204

static func _beam(wood: Stock) -> void:
	var old := _profile(-.47)
	for j in old.size()-1:
		_triangle(wood,Vector3(-.47,0,0),old[j],old[j+1],Stock.END)
	var seats := PackedVector3Array()
	for chip in CHIPS:
		seats.append(_groove(chip.x,chip.y))
	for i in 67:
		var x := -.47+.53*float(i+1)/10. if i<10 else .06+.394*float(i-9)/57.
		var row := _profile(x)
		for j in row.size()-1:
			var dye := Color("643821")
			if j>0 and j<=SPLIT:
				var torn := Color("b27746").darkened(.063+.083*sin(j*21.71)+.047*sin(j*6.+.39*i)+.185*sin(j*PI/SPLIT))
				dye = dye.lerp(torn,smoothstep(.03,.24,row[j].x-.045*sin(j*37.)))
			if j==0:
				dye = dye.darkened(.142)
			var n := wood.verts.size()
			var normal := (row[j]-old[j]).cross(old[j+1]-old[j]).normalized()
			for p: Vector3 in [old[j],row[j],row[j+1],old[j+1]]:
				var contact := _occlusion(p,seats) if j<=SPLIT+1 and p.x>.10 else .0
				wood.point(p,normal,dye.darkened(contact),Vector2(p.y-p.z+.273,p.x))
			wood.indices(n,n+1,n+2,n+3)
		old = row
	for j in old.size()-1:
		_triangle(wood,Vector3(.454,0,0),old[j+1],old[j],Color("9b6137"))
	# Tear with the grain. Close the uneven end of each splinter.
	for i in 20:
		var z := -.084+.0085*i
		var height := .029+.021*cos(i*2.385)
		var y := -.012+.012*sin(i*41.)
		var start := Vector3(.416,y,z)
		var tip := Vector3(.498+.037*cos(2.27*i)+.022*sin(.41*i),y+.008*cos(6.5*i),z-.002)
		var dye := Color("ad754b").darkened(.174+.118*cos(i*41.3))
		var near := PackedVector3Array()
		var far := PackedVector3Array()
		for k in 6:
			var d := TAU*k/6.
			var offset := Vector3(0.,height*cos(d),.006*sin(d))
			near.append(start+offset)
			far.append(tip+offset*.42+Vector3.RIGHT*(.009*sin(k*3.14+.4*i)+.015*cos(11.*k+i)))
		for k in 6:
			var l := (k+1)%6
			wood.quad(near[k],near[l],far[l],far[k],dye,Vector2(.012,.086))
			_triangle(wood,tip,far[k],far[l],dye.darkened(.19))

# Cuts are measured on the curved wall of the cup. The longest flake
# keeps part of one gilded petal and its raised bead, as on the intact lamp.
class Chip:
	var origin: Vector3
	var across: Vector3
	var rise: Vector3
	func point(uv: Vector2) -> Vector3:
		return origin+across*uv.x+rise*uv.y-OUT*(2.62*uv.x*uv.x+.82*uv.y*uv.y)
	func normal(uv: Vector2) -> Vector3:
		return (across-OUT*5.24*uv.x).cross(rise-OUT*1.64*uv.y).normalized()

static func _ceramic(wood: Stock, flakes: K) -> void:
	var cuts := [
		[-1.,.29,-.53,-.07,.87,-.53,.54,1.,.01,.55],
		[-.91,-.64,.04,-.84,1.,-.31,.52,-.09,.27,.46,-.47,.91],
		[-1.,-.19,.91,-.81,.64,.82,-.19,.52],
		[-1.,-.38,-.12,-1.,.56,-.71,.83,-.33,.71,-.24,1.,.46,.13,.77,-.2,1.,-.76,.84,-.67,.52],
		[-1.,-.29,-.56,-.86,.88,-.37,.36,.78,.29,.63,.03,.81],
		[-.8,-.86,.79,-.35,.39,.09,.59,.31,-.24,.93,-.62,.51]]
	for i in CHIPS.size():
		var c := CHIPS[i]
		var chip := Chip.new()
		chip.origin = _groove(c.x,c.y)+OUT*(.0049 if i!=3 else .0078)
		chip.across = Vector3.RIGHT-OUT*(.119+.083*sin(7.11*i))
		chip.rise = UP_EDGE+OUT*(.131*cos(4.54*i))
		var rim := PackedVector2Array()
		var cut: Array = cuts[i]
		for j in range(0,cut.size(),2):
			rim.append(Vector2(cut[j]*c.z,cut[j+1]*c.w))
		var dye := Kiln.JADE.darkened(.046+.12*sin(8.9*i))
		for j in rim.size():
			var a := rim[j]
			var b := rim[(j+1)%rim.size()]
			var k := flakes.verts.size()
			for uv: Vector2 in [Vector2.ZERO,a,b]:
				flakes.point(chip.point(uv),chip.normal(uv),dye,uv)
			flakes.faces.append_array(PackedInt32Array([k,k+2,k+1]))
			var u := chip.point(a)
			var v := chip.point(b)
			var left := u+chip.across*(a.normalized().x*.0009)+chip.rise*(a.normalized().y*.0009)-OUT*.00074
			var right := v+chip.across*(b.normalized().x*.0009)+chip.rise*(b.normalized().y*.0009)-OUT*.00074
			flakes.quad(u,left,right,v,Kiln.LINING)
			flakes.quad(left,left-OUT*.012,right-OUT*.012,right,Kiln.CLAY)
			if i==1 and j==0:
				flakes.quad(u,v,v.lerp(chip.origin,.17)+OUT*.00031,u.lerp(chip.origin,.17)+OUT*.00031,Kiln.GOLD)
		if i==3:
			# Follow the same convex face instead of drawing a symbol in screen space.
			for side: float in [-1.,1.]:
				var line := PackedVector3Array()
				for t: Vector2 in [Vector2(.0165,-.017),Vector2(.016,-.007),Vector2(.015,.001),Vector2(.013,.006),Vector2(.010,.011),Vector2(.006,.016),Vector2(0.,.022)]:
					line.append(chip.point(Vector2(t.x*side,t.y)))
				flakes.cord(line,.00178,Kiln.GOLD,10)
				for bead in line:
					flakes.oval(bead,Vector3.ONE*.00178,Kiln.GOLD,Basis.IDENTITY,8)
			flakes.oval(chip.point(Vector2(0.,.005)),Vector3.ONE*.00472,Kiln.GOLD)
	# Thin, splayed fibres overlap the sunken edges.
	for j in 19:
		var u := .48+.31*sin(j*13.17)
		var x := .168+.226*sin(j*4.12)*sin(j*4.12)
		var a := _groove(x-.041,u)
		var b := _groove(x+.018,u+.02*sin(j*13.))+OUT*(.002+.006*cos(7.*j))
		var s := UP_EDGE*(.0013+.0007*cos(j*4.))
		var dye := Stock.BAMBOO.darkened(.18+.13*sin(j*2.))
		_triangle(wood,a+s,a-s,b,dye)
		_triangle(wood,a+OUT*.0018,a+s,b,dye.lightened(.105))
