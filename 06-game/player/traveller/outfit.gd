extends "res://player/traveller/loom.gd"

const R = preload("res://player/traveller/rig.gd")
const INK := Color("1d2b37")
const CHARCOAL := Color("131d27")
const JADE := Color("243c47")
const PEACOCK := Color("254957")
const GOLD := Color("ddad5b")
const BRASS := Color("a16d33")
const RED := Color("aa281c")
const WINE := Color("711d1c")
const HIDE := Color("53362d")
const BOOT := Color("342727")
const LINEN := Color("c2b38e")
const HAIR := Color("201b22")
const SKIN_TONE := Color("c88968")

func make() -> ArrayMesh:
	for side in [-1,1]:
		_leg(side)
		_sleeve(side)
	_tunic()
	_belt()
	_head()
	_hat()
	_mantle()
	_scarf()
	return finish_mesh()

func _leg(s: int) -> void:
	var thigh := R.THIGH_L if s < 0 else R.THIGH_R
	var axis := Vector3(s*0.096,0,0)
	loft(thigh,axis,[
		[0.383,0.049,0.052,0,1],[0.405,0.051,0.054,0,1],
		[0.44,0.068,0.073,0.003,0.93],[0.463,0.075,0.072,0,0.82],
		[0.50,0.075,0.084,0,0.60],[0.552,0.076,0.086,0,0.22],
		[0.576,0.086,0.092],[0.68,0.086,0.094],[0.85,0.087,0.096],
		[0.947,0.078,0.093]
	], INK,CLOTH,24,0.080,thigh+1)
	loft(thigh+1,axis,[
		[0.049,0.044,0.044],[0.084,0.053,0.053],[0.119,0.050,0.052],
		[0.15,0.048,0.050],[0.245,0.056,0.061,0.012],
		[0.317,0.061,0.065,0.009],[0.386,0.062,0.063],[0.412,0.063,0.066]
	],BOOT,LEATHER,20,0.033)
	loft(thigh+1,axis,[[0.384,0.066,0.070],[0.416,0.069,0.074],[0.432,0.078,0.083]],HIDE,LEATHER)
	var bands := [
		[0.17,0.053,0.055,0.003],[0.231,0.059,0.064,0.011],
		[0.292,0.064,0.068,0.010],[0.353,0.066,0.069,0.005]
	]
	for band in bands:
		var h: float = band[0]
		var x: float = band[1]
		var z: float = band[2]
		var center: float = band[3]
		loft(thigh+1,axis,[
			[h,x-0.005,z-0.005,center],[h+0.002,x,z,center],
			[h+0.014,x,z,center],[h+0.016,x-0.005,z-0.005,center]
		], INK,CLOTH,20,0.024)
		bead(thigh+1,axis+Vector3(s*x,h+0.008,center),Vector3(0.003,0.004,0.008),BRASS,METAL,6)
	loft(thigh+2,axis,[
		[0.008,0.052,0.130,-0.052],[0.035,0.056,0.134,-0.052],
		[0.068,0.056,0.128,-0.052],[0.085,0.054,0.105,-0.026],
		[0.118,0.050,0.067,-0.008],[0.135,0.048,0.051]
	], BOOT,LEATHER)
	loft(thigh+2,axis,[
		[0.0,0,0,-0.052],[0.0,0.055,0.128,-0.052],
		[0.015,0.058,0.135,-0.052],[0.025,0.056,0.135,-0.052]
	], CHARCOAL,LEATHER)
	loft(thigh+2,axis,[[0.024,0.057,0.136,-0.052],[0.031,0.057,0.136,-0.052]],BRASS,LEATHER)

