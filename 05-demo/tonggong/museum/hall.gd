extends "res://museum/carver.gd"
const Ruins := preload("res://museum/ruins.gd")
const NARROW: Array[float] = [-.87,.87]
const SIDES: Array[float] = [-1.49,-.87,.87,1.49]
const C := Vector3(0,0,-1.56)
const MAROON := Color("531f1b")
const VERMILION := Color("bb4431")

func make() -> ArrayMesh:
	for x: float in Ruins.BAYS:
		for z: float in Ruins.ROWS:
			column(Vector3(x,0,z))
	for normal: Vector3 in [Z,-Z,X,-X]:
		var lateral: Vector3 = UP.cross(normal)
		var wide: bool = normal.z != 0
		var base: Vector3 = C+normal*(.875 if wide else 3.12)
		var bays: Array[float] = Ruins.BAYS if wide else NARROW
		for i: int in bays.size()-1:
			var span: float = bays[i+1]-bays[i]
			var p: Vector3 = base+lateral*(bays[i]+span*.5)
			windows(p,span,lateral,normal,6 if (i==2 or not wide) else 4)
		frame(normal, false)
		frame(normal, true)
	dedication()
	return build()

func column(p: Vector3) -> void:
	drum(p,.636,1.05,.104,.087,RED,20)
	drum(p,.636,.077,.109,.109,MAROON)
	drum(p,1.434,.112,.093,.093,JADE)
	finish = METAL
	for y: float in [.645,.708,1.432,1.516]:
		var r: float = .112 if y<1 else .096
		drum(p,y,.012,r,r,GOLD)
	for i: int in 6:
		var n := Vector3(sin(TAU*i/6),0,cos(TAU*i/6))
		bead(p+UP*1.474+n*.093,.013,GOLD,5)
	finish = 0

func windows(p: Vector3, span: float, u: Vector3, out: Vector3, count: int) -> void:
	var basis := Basis(u,UP,out)
	var w: float = (span-.144)/count
	block(p+UP*1.107-out*.058,Vector3(span,1.26,.106),MAROON,basis)
	block(p+UP*.539,Vector3(span,.135,.13),INK,basis)
	block(p+UP*.601,Vector3(span,.028,.118),GOLD,basis)
	for i: int in count:
		var q: Vector3 = p+u*w*(i+.5-count*.5)+out*.015
		var center: Vector3 = q+UP*1.189
		var dx: Vector3 = u*(w*.5-.014)
		var dy: Vector3 = UP*.283
		finish = PANE
		quad(center-dx-dy,center+dx-dy,center+dx+dy,center-dx+dy,Color("ffd885"),out)
		finish = 0
		block(q+UP*.748,Vector3(w-.021,.255,.035),LACQUER,basis)
		block(q+UP*.748+out*.019,Vector3(w-.057,.20,.016),MAROON,basis)
		block(q+UP*.748+out*.027,Vector3(w-.077,.175,.011),LACQUER,basis)
		block(q+UP*1.15-dx,Vector3(.026,1.08,.051),RED,basis)
		block(q+UP*1.15+dx,Vector3(.022,1.08,.05),LACQUER,basis)
		finish = METAL
		for y: float in [.631,.852,.906,1.472]:
			block(q+UP*y+out*.02,Vector3(w-.014,.009,.018),YELLOW,basis)
		if out != Z:
			finish = 0
			continue
		var lock: Vector3 = q+UP*.877+out*.032
		bead(lock,.018,GOLD,7)
		var d: Vector3 = q+UP*.743+out*.035
		chain([d+UP*.067,d+u*.042,d-UP*.067,d-u*.042,d+UP*.067],.005,.005,GOLD,4)
		bead(d,.013,YELLOW,5)
		finish = 0
	for y: float in [.876,1.495,1.559]:
		block(p+UP*y+out*.023,Vector3(span,.043,.045),RED,basis)
	block(p+UP*1.605,Vector3(span,.133,.156),BLUE,basis)

