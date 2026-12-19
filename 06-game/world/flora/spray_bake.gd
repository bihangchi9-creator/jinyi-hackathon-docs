extends SceneTree
## Offline atlas generator. Run from the project root with
## godot --headless --script res://world/flora/spray_bake.gd
## All branch, scale and leaf outlines are drawn here, with no input images.
const CELL := 1024
const BARK := Color("56422a")
var rng := RandomNumberGenerator.new()
var atlas := Image.create(CELL * 2, CELL * 2, false, Image.FORMAT_RGBA8)
var ink := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
var autumn := false
var sparse := false

func _init() -> void:
	for tile in 4:
		rng.seed = 1990 + tile * 302
		autumn = tile == 3
		sparse = tile == 2
		ink.fill(Color.TRANSPARENT)
		_spray(tile)
		atlas.blit_rect(ink, Rect2i(0, 0, CELL, CELL), Vector2i(tile % 2 * CELL, int(tile / 2) * CELL))
	var result := atlas.save_png("res://world/flora/texture/sprays.png")
	quit(result)

func _range(a: float, b: float) -> float:
	return rng.randf_range(a, b)

func _stroke(a: Vector2, b: Vector2, w0: float, w1: float, tint: Color) -> void:
	var steps := int(a.distance_to(b) * 1.35) + 1
	for i in steps + 1:
		var t := float(i) / steps
		var p := a.lerp(b, t)
		var w := lerpf(w0, w1, t)
		if p.x - w < 6.0 or p.y - w < 6.0 or p.x + w > CELL - 6.0 or p.y + w > CELL - 6.0:
			continue
		var radius := int(w)
		if radius < 1:
			ink.set_pixelv(Vector2i(p), tint)
		else:
			ink.fill_rect(Rect2i(Vector2i(p) - Vector2i.ONE * radius, Vector2i.ONE * (radius * 2 + 1)), tint)

func _fan(p: Vector2, axis: Vector2, size: float, tone: Color) -> void:
	var root := p + axis * size * 0.38
	_stroke(p, root, 0.7, 0.6, tone.darkened(0.27))
	var half_angle := _range(0.58, 1.19)
	for j in range(-24, 25):
		var t := float(j) / 24.0
		var v := axis.rotated(t * half_angle)
		var notch := 1.0 - 0.21 * exp(-absf(t) * 16.0)
		var edge := root + v * size * _range(0.59, 0.69) * notch
		_stroke(root, edge, 0.75, 1.0, tone * _range(0.92, 1.03))

func _scale_spray(p: Vector2, axis: Vector2, span: float, tone: Color) -> void:
	var q := p + axis * span
	_stroke(p, q, 2.0, 0.55, tone.darkened(0.16))
	for j in 9:
		var side := 1.0 if j % 2 else -1.0
		var f := (j + 1.0) / 11.0
		var base := p.lerp(q, f)
		var step := axis.rotated(side * _range(0.36, 0.78)) * (1.28-f) * span * _range(0.35, 0.55)
		var tint := tone.lerp(Color("a4af64"), _range(0.0, 0.27)) * _range(0.79, 1.0)
		_stroke(base, base + step, 2.15, 0.6, tint)
		for tooth in 4:
			var skew := 0.56 if tooth % 2 else -0.65
			var spot := base + step * (tooth + 1) * 0.19
			_stroke(spot, spot + step.rotated(skew) * _range(0.23, 0.44), 1.3, 0.65, tint * _range(0.8, 1.16))

func _twig(p: Vector2, axis: Vector2, length: float, base_tone: Color) -> void:
	var q := p + axis * length
	_stroke(p, q, 2.5, 0.6, BARK)
	var n := rng.randi_range(6, 10) if autumn or sparse else rng.randi_range(10, 18)
	for i in n:
		var r := (i + 1.0) / n
		var side := 1.0 if i % 2 else -1.0
		var dir := axis.rotated(_range(0.35, 1.24) * side)
		var start := p.lerp(q, r)
		if autumn:
			var amber := Color("b87515").lerp(Color("ffdc53"), _range(0.1, 0.98))
			_fan(start, dir, _range(18, 36), amber * _range(0.77, 1.0))
		else:
			var shade := base_tone.lerp(Color("87934d"), r * 0.38)
			_scale_spray(start, dir, _range(23, 53) * (1.1 - r*0.25), shade * _range(0.68, 1.15))

func _spray(tile: int) -> void:
	var bottom := Vector2(512, 1014)
	var top := Vector2(_range(414, 606), 148)
	var samples: Array[Vector2] = [bottom]
	var count := [17, 14, 12, 15][tile] as int
	var bend := _range(-66, 66)
	for i in count:
		var t := float(i+1) / count
		var p := bottom.lerp(top, t) + Vector2(sin(PI*t)*bend + _range(-14, 14), _range(-10,10))
		_stroke(samples[-1], p, 7.6 - 6.0*t, 6.9 - 6.1*t, BARK * _range(0.88,1.12))
		samples.append(p)
	var limbs := range(count)
	for n in range(count-1, 0, -1):
		var other := rng.randi_range(0,n)
		var held: int = limbs[n]
		limbs[n] = limbs[other]
		limbs[other] = held
	for i in limbs:
		var r := float(i+1) / count
		var sign_x := 1.0 if i % 2 else -1.0
		var p := samples[i+1]
		var sway := _range(30, 68) if tile == 1 else _range(6, 55)
		var breadth := (308.0 - (p.x - 512.0)*sign_x) * _range(0.74, 1.12)
		breadth *= pow(sin(PI * (0.14 + r * 0.85)), 0.58)
		var rise := minf(p.y-148.0, (100.0 + 56.0 * (1.0-r))*_range(0.78,1.49))
		var q := p + Vector2(sign_x*breadth, -rise)
		var parts := rng.randi_range(7, 11)
		var last := p
		var tone := Color("384b30").lerp(Color("778448"), _range(0.0, 0.83))
		if tile == 1:
			tone = tone.lerp(Color("41614b"), 0.3)
		for j in parts:
			var f := float(j+1) / parts
			var spot := p.lerp(q, f) + Vector2(_range(-6.0,6.0), sway * sin(PI * f))
			_stroke(last, spot, 3.8 - 2.5*f, 3.0 - 2.4*f, BARK)
			last = spot
			var dir := (q - p).normalized().rotated(sign_x * (1.0 if j%2 else -1.0) * _range(0.43, 1.58))
			var extent := _range(66.0, 128.0) * lerpf(0.72, 1.1, sin(f*PI))
			_twig(spot, dir, extent, tone)
