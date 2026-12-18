extends "res://museum/carver.gd"
## Twisted cypresses confined to the two outer margins of the sand table.
const BARK := Color("503e2e")
const NEEDLES := Color("233b2a")

func make() -> ArrayMesh:
	for side: int in [-1,1]:
		var p := Vector3(5.33*side,0,-1.23 if side<0 else -1.99)
		var trunk := PackedVector3Array()
		for i: int in 9:
			var h: float = i/8.0
			var q: Vector3 = p+X*side*(.13*sin(h*8)+.12*h)+Z*.14*cos(h*9)+UP*h*(3.09 if side<0 else 3.59)
			trunk.append(q)
		for j: int in 9:
			var a: float = TAU*j/9
			var vein := PackedVector3Array()
			for k: int in trunk.size():
				var b: float = a+.45*k
				vein.append(trunk[k]+Vector3(sin(b),0,cos(b))*(.174-k*.019))
			var root: Vector3 = trunk[0]+Vector3(sin(a),0,cos(a))*rng.randf_range(.3,.51)
			tube(root,vein[1],.036,.088,BARK,6)
			chain(vein,.09,.013,BARK.darkened(rng.randf_range(0,.44)),6)
		chain(trunk,.181,.014,BARK)
		for j: int in range(3,9):
			for k: int in 3:
				var angle: float = j*2.4+k*TAU/3.0
				var delta := Vector3(cos(angle),rng.randf_range(.25,.58),sin(angle))
				delta *= rng.randf_range(.47,1.12)*(1.0-.11*(j-3))
				var root: Vector3 = trunk[j]
				var fork := root+delta*.68-UP*.106
				var tip := root+delta
				chain([root,root+delta*.4+UP*.043,fork,tip],.073,.019,BARK)
				cluster(tip,rng.randf_range(.35,.62))
				var bud: Vector3 = fork+Vector3(delta.z,.33,-delta.x)*.34
				tube(fork,bud,.034,.012,BARK,5)
				cluster(bud,.29)
	for i: int in verts.size():
		var v: Vector3 = verts[i]
		if absf(v.x)<4.85:
			v.x = signf(v.x)*(4.61+.24*exp((absf(v.x)-4.85)/.24))
		v.y = maxf(.0,v.y)
		verts[i] = v
	return build()

func cluster(tip: Vector3, size: float) -> void:
	finish = GREEN
	for j: int in 12:
		var a: float = j*2.4
		var radial: float = sqrt(j/12.0)
		var r: float = size*rng.randf_range(.33,.7)
		var jitter: float = rng.randf_range(-.1,.1)
		var p: Vector3 = tip+size*Vector3(cos(a)*radial,.39-radial*.28+jitter,sin(a)*radial)
		var top: Vector3 = p+UP*r*rng.randf_range(.27,.50)
		var tint: Color = NEEDLES.lerp(Color("5c6a3e"),rng.randf_range(.09,.67))
		var arc := PackedVector3Array()
		for k: int in 10:
			var b: float = TAU*k*.1
			arc.append(p+Vector3(cos(b),rng.randf_range(-.30,.18),sin(b))*r*(1.0 if k%2==0 else .71))
		for k: int in 5:
			var i: int = 2*k
			var next: int = (i+2)%10
			quad(top,arc[i],arc[i+1],arc[next],tint,UP,Vector2(.14,0),Vector2.ONE,Vector2.ONE,Vector2.ONE)
			quad(p-UP*r*.28,arc[i],arc[i+1],arc[next],tint.darkened(.24),-UP,Vector2(.14,0),Vector2.ONE,Vector2.ONE,Vector2.ONE)
	finish = 0