func _sleeve(s: int) -> void:
	var arm := R.ARM_L if s < 0 else R.ARM_R
	var axis := Vector3(0.206*s,0,0)
	loft(arm,axis,[
		[0.979,0.042,0.046,0,1],[1.014,0.052,0.054,0,1],
		[1.036,0.069,0.072,0.004,0.97],[1.068,0.081,0.085,0.012,0.74],
		[1.087,0.075,0.074,0.008,0.60],[1.107,0.079,0.085,0.009,0.42],
		[1.138,0.071,0.077,0.01,0.16],[1.164,0.084,0.085,0.008],
		[1.191,0.078,0.078],[1.317,0.079,0.088],[1.389,0.079,0.086],
		[1.426,0.064,0.080],[1.449,0.046,0.056],[1.460,0,0]
	],JADE,CLOTH,24,0.087,arm+1)
	loft(arm+1,axis,[
		[0.83,0.034,0.032],[0.862,0.042,0.039],[0.899,0.041,0.041],
		[0.979,0.053,0.054],[1.017,0.070,0.074],[1.045,0.080,0.086]
	],BOOT,LEATHER)
	for h in [0.84,0.895,0.961,1.009]:
		var r: float = 0.043+pow((h-0.84)*0.83,2)*1.5
		loft(arm+1,axis,[[h,r,r+0.002],[h+0.012,r+0.002,r+0.003]],BRASS if h==0.84 else HIDE,LEATHER)
	loft(arm+2,axis,[
		[0.755,0.020,0.030],[0.775,0.024,0.045],[0.798,0.024,0.048],
		[0.817,0.023,0.043],[0.847,0.025,0.030],[0.87,0.025,0.026]
	],BOOT,LEATHER,14)
	for j in 4:
		var finger := axis+Vector3(0,0.767+0.008*maxi(j-1,0),0.021*j-0.033)
		var bend := finger + Vector3(-0.012*s,-0.042,0.007)
		cord(arm+2,[finger+Vector3(s*0.009,0.019,0),finger,bend,bend+Vector3(-s*0.015,0.006,-0.003)],0.0108,BOOT,LEATHER,7)
		bead(arm+2,finger+Vector3(0.011*s,0.012,0),Vector3(0.009,0.012,0.009),BOOT,LEATHER,7)
	cord(arm+2,[axis+Vector3(0,0.813,-0.021),axis+Vector3(-0.020*s,0.785,-0.045),
			axis+Vector3(-0.027*s,0.763,-0.030)],0.017,HIDE,LEATHER,9)
	# Embroidered bands sit on the shoulder and rotate with the sleeve.
	var first := points.size()
	var bands := [[1.300,0.089,0.101],[1.315,0.092,0.104],[1.369,0.096,0.106],
			[1.414,0.093,0.105],[1.457,0.066,0.085],[1.468,0.045,0.063],[1.477,0.001,0.001]]
	for j in bands.size():
		var ring: Array = bands[j]
		for i in 29:
			var a := i*TAU/28.0
			var h: float = ring[0]-s*cos(a)*0.033*(1.0-j/6.0)
			var p := axis+Vector3(cos(a)*ring[1],h,sin(a)*ring[2])
			var print_x := clampf((float(ring[0])-1.30)*1420,0.0,109.0)+637.0
			stitch(p,INK,CLOTH,Vector2(a*0.103,h),arm,0,0.0,Vector2(print_x,766.0*i/28.0))
	seams(first,29,bands.size())

const BODY := [
	[0.967,0.141,0.086,0.0,0.0],[1.00,0.135,0.094,0.0,0.0],[1.080,0.143,0.111,0.0,0.0],
	[1.111,0.161,0.124,0.0,0.0],[1.133,0.155,0.116,0.0,0.0],[1.181,0.159,0.116,0.0,0.13],
	[1.251,0.174,0.127,-0.003,0.34],[1.320,0.188,0.133,-0.005,0.70],
	[1.406,0.217,0.119,0.0,1.0],[1.445,0.188,0.103,0.0,1.0],
	[1.484,0.098,0.076,0.0,1.0],[1.508,0.070,0.065,0.0,1.0]
]

func _tunic() -> void:
	loft(R.SPINE,Vector3.ZERO,BODY,PEACOCK,CLOTH,36,0.048,R.CHEST)
	# A split riding coat. Each side follows its thigh below the belt.
	for s in [-1,1]:
		var thigh := R.THIGH_L if s < 0 else R.THIGH_R
		var first := points.size()
		for j in 13:
			var u := j/12.0
			for i in 29:
				var f := i/28.0
				var a := PI*(f-0.5) + 0.100*u*cos(PI*f)
				var fold := u*(0.011*cos(a*9.0+u)+0.006*sin(a*20-u*2))
				var x: float = s*((0.160+0.098*u+fold)*cos(a) - 0.008*(1.0-u))
				var z := (0.121+0.089*u+fold)*sin(a)
				var h := 1.035-u*(0.366+0.132*f+0.031*sin(a*3))
				var cloth := INK if j>9 or i<2 else JADE
				stitch(Vector3(x,h,z),cloth,CLOTH,Vector2(0.6*f,h),R.HIPS,thigh,smoothstep(0.11,0.46,u),Vector2(22+f*468,452+u*302))
		seams(first,29,13,false,s>0)
	_lapels()

