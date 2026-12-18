extends "res://museum/carver.gd"
## Shallow carved relief, in the local frame of the inclined central slab.
const LIGHT := Color("c8beaa")
const DARKER := Color("847f72")

func make() -> ArrayMesh:
	for side: int in [-1,1]:
		dragon(side)
		for i: int in 4:
			cloud(Vector3(.246*side,0,-.415+i*.254), side, .043)
		cloud(Vector3(.092*side,0,.384),-side,.045)
		cloud(Vector3(.075*side,0,-.442),side,.043)
		for i: int in 22:
			var corner := Vector3(.28*side,.002,-.50+i*.046)
			var step: Vector3 = -X*.017*side
			chain([corner,corner+step,corner+step+Z*.025,corner+Z*.025,corner+Z*.046],.004,.005,PALE,4)
	bead(Vector3(0,.014,-.254),.038,LIGHT)
	for i: int in 9:
		var dir := Vector3(cos(i*TAU/9),0,sin(i*TAU/9))
		var p := Vector3(0,.008,-.254)+dir*.049
		chain([p,p+dir*.017,p+dir*.03+dir.cross(UP)*.024],.009,.002,LIGHT)
	var basis := Basis(X,atan2(.46,.96))
	for i: int in verts.size():
		verts[i] = Vector3(0,.258,1.1)+basis*(verts[i]+UP*.037)
		norms[i] = basis*norms[i]
	return build()

func dragon(side: int) -> void:
	var path := PackedVector3Array()
	var dx: Vector3 = X*side
	for i: int in 39:
		var t: float = i/38.0
		path.append(dx*(.133+.077*sin(t*PI*4.2+.25))+Z*(-.215+.667*t)+UP*.013)
	carve(path,.038,.007,PALE,10)
	for i: int in 1+36:
		var t: float = i/38.0
		var r: float = lerpf(.038,.007,t)
		var p: Vector3 = path[i]+UP*r*.77
		var n: Vector3 = (path[i+1]-path[i]).normalized().cross(UP)
		chain([p+n*r,p+UP*.006+Z*.012,p-n*r],.005,.004,LIGHT,4)
		if i%2==0:
			tube(p-n*r*.58,p-n*r*1.37+Z*.019,.009,.001,LIGHT,5)
	for i: int in [5,14,22,29]:
		var p: Vector3 = path[i]
		var arm: Vector3 = dx*(1 if i==14 or i==29 else -1)
		var end: Vector3 = p+arm*.084-Z*.035
		carve([p,p+arm*.061+Z*.026,end],.020,.009,LIGHT,7)
		for k: int in [-1,0,1]:
			chain([end,end+arm*.017*k-Z*.027,end+arm*.028*k-Z*.034],.008,.002,PALE)
	var head: Vector3 = path[0]+UP*.017-dx*.025
	bead(head,.059,PALE,12)
	for tuft: int in 5:
		var n: Vector3 = dx*cos(-1.18+tuft*.59)+Z*sin(-1.18+tuft*.59)
		var p: Vector3 = head+n*.029+UP*.016
		carve([p,p+n*.029+UP*.008,p+n*.053,n*.077+p-Z*.031],.016,.002,LIGHT,6)
	bead(head-dx*.053-Z*.021,.031,LIGHT)
	for k: int in [-1,1]:
		var start: Vector3 = head+Z*.031*k
		var eye: Vector3 = start+UP*.03-dx*.018
		bead(eye,.018,LIGHT)
		bead(eye+UP*.012,.009,DARKER)
		carve([eye+dx*.029+Z*k*.011,eye+UP*.018+Z*k*.011,eye-dx*.013+UP*.017],.004,.008,LIGHT,6)
		carve([start,start+dx*.05-Z*.037,start+dx*.069-Z*.115],.013,.002,LIGHT,6)
		tube(start+dx*.044-Z*.035,start+dx*.101-Z*.076,.009,.002,PALE)
		var mouth: Vector3 = head-dx*.061
		bead(mouth+UP*.025+Z*k*.012,.006,DARKER,6)
		carve([mouth,mouth+Z*.056*k,mouth-dx*.039+Z*.092*k,mouth+Z*.13*k],.006,.002,LIGHT,6)

func cloud(p: Vector3, side: int, r: float) -> void:
	var path := PackedVector3Array()
	for i: int in 16:
		var t: float = i/15.0
		path.append(p+Vector3(side*cos(9*t)*r*t,.005,sin(9*t)*r*t))
	carve(path,.006,.012,STONE,7)
	var end: Vector3 = path[-1]
	chain([end,end-X*side*.029+Z*.024,end-X*side*.071+Z*.026],.013,.003,PALE)

func carve(path: PackedVector3Array, r: float, s: float, color: Color, sides: int) -> void:
	# Swept rings share their vertices across every turn of the carved spine.
	var start: int = verts.size()
	var last: int = path.size()-1
	for i: int in path.size():
		var axis: Vector3 = (path[mini(i+1,last)]-path[maxi(i-1,0)]).normalized()
		var u: Vector3 = axis.cross(UP).normalized()
		var v: Vector3 = axis.cross(u)
		var radius: float = lerpf(r,s,float(i)/last)
		for j: int in sides:
			var direction: Vector3 = u*cos(TAU*j/sides)+v*sin(TAU*j/sides)
			point(path[i]+direction*radius,direction,color,Vector2.ZERO)
			var a: int = start+i*sides+j
			var b: int = start+i*sides+(j+1)%sides
			if i>0:
				connect_quad(a-sides,b-sides,b,a,false)
			if j>1 and i==0:
				indices.append_array(PackedInt32Array([start,a-1,a]))
			if j>1 and i==last:
				indices.append_array(PackedInt32Array([start+i*sides,a,a-1]))
