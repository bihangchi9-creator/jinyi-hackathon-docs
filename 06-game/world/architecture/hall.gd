extends StaticBody3D
## Five enclosed bays and a continuous gallery. The front of this local scene faces -Z.
const F = preload("res://world/architecture/fabric.gd")
const Roofs = preload("res://world/architecture/roofs.gd")
const Wood = preload("res://world/architecture/joinery.gd")

# Remains an ordinary opaque bay for the valley and the earlier scenes.
# Only the case replaces this one screen with its reversible paper.
var rear_screen: StaticBody3D

func _ready() -> void:
	var g := F.new(self)
	Roofs.hip(g,7.0,15.72,9.95,2.27,10.45,5.43)
	Roofs.hip(g,11.03,13.08,8.14,5.64,6.49)
	for side in 4:
		var along_x := side%2 == 0
		var step := 3.8 if along_x else 3.0
		var depth := 7.5 if along_x else 13.3
		var n := 7 if along_x else 5
		g.local(Vector3.ZERO,side*PI*.5)
		_gallery(g,step,depth,n)
		_joinery(g,step,4.5 if along_x else 9.5,n-2,side==0)
	g.local()
	g.block(F.LACQUER,Vector3(0,8.95,0),Vector3(21.0,2.15,11.04),F.DARK)
	g.block(F.POLYCHROME,Vector3(0,10.37,0),Vector3(23.53,.61,13.9),F.BLUE)
	g.solid(Vector3(0,7.18,0),Vector3(30.43,.77,19.45))
	_ceiling(g)
	g.flush()

func _gallery(g: F,step: float,depth: float,n: int) -> void:
	var length := step*n
	for i in n:
		var x := (float(i)-.5*n)*step
		Wood.post(g,Vector3(x,0,depth),5.42,.356)
		Wood.transom(g,Vector3(x+step*.5,5.20,depth),step,1.0)
		Wood.bracket(g,Vector3(x,5.53,depth),1.027)
		Wood.bracket(g,Vector3(x+step*.5,5.53,depth),.976)
	g.box(F.LACQUER,Vector3(0,6.55,depth+.84),Vector3(length+2.04,.31,.52),F.DARK)
	g.box(F.POLYCHROME,Vector3(0,6.49,depth-1.49),Vector3(length+.56,.26,3.14),F.BLUE)
	for i in n+1:
		var x := (float(i)-.5*n)*step
		g.box(F.LACQUER,Vector3(x,5.96,depth-1.5),Vector3(.37,.49,3.35),F.RED)
		g.box(F.POLYCHROME,Vector3(x,6.27,depth-1.50),Vector3(.44,.184,3.38),F.TEAL)

func _joinery(g: F,step: float,depth: float,n: int,rear: bool) -> void:
	var length := step*n
	for i in n:
		var x := (float(i)-.5*n)*step
		var centre := x+.5*step
		Wood.post(g,Vector3(x,0,depth),8.14,.405)
		Wood.transom(g,Vector3(centre,4.8,depth),step,1.32)
		Wood.transom(g,Vector3(centre,7.75,depth),step,1.05)
		g.box(F.LACQUER,Vector3(centre,5.87,depth),Vector3(step,1.51,.32),F.DARK)
		var opened := absf(centre)<.1 or (n==5 and absf(centre)<4.0)
		if rear and i==n-1:
			rear_screen = StaticBody3D.new()
			rear_screen.name="RearScreen"
			add_child(rear_screen)
			var screen := F.new(rear_screen)
			screen.solid(Vector3(centre,2.34,depth),Vector3(step,4.68,.33))
			_screen(screen,centre,depth,step-.68)
			screen.flush()
		elif not opened:
			g.solid(Vector3(centre,2.34,depth),Vector3(step,4.68,.33))
			_screen(g,centre,depth,step-.68)
		else:
			for s in [-1.0,1.0]:
				# Keep both sides of the freestanding ancestral table accessible.
				# The north centre leaves also fold out onto the gallery.
				var swing := 1. if n==5 and (not rear or absf(centre)<.1) else -1.
				var at := Vector3(centre+s*(.5*step-.45),2.22,depth+.436*swing)
				g.block(F.LACQUER,at,Vector3(.19,4.44,.972),F.RED)
				g.box(F.BRASS,at+Vector3(0,-.56,.51*swing),Vector3(.17,.406,.052),F.GOLD)
		Wood.bracket(g,Vector3(x,9.45,depth+.838),.997)
		Wood.bracket(g,Vector3(centre,9.45,depth+.838),.997)
	g.box(F.LACQUER,Vector3(0,10.533,depth+1.76),Vector3(length+3.71,.22,.47),F.RED)
	g.box(F.LACQUER,Vector3(0,9.13,depth+.90),Vector3(length+1.78,.59,.38),F.RED)