func _lapels() -> void:
	# Match the depth and bone weights of the coat under each ribbon.
	for lapel in 2:
		var start := points.size()
		for j in 29:
			var t := j/28.0
			var h := 1.477-t*(0.405 if lapel==0 else 0.206)
			var x := -0.098+0.203*t if lapel==0 else 0.097-0.090*t
			var row := 1
			while BODY[row][0]<h:
				row+=1
			var a: Array = BODY[row-1]
			var b: Array = BODY[row]
			var f := inverse_lerp(a[0],b[0],h)
			var rx := lerpf(a[1],b[1],f)
			var rz := lerpf(a[2],b[2],f)
			var off := lerpf(a[3],b[3],f)
			var blend := lerpf(a[4],b[4],f)
			for i in 9:
				var p := x+(i/8.0-0.5)*0.052
				var z := off-rz*sqrt(maxf(0.0,1.0-p*p/(rx*rx)))-0.014
				var hue := LINEN if i==1 else (BRASS if i==7 else INK)
				stitch(Vector3(p,h,z+lapel*0.004),hue,CLOTH,Vector2(p,h),R.SPINE,R.CHEST,blend)
		seams(start,9,29,false,true)
	var clasp := Vector3(0.130,1.385,-0.107)
	bead(R.CHEST,clasp,Vector3(0.020,0.020,0.012),BRASS)
	bead(R.CHEST,clasp-Vector3(0.0,0.0,0.010),Vector3(0.013,0.013,0.009),GOLD)
	cord(R.CHEST,[clasp,Vector3(0.145,1.343,-0.096),Vector3(0.159,1.369,-0.088),
			Vector3(0.165,1.406,-0.078)],0.004,BRASS,METAL)

func _belt() -> void:
	loft(R.HIPS,Vector3.ZERO,[
		[0.953,0.196,0.155],[0.969,0.189,0.151],[1.001,0.163,0.126],[1.039,0.161,0.129],[1.071,0.168,0.134],
		[1.082,0.164,0.132],[1.094,0.164,0.123]
	],WINE,CLOTH,32,0.015)
	loft(R.HIPS,Vector3.ZERO,[[0.979,0.187,0.153],[1.053,0.174,0.142]],HIDE,LEATHER,32)
	for h in [0.982,1.047]:
		var r: float = 0.188 if h<1 else 0.177
		loft(R.HIPS,Vector3.ZERO,[[h,r,r-0.031],[h+0.005,r,r-0.031]],BRASS,METAL,32)
	for i in 16:
		var a := i*TAU/16
		bead(R.HIPS,Vector3(0.179*cos(a),1.018,0.146*sin(a)),Vector3.ONE*0.007,BRASS,METAL,8)
	bead(R.HIPS,Vector3(0,1.018,-0.146),Vector3(0.047,0.042,0.014),GOLD)
	bead(R.HIPS,Vector3(0,1.018,-0.158),Vector3(0.029,0.026,0.011),PEACOCK)
	bead(R.HIPS,Vector3(0,1.018,-0.167),Vector3(0.012,0.011,0.006),BRASS)
	var pouch := Vector3(0.153,0,-0.083)
	loft(R.HIPS,pouch,[[0.83,0.02,0.02],[0.85,0.048,0.058],[0.92,0.052,0.074],
		[0.965,0.045,0.065],[0.979,0.027,0.04],[1.014,0.014,0.02]],HIDE,LEATHER)
	loft(R.HIPS,pouch,[[0.903,0.054,0.075],[0.959,0.05,0.068]],BOOT,LEATHER)
	bead(R.HIPS,pouch+Vector3(0.052,0.915,0),Vector3.ONE*0.013,GOLD)

