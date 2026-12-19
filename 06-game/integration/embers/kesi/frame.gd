extends RefCounted
## Replaceable wooden structure. The centre of the front working edge is
## always at (0, BED, FELL). No part of the case logic depends on its mesh.
const Fittings=preload("res://integration/embers/craft/fittings.gd")
const Stock = preload("res://integration/embers/kesi/joinery.gd")
const BED := .872
const FELL := .122
const FRONT := .606
const REAR := -.633
const HALF := .354
const RISE := .087
const BEAM := .056
const REED := -.303
var grain := Stock.new()
var metal := Stock.new()
var rope := Stock.new()
var tackles := Stock.new()
var spindle: Node3D
var far_lintels: MeshInstance3D

func build(parent: Node3D) -> void:
	var wood:=Fittings.make(Fittings.LOOM)
	parent.add_child(wood)
	spindle=wood.get_node("Takeup")
	var rear:=Vector3(0,BED-BEAM,REAR)
	rope.rod(rear-Stock.ACROSS*HALF,rear+Stock.ACROSS*HALF,BEAM,BEAM,Stock.SILK,48)
	for side in [-1.,1.]:
		rope.cord([Vector3(.406*side,1.458,-.378),Vector3(.406*side,1.175,-.39)],.0027,Stock.BRAID,7)
	_reed()
	_tray()
	_floor_shadow(parent)
	grain.attach(parent,"ElmMortises",Stock.coat())
	metal.attach(parent,"PinsAndSockets",Stock.coat(Stock.Coat.BRASS))
	rope.attach(parent,"Windings",Stock.coat(Stock.Coat.TWINE))
	far_lintels = tackles.attach(parent,"WarpHarness",Stock.coat(Stock.Coat.TWINE))
	far_lintels.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _tray() -> void:
	# The beater rests on a mortised shelf. A fire can eat the entire
	# right selvedge and the tool will still have physical support.
	const X := .417
	const HEIGHT := BED-.012
	for z in [.301,.509]:
		grain.stave(Vector3(.465,.84,z),Vector3(.04,.174,.032),Stock.WOOD,Stock.ACROSS,.003)
		metal.peg(Vector3(.517,.862,z),Vector3.UP,.0055,Stock.BRONZE)
	grain.stave(Vector3(X,HEIGHT,.405),Vector3(.109,.277,.023),Stock.ELM,Stock.ALONG,.0032)
	for i in [-1.,1.]:
		var x: float = X+i*.05
		var z: float = .405+i*.134
		grain.stave(Vector3(x,BED+.002,.405),Vector3(.009,.277,.012),Stock.PEAR,Stock.ALONG,.0012)
		grain.stave(Vector3(X,BED+.002,z),Vector3(.009,.091,.012),Stock.PEAR,Stock.ACROSS,.0012)
		for step in [.283,.527]:
			metal.peg(Vector3(x,BED+.0081,step),Vector3.UP,.00264,Stock.BRONZE)

func _floor_shadow(parent: Node3D) -> void:
	for side in [-1.,1.]:
		for z in [FRONT,REAR]:
			Stock.shadow(parent,Vector3(.514*side,.003,z),Vector2(.31,.23))
	Stock.shadow(parent,Vector3(0,.002,0),Vector2(1.646,1.98))

func _reed() -> void:
	for j in 2:
		var z := REED+.026-j*.113
		var y := 1.208-j*.033
		for h in [y,.742-j*.027]:
			if j==0 and h==y: continue
			grain.rod(Vector3(-.475,h,z),Vector3(.475,h,z),.014,.014,Stock.PEAR,24)
			for side in [-1.,1.]:
				rope.binding(Vector3(side*(.342+j*.064),h,z),Stock.ACROSS,.015,.0035,6,Stock.BRAID)
		for i in 137:
			var u := HALF*((i*2.+j)/137.-1.)
			var slit := BED+RISE*(1.-j*1.74)
			var dye := Stock.SILK.darkened(.206+.114*sin(i*.142))
			tackles.cord([Vector3(u,y-.003,z-.009),Vector3(u-.0014,slit+.015,z),Vector3(u-.0016,slit-.004,z+.002),Vector3(u,.746-j*.027,z)],.00073,dye,4)
			tackles.cord([Vector3(u+.0016,slit+.015,z),Vector3(u+.0015,slit-.015,z)],.00073,dye,4)
	for h in [.737]:
		grain.stave(Vector3(0,h,-.206),Vector3(.014,.92,.021),Stock.PEAR,Stock.ACROSS,.0018)
		for side in [-1.,1.]:
			rope.binding(Vector3(.425*side,h,-.206),Stock.ACROSS,.0116,.003,7,Stock.BRAID)
	for side in [-1.,1.]:
		grain.stave(Vector3(.409*side,.875,-.206),Vector3(.016,.298,.015),Stock.ELM)
	for i in 183:
		var x := .39-i*.78/182.
		tackles.rod(Vector3(x,.741,-.206),Vector3(x,1.011,-.206),.00077,.00077,Stock.BRAID,4,false)
