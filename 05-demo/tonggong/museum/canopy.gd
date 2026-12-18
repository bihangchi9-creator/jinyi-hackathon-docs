extends "res://museum/carver.gd"
## Four ruled, curved hip faces per tier. UVs stay plumb as the hips converge.
const C := Vector3(0,0,-1.56)
const BRONZE := Color("925528")
const SUN := Color("ffcf62")
var upper: bool
var width: float
var depth: float
var reach: float
var height: float
var level: float

func make() -> ArrayMesh:
	for tier: int in 2:
		upper = tier==1
		width = 3.72 if upper else 4.15
		depth = 1.79 if upper else 2.06
		reach = depth if upper else 1.065
		height = .825 if upper else .472
		level = 2.615 if upper else 1.925
		for normal: Vector3 in [X,Z,-X,-Z]:
			face(normal)
		for side: int in [-1,1]:
			for back: int in [-1,1]:
				hip(side,back)
	finish = METAL
	var ridge: Vector3 = C+UP*3.455
	for i: int in 28:
		var p: Vector3 = ridge+X*(i-13.5)*.14
		block(p,Vector3(.139,.09,.106),YELLOW)
		bead(p+Z*.055,.021,GOLD,6)
	tube(ridge-X*1.98+UP*.058,ridge+X*1.98+UP*.058,.029,.029,GOLD,10,true)
	for side: int in [-1,1]:
		chiwen(ridge+X*1.93*side,side)
	return build()

func surface(out: Vector3, u: float, t: float) -> Vector3:
	var wide: bool = out.z != 0
	var half: float = width if wide else depth
	var span: float = depth if wide else width
	var inset: float = reach*t
	var rise: float = height*t*(.42+.58*t)
	var tip: float = pow(maxf(0.0,1.0-(1.0-absf(u))*(half-inset)/1.35),3)
	rise += (.205 if upper else .232)*tip*pow(1.0-t,1.55)
	return C+out*(span-inset)+UP.cross(out)*u*(half-inset)+UP*(level+rise)

func uv(p: Vector3, out: Vector3, t: float) -> Vector2:
	return Vector2((p-C).dot(UP.cross(out))/.072,t*reach/.119)

func face(out: Vector3) -> void:
	var widthwise: bool = out.z != 0
	var half: float = width if widthwise else depth
	var steps: int = 48 if widthwise else 24
	var rows: int = 12 if upper else 8
	for i: int in steps:
		var u: float = 2.0*i/steps-1.0
		var v: float = 2.0*(i+1)/steps-1.0
		for j: int in rows:
			var t: float = float(j)/rows
			var h: float = float(j+1)/rows
			var a: Vector3 = surface(out,u,t)
			var b: Vector3 = surface(out,v,t)
			var c: Vector3 = surface(out,v,h)
			var d: Vector3 = surface(out,u,h)
			finish = TILE
			quad(a,b,c,d,YELLOW,UP,uv(a,out,t),uv(b,out,t),uv(c,out,h),uv(d,out,h))
			finish = 0
			quad(a-UP*.082,b-UP*.082,c-UP*.082,d-UP*.082,INK,-UP)
			if j==0:
				quad(a,b,b-UP*.075,a-UP*.075,BRONZE,out)
				quad(a-UP*.074,b-UP*.074,b-UP*.103,a-UP*.103,JADE,out)
				finish = METAL
				tube(a-UP*.071,b-UP*.071,.008,.008,GOLD,5)
	for i: int in range(-floori(half/.072),floori(half/.072)+1):
		var u: float = i*.072/half
		if out == -Z and i%2!=0:
			continue
		var p: Vector3 = surface(out,u,0)
		finish = METAL
		tube(p-out*.07,p+out*.016-UP*.005,.025,.024,YELLOW,6,true)
		if out==Z:
			tube(p+out*.016-UP*.005,p+out*.021-UP*.005,.014,.012,SUN,4,true)
		var tip: Vector3 = p+UP.cross(out)*.036
		tube(tip-UP*.018,tip-UP*.051,.023,.006,GOLD,5)
		if i%2==0 and out!=-Z:
			finish = 0.0
			tube(p-UP*.116-out*.02,p-UP*.072-out*.32,.022,.029,RED,5,false)
			tube(p-UP*.116-out*.025,p-UP*.116-out*.017,.016,.015,GOLD,4,true)

func hip(side: int, back: int) -> void:
	var out: Vector3 = Z*back
	var diag := Vector3(side*.707,0,back*.707)
	finish = METAL
	var prev: Vector3 = surface(out,side*back,0)+UP*.036
	for i: int in range(1,19):
		var p: Vector3 = surface(out,side*back,i/18.0)+UP*.036
		tube(prev,p,.046,.046,BRONZE,8,true)
		tube(prev+UP*.038,p+UP*.038,.024,.024,GOLD,7,true)
		prev = p
	for j: int in (7 if upper else 5):
		var t: float = .019+.096*j/reach
		var p: Vector3 = surface(out,side*back,t)+UP*.10
		var r: float = .041 if j==0 else .026
		bead(p,r,YELLOW,6)
		tube(p,p+diag*r+UP*r*1.75,r*.72,r*.46,GOLD,5,true)
		bead(p+diag*r*1.43+UP*r*1.73,r*.59,SUN,5)
		chain([p,p-diag*r*1.15+UP*r*.6,p-diag*r*.88+UP*r*1.72],r*.43,.002,SUN,5)
	var tip: Vector3 = surface(out,side*back,0)
	chain([tip,tip+diag*.048+UP*.09,tip+UP*.185],.035,.007,GOLD)
	tube(tip-UP*.074,tip-UP*.201,.007,.005,BRONZE,5)
	drum(tip,-.251,.061,.038,.016,GOLD,7)
	bead(tip-UP*.262,.011,GOLD,5)

func chiwen(p: Vector3, side: int) -> void:
	var d: Vector3 = X*side
	var crown: Vector3 = p+d*.093+UP*.25971
	var spine := PackedVector3Array([p-d*.03,p+d*.071+UP*.065,p+d*.123+UP*.156,
		p+d*.116+UP*.226,crown,p-d*.017+UP*.266,p-d*.04+UP*.205])
	chain(spine,.076,.015,YELLOW,9)
	bead(p+d*.046+UP*.085,.088,YELLOW)
	bead(p-d*.058+UP*.054,.053,GOLD)
	bead(p-d*.004+UP*.116+Z*.068,.018,SUN)
	for j: int in 5:
		var q: Vector3 = p+d*(.053+j*.014)+UP*(.056+.032*j)
		tube(q,q+d*.114+UP*.077,.029,.002,GOLD,6)
		tube(q+Z*.061,q+Z*.065-d*.064+UP*.055,.011,.002,SUN,5)
