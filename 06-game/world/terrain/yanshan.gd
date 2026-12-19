extends Node3D
## Three continuous, irregular ranges. No photo backdrops or camera-facing scenery.
const MeshKit = preload("res://world/mesh_kit.gd")
const Palette = preload("res://world/materials/palette.gd")
const RANGES := [Vector3(202,58,109),Vector3(383,108,181),Vector3(809,218,383)]
const SECTORS := 12
const COLS := 102
const ROWS := 43
var rock := FastNoiseLite.new()
var crest := FastNoiseLite.new()
var ridge_mat: Material

func _ready() -> void:
	rock.seed = 197210
	rock.frequency = 0.0098
	rock.fractal_octaves = 5
	rock.fractal_gain = 0.56
	rock.noise_type = FastNoiseLite.TYPE_SIMPLEX
	crest.seed = 1824
	crest.frequency = 0.0081
	crest.fractal_octaves = 6
	crest.fractal_gain = 0.47
	crest.noise_type = FastNoiseLite.TYPE_PERLIN
	ridge_mat = Palette.surface(preload("res://world/terrain/ridge.gdshader"), {"strata":"aerial_rocks_02"})
	for layer in RANGES.size():
		for sector in SECTORS:
			_ridge(sector,layer)

func _profile(t: float, layer: int, axis: Vector2, crown: float) -> Vector3:
	var metrics: Vector3 = RANGES[layer]
	# Fold the rock beds obliquely to each ridge. The strata narrow into gullies as
	# they descend, but the crests on adjacent sectors meet at the exact same point.
	var line := axis*float(322+layer*107)
	var lateral := Vector2(-axis.y,axis.x)
	var fault := rock.get_noise_2d(line.x*.63-41.*layer,line.y*.65+21.*layer)
	var run := t+fault*.079
	var at := axis*(metrics.x+metrics.z*(run-1.))
	var basin := maxf(.0,1.-run)
	var face := (at/metrics.z)*176.+Vector2(82.,143.)*layer
	var spur := crest.get_noise_2dv(face*1.83+line*.17)
	var shear := sin(line.y*.04+line.x*.034)*.86
	var band := face+lateral*(basin*55.*shear + spur*14.)
	var fold := absf(rock.get_noise_2dv(band*1.84))
	var sub := absf(rock.get_noise_2dv(band*3.83+at*.29))
	var saddle := absf(run-1.+.035*spur)
	var chamber := pow(maxf(.0,1.-saddle*(1.0 if run<1. else 2.60)),.93)
	# Gullies are independent of the crest profile, breaking up long extrusion lines.
	var edge := smoothstep(.0,.33,saddle)
	var ravine := (.202*spur+.21*(.25-fold)+.084*(.24-sub))
	var h := (crown*(1.-.15*edge)+.128*edge+ravine*lerpf(.44,1.,edge))*chamber
	return Vector3(at.x,metrics.y*h-6.,at.y)

func _ridge(sector: int,layer: int) -> void:
	var grid := MeshKit.new()
	var points := PackedVector3Array()
	var tones := PackedColorArray()
	for col in range(COLS+1):
		var a := TAU*(sector*COLS+col)/float(COLS*SECTORS)
		var axis := Vector2(sin(a),-cos(a))
		var u := axis*178.0 + Vector2(640.0,0)*layer
		var crown := 0.96+0.61*crest.get_noise_2d(u.x,u.y)+0.043*rock.get_noise_2d(u.x,u.y)
		crown += 0.183*sin(5*a+1.9*layer)+0.093*sin(11*a-0.51*layer)
		if layer==1:
			crown += 0.125*exp(-pow((axis.x+0.054)*6.,2))
		for row in ROWS:
			var t := row/28.0
			var p := _profile(t,layer,axis,crown)
			points.append(p)
			tones.append(Color(layer*0.5,clampf(p.y/RANGES[layer].y,0.,1.),clampf(crown*0.66,0.,1.)))
	for col in range(COLS+1):
		for row in ROWS:
			var i := col*ROWS+row
			var a := points[i+ROWS*int(col<COLS)]-points[i-ROWS*int(col>0)]
			var b := points[i+int(row<ROWS-1)]-points[i-int(row>0)]
			var n := a.cross(b).normalized()
			grid.point(points[i],n,tones[i],Vector2.ZERO)
			if row<ROWS-1 and col<COLS:
				grid.indices(i,i+ROWS,i+ROWS+1,i+1)
	var m := grid.attach(self,"Fold",ridge_mat)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
