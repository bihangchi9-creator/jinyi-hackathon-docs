extends RefCounted
## Draw the gold leaf as narrow convex ribbons, measured in millimetres.
## The tapered tips and shallow cross-section catch the raking light.

var _tool: SurfaceTool = SurfaceTool.new()
var _count: int = 0


func cloud() -> ArrayMesh:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_line(16, PackedInt32Array([
		-489,108, -370,129,-320,19,-162,39,
		-243,-24,-146,-119,-63,-79, -40,-187,126,-187,144,-85,
		231,-126,308,-36,255,29, 229,65,163,53,173,9,
		183,-31,239,-23,222,10, 218,20,207,20,204,15]))
	_line(12, PackedInt32Array([
		-491,109, -317,156,-271,60,-137,79, -11,101,-9,16,-55,6,
		-117,-11,-121,55,-84,49, -69,48,-71,30,-79,31]))
	_line(15, PackedInt32Array([
		-181,128, -79,81,63,164,97,48, 110,-8,75,-31,35,-21,
		1,-15,-11,-47,3,-76, 38,-137,126,-82,79,-49,
		62,-37,38,-60,58,-69]))
	_line(12, PackedInt32Array([
		-352,147, -194,176,-120,120,4,143, 87,158,129,115,166,94,
		273,38,342,172,483,62]))
	_line(11, PackedInt32Array([
		141,-5, 110,61,169,66,194,44,
		191,47,189,48,188,49]))
	_line(10, PackedInt32Array([
		278,46, 348,64,386,90,484,62,
		402,67,365,7,301,5]))
	_line(9, PackedInt32Array([
		-435,43, -360,49,-338,-20,-274,-24, -213,-27,-219,-93,-259,-92,
		-289,-92,-289,-51,-268,-62, -259,-66,-267,-71,-267,-71]))
	_line(9, PackedInt32Array([239,-124, 316,-140,332,-57,416,-84, 367,-49,292,-123,239,-124]))
	_tool.generate_normals()
	return _tool.commit()


func _line(width: float, values: PackedInt32Array) -> void:
	var nodes: PackedVector2Array = PackedVector2Array()
	for i: int in range(0, values.size(), 2):
		nodes.append(Vector2(values[i], values[i + 1]) * 0.001)
	var path: PackedVector2Array = PackedVector2Array([nodes[0]])
	for j: int in range(0, nodes.size() - 3, 3):
		for t: int in range(1, 25):
			path.append(nodes[j].bezier_interpolate(nodes[j+1], nodes[j+2], nodes[j+3], t / 24.0))
	for i: int in path.size():
		var direction: Vector2 = path[mini(i + 1, path.size()-1)] - path[maxi(i - 1, 0)]
		var normal: Vector2 = Vector2(-direction.y, direction.x).normalized()
		var taper: float = smoothstep(0.0, 19.0, mini(i, path.size() - 1 - i))
		for k: int in 5:
			var across: float = k * 0.5 - 1.0
			var p: Vector2 = path[i] + normal * across * width * 0.0005 * lerpf(0.12, 1.0, taper)
			_tool.add_vertex(Vector3(p.x, 0.075 - across * across * 0.00135, p.y))
			if k > 0 and i > 0:
				for index: int in [-6, -1, -5, -5, -1, 0]:
					_tool.add_index(_count + index)
			_count += 1
