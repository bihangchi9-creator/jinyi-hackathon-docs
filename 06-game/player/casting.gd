extends RefCounted
## Small bronze chime. The two cast walls turn under the rim and meet along
## an actual fracture. Both fractured faces have their own aged bronze.
const K = preload("res://world/architecture/study.gd")
const BRONZE := Color("98683b")
const WARM := Color("b88347")
const DARK := Color("4a301e")
const PATINA := Color("4c5644")
const STEPS := 104
const PROFILE := [
	# height from the bail, outer radius, crack centre, edge burnish
	[61.2,24.7,.081,.66],[60.8,25.39,.08,.81],[60.27,25.63,.078,.96],
	[59.45,25.44,.070,.82],[58.91,25.09,.065,.43],[58.72,24.67,.061,.12],
	[57.57,24.19,.049,.33],[56.41,23.73,.025,.35],[55.1,23.26,.022,.38],
	[54.89,23.69,.019,.68],[54.22,23.43,.012,.88],[53.91,22.81,.008,.16],
	[52.93,22.44,-.031,.24],[51.11,21.81,-.084,.25],[49.46,21.28,-.133,.25],
	[48.74,21.12,-.157,.25],[48.24,21.,-.129,.22],[46.0,20.53,-.072,.27],
	[44.09,20.1,-.028,.27],[42.01,19.71,-.011,.31],[40.7,19.48,-.052,.36],
	[39.6,19.23,-.093,.34],[36.1,18.56,-.156,.27],[33.29,18.11,-.173,.29],
	[30.1,17.43,-.211,.33],[29.4,17.4,-.222,.32],[29.,17.95,-.233,.67],
	[27.91,17.71,-.236,.68],[27.4,17.07,-.24,.28],[26.1,16.84,-.24,.25],
	[24.86,16.77,-.24,.33],[23.5,16.6,-.24,.49],[21.7,16.05,-.24,.39],
	[19.14,15.05,-.24,.22],[17.24,13.09,-.24,.21],[15.12,9.58,-.24,.22],
	[14.57,7.01,-.24,.82],[13.11,6.4,-.24,.76],[12.76,.01,-.24,.25]]

static func material() -> ShaderMaterial:
	var bronze := ShaderMaterial.new()
	bronze.shader = preload("res://player/bell.gdshader")
	return bronze

static func _radius(j: int,cavity: bool) -> float:
	var data: Array = PROFILE[j]
	return maxf(.00001,(data[1]-(2.06 if cavity else 0.))*.001)

static func _point(j: int,i: int,cavity: bool) -> Vector3:
	var row: Array = PROFILE[j]
	var h: float = row[0]
	var angle: float = row[2]+.163
	var opening := pow(smoothstep(30.7,61.2,h),.79)*(.045 if not cavity else .032)
	var a := angle+opening+(TAU-2.*opening)*(float(i)/STEPS)
	var depth := .00161*smoothstep(23.,13.,h) if cavity else 0.
	var y := -h*.001-depth
	var r := _radius(j,cavity)
	# Fine cast fluting underneath the crown, worn away below the neck.
	if not cavity:
		r += .00061*sin(a*12.)*smoothstep(15.,20.,h)*(1.-smoothstep(22.,25.,h))
	return Vector3(sin(a)*r,y,cos(a)*r)

static func shell(k: K,cavity: bool) -> void:
	for j in PROFILE.size():
		var row: Array = PROFILE[j]
		for i in STEPS+1:
			var p := _point(j,i,cavity)
			var along := _point(mini(j+1,PROFILE.size()-1),i,cavity)-_point(maxi(0,j-1),i,cavity)
			var around := _point(j,mini(i+1,STEPS),cavity)-_point(j,maxi(0,i-1),cavity)
			var normal := around.cross(along).normalized()
			var lip := i==0 or i==STEPS
			var tint := Color("493421").darkened(.34*smoothstep(-.061,-.017,p.y)) if cavity else BRONZE.lerp(WARM,row[3])
			if lip and row[0]>33.:
				tint = tint.darkened(.136 if i==STEPS else .267)
			tint.a = .046 if cavity else row[3]
			var idx := k.verts.size()
			k.point(p,normal*(-1. if cavity else 1.),tint,Vector2(float(i)/STEPS,row[0]*.001))
			if i and j:
				if cavity:
					k.indices(idx-STEPS-2,idx-1,idx,idx-STEPS-1)
				else:
					k.indices(idx-STEPS-2,idx-STEPS-1,idx,idx-1)

static func make(parent: Node3D,mat: ShaderMaterial) -> void:
	var k := K.new()
	shell(k,false)
	shell(k,true)
	for i in STEPS:
		k.quad(_point(0,i,true),_point(0,i+1,true),_point(0,i+1,false),_point(0,i,false),WARM)
	for i in [0,STEPS]:
		for j in 26:
			k.quad(_point(j,i,true),_point(j,i,false),_point(j+1,i,false),_point(j+1,i,true),DARK)
	k.ring(Vector3(0,-.006,0),.0083,.00216,WARM,Basis.IDENTITY,36)
	k.ring(Vector3(0,-.009,0),.0044,.00183,BRONZE,Basis(Vector3.UP,PI*.5),21)
	for j in 11:
		var a := TAU*(j+.5)/11.
		var n := Vector3(sin(a),0,cos(a))
		k.oval(n*.017+Vector3.DOWN*.026,Vector3(.00146,.00128,.00131),WARM,Basis.IDENTITY,9)
	k.attach(parent,"SplitBronze",mat)

static func clapper(parent: Node3D,mat: ShaderMaterial) -> void:
	var part := K.new()
	part.rod(Vector3.UP*.009,Vector3.DOWN*.033,.0016,.00193,DARK,16)
	part.oval(Vector3.DOWN*.034,Vector3(.0045,.0068,.0045),BRONZE)
	part.ring(Vector3.DOWN*.036,.00442,.00052,WARM,Basis(Vector3.RIGHT,PI*.5),21)
	part.attach(parent,"Tongue",mat)