func _screen(g: F,x: float,z: float,width: float) -> void:
	g.box(F.LACQUER,Vector3(x,.65,z),Vector3(width,1.32,.266),F.RED)
	g.box(F.PAPER,Vector3(x,2.889,z),Vector3(width,3.07,.058),Color("d9ac6c"))
	for y in [.13,1.248,1.45,3.93,4.34]:
		g.box(F.LACQUER,Vector3(x,y,z),Vector3(width,.13,.25),F.RED)
	for j in 5:
		var u := x+(j*.25-.5)*width
		g.box(F.LACQUER,Vector3(u,2.22,z),Vector3(.101,4.44,.237),F.RED)
	for s in [-1.0,1.0]:
		for j in range(1,16):
			var u := x+(j/16.0-.5)*width
			if j%4 != 0:
				g.box(F.LACQUER,Vector3(u,2.695,z+.068*s),Vector3(.041,2.41,.049),F.DARK)
		for j in range(1,11):
			g.box(F.LACQUER,Vector3(x,1.48+j*.223,z+.07*s),Vector3(width,.035,.041),F.DARK)
		for j in 4:
			var u := x+((j+.5)*.25-.5)*width
			var p := Vector3(u,.69,z+s*.139)
			g.box(F.LACQUER,p,Vector3(width*.191,.868,.063),F.DARK)
			g.box(F.LACQUER,p+Vector3.BACK*s*.036,Vector3(width*.163,.772,.043),F.RED)
			g.box(F.BRASS,p+Vector3.BACK*s*.062,Vector3(.23,.23,.031),F.GOLD,Basis(Vector3.BACK,PI*.25),true)

func _ceiling(g: F) -> void:
	# Timber centre aisle, with two lines of bents carrying the decorated coffers.
	var timber := Color("764425")
	var tie := Color("76442500")
	for sx in [-1.0,1.0]:
		for j in range(-2,2):
			var p := Vector3((j+.5)*3.8,0,sx*1.835)
			g.column_solid(p,.439,7.78)
			g.rod(F.STONE,p,p+Vector3.UP*.226,.58,.48,F.GREY,18)
			g.rod(F.HARDWOOD,p+Vector3.UP*.196,p+Vector3.UP*7.49,.446,.421,timber,24)
			g.rod(F.HARDWOOD,p+Vector3.UP*.23,p+Vector3.UP*1.33,.45,.45,Color("533526"),24)
			g.rod(F.BRASS,p+Vector3.UP*1.33,p+Vector3.UP*1.365,.455,.46,Color("956e46"),24,true)
			for yaw in [0.0,PI*.5,PI,PI*1.5]:
				g.local(p,yaw)
				g.box(F.HARDWOOD,Vector3(0,6.19,.516),Vector3(.277,.276,.88),tie)
				g.box(F.HARDWOOD,Vector3(0,6.454,.741),Vector3(.792,.229,.296),tie)
				for sign_x in [-1.0,1.0]:
					g.box(F.HARDWOOD,Vector3(sign_x*.311,6.685,.886),Vector3(.204,.245,.573),tie)
					g.beam(F.HARDWOOD,Vector3(sign_x*.055,6.18,.726),Vector3(sign_x*.338,6.45,.726),.286,.161,tie,true)
				g.box(F.HARDWOOD,Vector3(0,6.872,1.105),Vector3(1.04,.164,.225),tie)
			g.local()
		g.box(F.HARDWOOD,Vector3(0,6.995,sx*1.835),Vector3(19.02,.64,.534),tie)
		g.box(F.HARDWOOD,Vector3(0,7.475,sx*1.835),Vector3(19.02,.36,.406),tie)
		for j in range(-19,20):
			g.box(F.HARDWOOD,Vector3(j*.47,7.489,sx*1.835),Vector3(.164,.355,.978),tie)
	for j in range(-2,2):
		g.box(F.HARDWOOD,Vector3((j+.5)*3.8,6.988,0),Vector3(.414,.46,9.09),tie)
		g.box(F.HARDWOOD,Vector3((j+.5)*3.8,7.344,0),Vector3(.288,.36,9.09),tie)
	var h := 7.817
	g.parts[F.COFFER].quad(Vector3(-9.5,h,-4.55),Vector3(9.5,h,-4.55),Vector3(9.5,h,4.55),Vector3(-9.5,h,4.55),Color.WHITE,Vector2(40.0,20.0))
	for j in range(-20,21):
		g.box(F.POLYCHROME,Vector3(j*.475,h-.012,0),Vector3(.026,.032,9.1),F.TEAL,Basis.IDENTITY,true)
	for j in range(-10,11):
		g.box(F.POLYCHROME,Vector3(0,h-.013,j*.455),Vector3(19,.032,.023),F.TEAL,Basis.IDENTITY,true)
