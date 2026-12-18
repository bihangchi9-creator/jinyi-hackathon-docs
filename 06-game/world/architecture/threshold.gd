extends StaticBody3D
## Imagined stone threshold on the overgrown return path. No historical inscription.
const F = preload("res://world/architecture/fabric.gd")
const ASH := Color("948c79")
const SHADE := Color("5c6259")
const LICHEN := Color("777562")
const PALE := Color("b5ae97")
const HEAVY := Color("635d50")

func _ready() -> void:
	var g := F.new(self)
	for side in [-1.,1.]:
		var x: float = side*3.38
		g.box(F.STONE,Vector3(x,2.33,0),Vector3(.614,6.04,.66),ASH)
		g.solid(Vector3(x,2.53,0),Vector3(.634,5.85,.685))
		g.solid(Vector3(x,.46,0),Vector3(1.15,1.47,2.07))
		for band in [Vector3(.01,.61,1.27),Vector3(.36,.133,1.14),Vector3(.511,.19,.93),Vector3(.681,.156,1.014),Vector3(.811,.11,.914),
				Vector3(3.71,.124,.762),Vector3(4.23,.182,.849),Vector3(5.48,.15,.922)]:
			var depth: float = band.z*(1.81 if band.x<.9 else 1.3)
			g.box(F.STONE,Vector3(x,band.x,0),Vector3(band.z,band.y,depth),F.GREY if band.y<=.15 else ASH)
		for s in [-1.,1.]:
			var a := Vector3(x,.854,.60*s)
			g.box(F.STONE,a+Vector3.UP*.126,Vector3(.70,.29,.64),LICHEN)
			g.beam(F.STONE,a+Vector3.UP*.20,a+Vector3(0,.92,-.38*s),.54,.32,ASH)
			g.box(F.STONE,Vector3(x,2.71,s*.341),Vector3(.394,1.69,.047),SHADE)
			g.box(F.STONE,Vector3(x,2.71,s*.362),Vector3(.342,1.638,.026),ASH)
			for j in 3:
				_flower(g,Vector3(x,2.23+j*.49,s*.386),.16,s)
		for j in 5:
			var span := .9-.12*j
			g.box(F.STONE,Vector3(x-side*span*.50,3.644-.133*j,0),Vector3(span,.143,.41),ASH)
			g.rod(F.STONE,Vector3(x-side*span,3.64-.133*j,-.211),Vector3(x-side*span,3.64-.133*j,.211),.075,.075,PALE,9)
		g.box(F.STONE,Vector3(x,5.934,0),Vector3(.54,.855,.54),ASH)
		g.band(F.STONE,Vector3(x,6.22,0),PackedVector2Array([Vector2(.32,0),Vector2(.356,.08),
			Vector2(.293,.177),Vector2(.211,.19),Vector2(.235,.32),Vector2(.166,.477),Vector2(.0,.656)]),PALE,12)
	for band in [Vector3(3.98,.398,8.49),Vector3(4.21,.12,8.78),
			Vector3(4.979,.291,8.87),Vector3(5.18,.176,9.17)]:
		g.box(F.STONE,Vector3(0,band.x,0),Vector3(band.z,band.y,.68),ASH)
	g.solid(Vector3(0,4.489,0),Vector3(8.5,1.412,.795))
	var diamond := Basis(Vector3.BACK,PI*.25)
	for j in range(-6,7):
		var x := j*.476
		if abs(j)<=1: continue
		g.box(F.STONE,Vector3(x,4.54,0),Vector3(.397,.397,.36),SHADE,diamond)
		g.box(F.STONE,Vector3(x,4.54,0),Vector3(.312,.312,.422),ASH,diamond)
		g.box(F.STONE,Vector3(x,4.54,0),Vector3(.137,.137,.446),PALE,diamond)
	g.box(F.STONE,Vector3(0,4.479,0),Vector3(1.28,1.016,.775),SHADE)
	for s in [-1.,1.]:
		_flower(g,Vector3(0,4.479,.412*s),.338,s)
		g.box(F.STONE,Vector3(0,5.256,.46*s),Vector3(9.49,.173,.934),LICHEN,Basis(Vector3.RIGHT,.186*s))
		for j in 45:
			var x := (j-22.)*.208
			var a := Vector3(x,5.44,0.)
			var b := Vector3(x,5.234,.964*s)
			g.rod(F.STONE,a,b,.097,.105,HEAVY if j%3==1 else LICHEN,8)
			g.rod(F.STONE,b,b+Vector3.BACK*.042*s,.112,.108,ASH,10,true)
			g.rod(F.STONE,b,b+Vector3.BACK*.062*s,.07,.07,SHADE,10,true)
	g.rod(F.STONE,Vector3(-4.75,5.55,0),Vector3(4.75,5.55,0),.172,.172,SHADE,10)
	g.flush()

func _flower(g: F,p: Vector3,size: float,s: float) -> void:
	g.rod(F.STONE,p,p+Vector3.BACK*.035*s,size,size*.943,LICHEN,20,true)
	var q := p+Vector3.BACK*.059*s
	for j in 8:
		var radius := Vector3.RIGHT.rotated(Vector3.BACK,TAU*j/8.)
		var end := q+radius*.72*size
		g.rod(F.STONE,q,end,.146*size,.201*size,PALE,8,true)
	g.rod(F.STONE,q,q+Vector3.BACK*.037*s,.21*size,.16*size,ASH,12,true)