func _head() -> void:
	loft(R.HEAD,Vector3.ZERO,[
		[1.458,0.065,0.064],[1.53,0.069,0.080,-0.018],
		[1.582,0.079,0.091,-0.019],[1.624,0.083,0.096,-0.012],
		[1.662,0.084,0.098,-0.014],[1.709,0.067,0.081],
		[1.739,0.038,0.054],[1.75,0,0]
	],SKIN_TONE,SKIN)
	loft(R.HEAD,Vector3.ZERO,[[1.478,0.057,0.067,0.037],[1.558,0.083,0.079,0.031],
		[1.622,0.093,0.084,0.024],[1.670,0.090,0.105,0.004],
		[1.712,0.072,0.100],[1.748,0.031,0.076],[1.758,0,0]],HAIR,LEATHER,32,0.035)
	loft(R.HEAD,Vector3.ZERO,[[1.468,0.068,0.085,-0.015],[1.500,0.073,0.090,-0.024],
		[1.545,0.081,0.103,-0.023],[1.561,0.081,0.103,-0.023],
		[1.578,0.083,0.101,-0.020]],CHARCOAL,CLOTH,24,0.041)
	for s in [-1,1]:
		var eye := Vector3(s*0.033,1.604,-0.102)
		bead(R.HEAD,eye,Vector3(0.016,0.004,0.004),Color("a78166"),SKIN)
		bead(R.HEAD,eye+Vector3(0.0,0.0,-0.003),Vector3(0.005,0.0045,0.003),Color("402623"),SKIN)
		cord(R.HEAD,[eye+Vector3(-0.016*s,0.0,-0.005),eye+Vector3(0.0,0.004,-0.006),
				eye+Vector3(0.019*s,0.007,0.003)],0.002,HAIR)
		cord(R.HEAD,[eye+Vector3(-0.014*s,-0.002,-0.005),eye+Vector3(0.0,-0.005,-0.002),
				eye+Vector3(0.016*s,0.002,0.004)],0.0015,HIDE)
		bead(R.HEAD,eye+Vector3(-0.001,0.001,-0.0065),Vector3.ONE*0.001,LINEN,SKIN,6)
		cord(R.HEAD,[Vector3(0.124*s,1.725,0.024),Vector3(0.103*s,1.608,-0.024),
				Vector3(0.080*s,1.532,-0.079),Vector3(0.046*s,1.508,-0.106)],0.0038,HIDE,LEATHER)
		bead(R.HEAD,Vector3(0.103*s,1.608,-0.024),Vector3.ONE*0.0075,BRASS)
		cord(R.HEAD,[Vector3(0.013*s,1.615,-0.107),Vector3(0.047*s,1.623,-0.096),
			Vector3(0.067*s,1.621,-0.076)],0.0034,HAIR)
		cord(R.HEAD,[Vector3(0.070*s,1.642,-0.068),Vector3(0.079*s,1.585,-0.056),
			Vector3(0.073*s,1.495,-0.060)],0.008,HAIR)
	bead(R.HEAD,Vector3(0,1.559,0.113),Vector3(0.063,0.054,0.059),HAIR,LEATHER)
	loft(R.HEAD,Vector3.ZERO,[[1.469,0.011,0.013,0.143],[1.514,0.031,0.033,0.148],
		[1.582,0.029,0.030,0.115]],HAIR,LEATHER,16,0.060)

	for i in 11:
		var x := (i-5)*0.010
		var z := sqrt(0.065*0.065-x*x)
		var color := Color("3b2e2a").darkened(0.24*sin(i*2.6))
		cord(R.HEAD,[Vector3(x,1.656,0.087), Vector3(x,1.586,0.096+z),
			Vector3(x*0.94,1.562,0.111+z),Vector3(x*0.74,1.529,0.108+z),
			Vector3(x*0.44,1.491,0.145)],0.007,color,LEATHER)
	loft(R.HEAD,Vector3.ZERO,[[1.505,0.042,0.039,0.139],[1.519,0.044,0.043,0.140]],WINE)
	loft(R.HEAD,Vector3.ZERO,[[1.512,0.045,0.043,0.139],[1.516,0.045,0.044,0.140]],BRASS,METAL)

func _brim(t: float, radius: float) -> Vector3:
	var a := t*TAU
	var h := 1.839 - 0.741*radius+0.402*radius*radius
	return Vector3(cos(a)*radius,h+(0.08*sin(a)+0.014*sin(3*a)-0.030*cos(a))*radius,
		sin(a)*radius+0.005)

func _hat() -> void:
	var first := points.size()
	for j in 11:
		var r := 0.019+0.036*j
		for i in 97:
			var t := i/96.0
			var p := _brim(t,r)
			var color := Color("a27949").darkened(0.10+0.064*cos(i*PI)+0.037*sin(13*i+j))
			stitch(p,color,STRAW,Vector2(t,r),R.HEAD)
	seams(first,97,11,true,true)
	for spec in [[0.083,0.005,BOOT],[0.098,0.003,RED],[0.296,0.0025,BRASS],
			[0.345,0.0025,BOOT],[0.356,0.005,WINE],[0.379,0.008,BOOT]]:
		var ring := []
		for i in 97:
			ring.append(_brim(i/96.0,spec[0]))
		cord(R.HEAD,ring,spec[1],spec[2],LEATHER)
	for i in 36:
		var path := []
		for j in 5:
			path.append(_brim(i/36.0,0.042+0.084*j))
		cord(R.HEAD,path,0.0017,Color("745029"),LEATHER,5)
	loft(R.HEAD,Vector3.ZERO,[[1.805,0.049,0.049],[1.839,0.030,0.030],[1.846,0,0]],WINE)
	bead(R.HEAD,Vector3(0,1.844,0),Vector3(0.021,0.012,0.021),BRASS)