func frame(out: Vector3, high: bool) -> void:
	var u: Vector3 = UP.cross(out)
	var basis := Basis(u,UP,out)
	var wide: bool = out.z!=0
	var pos: Vector3 = C+out*(1.49 if wide else 3.30)
	var w: float = 3.30 if wide else 1.49
	var y: float = 1.514
	if high:
		pos -= out*(.354 if wide else .125)
		w = 3.175 if wide else 1.136
		y = 2.30
	for row: Vector4 in [Vector4(.066,.137,.0,.208),Vector4(.235,.09,.136,.21)]:
		var p: Vector3 = pos+UP*(row.x+y)+out*row.z
		var width: float = w*2+row.z*2+.19
		block(p,Vector3(width,row.y,row.w),JADE if row.x<.1 else BLUE,basis)
		var mid: Vector3 = p+out*(row.w*.5+.002)
		var dx: Vector3 = u*width*.5
		var dy: Vector3 = UP*row.y*.5
		finish = FRIEZE
		quad(mid-dx-dy,mid+dx-dy,mid+dx+dy,mid-dx+dy,JADE,out,Vector2.ZERO,
			Vector2(width,0),Vector2(width,row.y),Vector2(0,row.y))
		finish = METAL
		for s: int in [-1,1]:
			block(mid+dy*s,Vector3(width,.011,.014),GOLD,basis)
		finish = 0
	var bays: Array[float] = Ruins.BAYS if wide else SIDES
	for i: int in bays.size():
		var here: float = bays[i]*w/(3.30 if wide else 1.49)
		bracket(pos+u*here+UP*(y+.03),basis,1.0)
		if i==0 or out==-Z:
			continue
		var prev: float = bays[i-1]*w/(3.30 if wide else 1.49)
		var steps: int = 3 if here-prev>1.02 else 1
		for k: int in range(1,steps):
			bracket(pos+u*lerpf(prev,here,float(k)/steps)+UP*(y+.08),basis,.76)

func bracket(p: Vector3, basis: Basis, scale: float) -> void:
	var u: Vector3 = basis.x*scale
	var out: Vector3 = basis.z*scale
	var up: Vector3 = UP*scale
	block(p+out*.094,Vector3(.12,.072,.18)*scale,LACQUER,basis)
	for i: int in 3:
		var b: Vector3 = p+up*(.048+i*.066)+out*(.166+i*.067)
		var span: float = .097+.043*i
		block(b,Vector3(span*2,.031,.091)*scale,JADE if i!=1 else RED,basis)
		block(b+out*.032,Vector3(.072,.057,.139)*scale,BLUE,basis)
		block(b+out*.104,Vector3(.047,.032,.008)*scale,GOLD,basis)
		for sign_x: int in [-1,1]:
			var q: Vector3 = b+u*sign_x*span+up*.027
			block(q,Vector3(.053,.058,.088)*scale,YELLOW,basis)
			block(q+up*.035,Vector3(.076,.022,.12)*scale,LACQUER,basis)
	var tip: Vector3 = p+up*.242+out*.452
	tube(p+out*.13,tip,.035*scale,.023*scale,LACQUER,6,true)
	bead(tip,.024*scale,GOLD,6)

func dedication() -> void:
	# The horizontal tablet reads from right to left.
	var p := Vector3(0,2.421,.0)
	block(p,Vector3(.71,.252,.064),INK)
	finish = METAL
	block(p+Z*.033,Vector3(.679,.227,.019),YELLOW)
	finish = 0
	block(p+Z*.045,Vector3(.643,.206,.012),BLUE.darkened(.56))
	finish = METAL
	for side: int in [-1,1]:
		for row: int in [-1,1]:
			var corner: Vector3 = p+Z*.055+X*.292*side+UP*.075*row
			chain([corner-X*.034*side,corner,corner-UP*.045*row,corner-UP*.045*row-X*.021*side],
				.006,.006,GOLD,4)
		bead(p+Z*.052+X*.262*side,.014,GOLD,6)
	var letters := TextMesh.new()
	letters.text = "殿恩祾"
	letters.font = preload("res://art/LXGWWenKai-Regular.ttf")
	letters.font_size = 128
	letters.pixel_size = .0012
	letters.depth = 0
	letters.curve_step = 3
	var glyphs: Array = letters.get_mesh_arrays()
	var offset: int = verts.size()
	for v: Vector3 in glyphs[Mesh.ARRAY_VERTEX]:
		point(p+Z*.055+v,Z,Color("ffe59b"),Vector2.ZERO)
	for index: int in glyphs[Mesh.ARRAY_INDEX]:
		indices.append(index+offset)
