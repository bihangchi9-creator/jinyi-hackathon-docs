extends RefCounted
## Tailored around the wrist. Profile entries are axial distance and two radii.

const AXIS: Vector3 = Vector3(0.8660254,0,0.5)
const FRONT: Vector3 = Vector3(-0.5,0,0.8660254)
const SECTORS: int = 96

var _old: bool
var _st: SurfaceTool = SurfaceTool.new()
var _base: int = 0


func cut(artisan: bool) -> ArrayMesh:
	_old = artisan
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outline: Array[Vector3] = [
		Vector3(0.063,0.025,0.025),Vector3(0.050,0.088,0.062),
		Vector3(0.025,0.093,0.067),Vector3(0.005,0.098,0.071),
		Vector3(-0.004,0.102,0.075),Vector3(-0.008,0.109,0.081),
		Vector3(-0.006,0.116,0.087),Vector3(0.000,0.119,0.090),
		Vector3(0.008,0.120,0.091),Vector3(0.014,0.119,0.090),
		Vector3(0.024,0.120,0.091),Vector3(0.054,0.122,0.093),
		Vector3(0.077,0.124,0.094),Vector3(0.085,0.125,0.095),
		Vector3(0.092,0.122,0.092),Vector3(0.094,0.112,0.086),
		Vector3(0.099,0.113,0.088),Vector3(0.108,0.125,0.101)]
	var fit: float = 1.0 if _old else 0.89
	for i: int in outline.size():
		var p: Vector3 = outline[i]
		var depth: float = smoothstep(0.5,7.0,i)
		_loop(p.x,p.y*fit,p.z*fit,depth)
	for i: int in range(1,149):
		var t: float = 0.108 + 0.006*i + 0.000071*i*i
		var flare: float = 1.0-exp(-5.2*(t-0.108))
		var loose: float = (0.067 if _old else 0.046)*flare
		_loop(t,0.125*fit + loose,0.101*fit + loose,1.0)
	_st.generate_normals()
	return _st.commit()


func _point(t: float, w: float, h: float, a: float) -> Vector3:
	var center: Vector3 = Vector3(0.706,0.135,0.082) + AXIS*t
	center.y += 0.087*t + 0.018*sin(2.8*t)
	var loose: float = smoothstep(0.084,0.224,t)
	var seam: float = 0.003*sin(4*a+1.3)+0.002*sin(7*a+3.9)
	var bias: float = t + 0.029*cos(a+3.7*t)+0.013*sin(2*a-3*t)
	var folds: float = sin(5*a + 5*t)+0.64*sin(9*a-5*t)+0.31*sin(16*a+3*t)
	var ruche: float = 0.082*sin(33*bias) + 0.033*sin(66*bias+0.5)
	ruche += 0.062*sin(17*t-5*cos(a+0.58)) - 0.022*cos(12*a+24*t)
	var radius: float = 1.0 + folds*lerpf(0.022,0.062,loose) + loose*ruche
	var p: Vector3 = center + (Vector3.UP*cos(a)*h+FRONT*sin(a)*w)*radius
	p += AXIS * (seam+loose*0.011*cos(2*a+t))
	if _old:
		p.x = -p.x
	return p


func _loop(t: float, w: float, h: float, depth: float) -> void:
	for i: int in SECTORS+1:
		var a: float = TAU*i/SECTORS
		_st.set_uv(Vector2(t,a))
		_st.set_color(Color(depth,depth,depth,1.0))
		_st.add_vertex(_point(t,w,h,a))
		if i > 0 and _base > 0:
			var k: int = _base+i
			_quad(k-SECTORS-2,k-SECTORS-1,k,k-1)
	_base += SECTORS+1


func _quad(a: int,b: int,c: int,d: int) -> void:
	if _old:
		for i: int in [a,b,c,a,c,d]:
			_st.add_index(i)
	else:
		for i: int in [a,c,b,a,d,c]:
			_st.add_index(i)


func darn() -> ArrayMesh:
	_old = true
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Slightly uneven hand-darned stitches follow the same warped surface as the cuff.
	for line: int in 2:
		for stitch: int in 17:
			var a: float = -0.92 + 0.164*stitch + 0.009*sin(stitch+line)
			var t: float = 0.022 + 0.045*line + 0.002*sin(stitch*1.8 + line*0.3)
			for j: int in 7:
				var u: float = j/6.0
				var angle: float = a+0.132*u
				var raise_by: float = 0.0045*sin(PI*u)-0.0016
				var p: Vector3 = _point(t+0.002*u,0.118+t*0.08,0.089+t*0.062,angle)
				var n: Vector3 = Vector3.UP*cos(angle)+Vector3(0.5,0,0.8660254)*sin(angle)
				for k: int in 8:
					var b: float = k*PI/4.0
					var side: Vector3 = Vector3(-0.8660254,0,0.5)
					_st.add_vertex(p+n*raise_by+0.0024*(side*cos(b)+n*sin(b)))
					if j>0:
						var next: int = (k+1)%8
						_quad(_base+k-8,_base+next-8,_base+next,_base+k)
				_base += 8
	_st.generate_normals()
	return _st.commit()