func _cape_point(x: float, t: float) -> Vector3:
	var breadth := 0.153+0.143*t + 0.012*sin(t*8)
	var h := 1.446-0.836*t-0.052*x*x + t*t*(0.062*x+0.050*sin(4*x+0.80))
	var fold := (0.012+0.017*t)*(cos(16*x+t*2)+0.5*sin(27*x-t*3))
	var z := 0.143+0.161*t*t-0.073*x*x+fold-0.060*exp(-t*24.0)
	return Vector3(x*breadth,h,z)

func _mantle() -> void:
	var first := points.size()
	for j in 31:
		var t := j/30.0
		for i in 41:
			var x := (i-20)/20.0
			var p := _cape_point(x,t)
			var dye := INK.lerp(PEACOCK,0.77-0.62*t+0.23*sin(16*x+t*2))
			if i==0 or i==40 or j>27:
				dye = INK
			if t < 0.3:
				stitch(p,dye,CLOTH,Vector2(10+p.x,p.y),R.CHEST,R.MANTLE,smoothstep(0.07,0.28,t),Vector2(256+x*254,766*t))
			else:
				stitch(p,dye,CLOTH,Vector2(10+p.x,p.y),R.MANTLE,R.TAIL,smoothstep(0.32,0.80,t),Vector2(256+x*254,766*t))
	seams(first,41,31,false)
	# Short yoke over the cape. Its lower edge lifts clear when bending forward.
	var start := points.size()
	for j in 11:
		var u := j/10.0
		for i in 33:
			var f := i/32.0
			var a := (f-0.5)*PI
			var x := (0.207-0.030*u)*sin(a)
			var h := 1.452-u*(0.126+0.029*cos(a))+0.014*(1.0-u)*cos(a)
			var z := (0.144+0.070*u)*cos(a)
			var p := Vector3(x,h,z)
			var blend := 0.45*smoothstep(0.46,1.0,u)
			stitch(p,INK,CLOTH,Vector2(f*0.57,h),R.CHEST,R.MANTLE,blend,Vector2(634+126*u,766*f))
	seams(start,33,11,false)

func _scarf() -> void:
	loft(R.CHEST,Vector3.ZERO,[
		[1.417,0.142,0.144,0.002],[1.436,0.153,0.152],
		[1.450,0.142,0.144],[1.468,0.149,0.148],
		[1.495,0.134,0.130],[1.508,0.116,0.116],[1.527,0.101,0.107],
		[1.536,0.075,0.078]
	],RED,CLOTH,40,0.048)
	for j in 3:
		var path := []
		for i in 47:
			var a := 0.15*j+i*TAU/46.0
			var r := 0.149-j*0.011
			path.append(Vector3(cos(a)*r,1.444+0.028*j+0.018*sin(2*a+j),sin(a)*r))
		cord(R.CHEST,path,0.010,Color("98291b") if j==1 else Color("be3b25"))
	bead(R.CHEST,R.REST[R.STREAMER],Vector3(0.061,0.052,0.046),WINE,CLOTH)
	for tail in 2:
		var first := points.size()
		for j in 27:
			var t := j/26.0
			for i in 7:
				var a := (i-3)/3.0
				var x := -0.080-0.115*(1.0-exp(-3.8*t))-tail*0.076*t+0.016*sin(9*t)
				var h := 1.463-(0.724-0.184*tail)*t+0.027*sin(a*2.1)*t*t
				var z := 0.173+0.143*t+0.022*sin(9*t)+0.037*sin(minf(t*11,PI))
				var split := smoothstep(0.0,0.12,t)
				var p := Vector3(x+0.037*a,h,z+0.011*sin(a*4+t*10)+tail*0.023*split)
				p = R.REST[R.STREAMER].lerp(p,0.36+0.64*split)
				var dye := WINE if tail==1 else RED
				if i==0 or i==6 or j==24: dye = Color("c54723")
				if t<0.40:
					stitch(p,dye,CLOTH,Vector2(12+x,h),R.STREAMER,R.KNOT,smoothstep(0.16,0.40,t),Vector2(572+48*a,766*t))
				else:
					stitch(p,dye,CLOTH,Vector2(12+x,h),R.KNOT,R.TIP,smoothstep(0.55,0.85,t),Vector2(572+48*a,766*t))
		seams(first,7,27,false)
