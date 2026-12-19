extends RefCounted
const F = preload("res://world/architecture/fabric.gd")

static func post(g: F,p: Vector3,h: float,r: float) -> void:
	g.column_solid(p,r+.035,h)
	g.box(F.STONE,p+Vector3.UP*.076,Vector3(2.82*r,.16,2.82*r),F.GREY)
	g.band(F.STONE,p,PackedVector2Array([Vector2(1.35*r,.15),Vector2(1.15*r,.23),Vector2(1.33*r,.29),Vector2(1.31*r,.39),Vector2(1.08*r,.46),Vector2(.92*r,.46)]),F.WHITE,14)
	g.rod(F.LACQUER,p+Vector3.UP*.45,p+Vector3.UP*h,r,.938*r,F.RED,20)
	for height in [.48,.607,h-.21]:
		g.rod(F.BRASS,p+Vector3.UP*height,p+Vector3.UP*(height+.048),r+.012,r+.012,F.GOLD,20,true)
	g.rod(F.LACQUER,p+Vector3.UP*.52,p+Vector3.UP*.62,r+.009,r+.009,F.DARK,20,true)

static func transom(g: F,p: Vector3,width: float,size: float) -> void:
	# Long painted tie beam. Polychrome spandrels surround the centre lozenge.
	g.box(F.POLYCHROME,p,Vector3(width,.575*size,.41*size),F.BLUE)
	for sy in [-1.0,1.0]:
		g.box(F.POLYCHROME,p+Vector3.UP*.294*size*sy,Vector3(width,.106*size,.485*size),F.TEAL)
		g.box(F.BRASS,p+Vector3.UP*.224*size*sy,Vector3(width,.034*size,.432*size),F.GOLD,Basis.IDENTITY,true)
	var tip := p + Vector3.BACK*.211*size
	var along := Vector3.RIGHT*width*.5
	var high := Vector3.UP*.213*size
	var v := g.at(tip)
	var a := g.frame*along
	var b := g.frame*high
	g.parts[F.FRESCO].quad(v-a-b,v+a-b,v+a+b,v-a+b,Color.WHITE)

static func bracket(g: F,p: Vector3,s: float) -> void:
	# Alternating cantilevers connect the tie beam to the outer purlin.
	g.box(F.POLYCHROME,p+Vector3(0,.14,.06)*s,Vector3(.41,.28,.46)*s,F.BLUE)
	g.box(F.POLYCHROME,p+Vector3(0,.35,.24)*s,Vector3(.235,.19,.98)*s,F.TEAL)
	g.box(F.POLYCHROME,p+Vector3(0,.51,.53)*s,Vector3(1.06,.16,.25)*s,F.BLUE)
	g.box(F.BRASS,p+Vector3(0,.51,.664)*s,Vector3(1.026,.043,.044)*s,F.GOLD,Basis.IDENTITY,true)
	for side in [-1.0,1.0]:
		g.box(F.POLYCHROME,p+Vector3(.408*side,.68,.56)*s,Vector3(.212,.18,.77)*s,F.TEAL)
		g.box(F.POLYCHROME,p+Vector3(.407*side,.68,.943)*s,Vector3(.13,.117,.027)*s,F.PALE,Basis.IDENTITY,true)
		g.beam(F.POLYCHROME,p+Vector3(.1*side,.27,.55)*s,p+Vector3(.49*side,.52,.55)*s,.187*s,.132*s,F.TEAL,true)
	g.box(F.POLYCHROME,p+Vector3(0,.85,.824)*s,Vector3(1.275,.179,.215)*s,F.AZURE)
	g.beam(F.LACQUER,p+Vector3(0,.75,.42)*s,p+Vector3(0,.346,1.232)*s,.164*s,.151*s,F.RED)
	g.box(F.BRASS,p+Vector3(0,.348,1.22)*s,Vector3(.17,.155,.068)*s,F.GOLD,Basis.IDENTITY,true)

static func lantern(g: F,p: Vector3,size: float) -> void:
	var d := Vector3.DOWN*size
	var middle := p + d*.7
	g.rod(F.LACQUER,p,p+d*.48,.016*size,.016*size,F.TIMBER,6)
	g.band(F.CLOTH,middle,PackedVector2Array([Vector2(.16,-.345)*size,Vector2(.28,-.25)*size,Vector2(.354,-.08)*size,Vector2(.354,.09)*size,Vector2(.27,.26)*size,Vector2(.15,.347)*size]),Color("d34217"),16)
	for s in [-1.0,1.0]:
		g.rod(F.BRASS,middle+d*.319*s,middle+d*.399*s,.196*size,.183*size,F.GOLD,16)
		g.rod(F.LACQUER,middle+d*.392*s,middle+d*.427*s,.2*size,.201*size,F.DARK,16,true)
		g.rod(F.BRASS,middle+d*.237*s,middle+d*.252*s,.30*size,.289*size,F.PALE,16,true)
	g.rod(F.BRASS,middle+d*.4,middle+d*.51,.055*size,.039*size,F.GOLD,8)
	g.rod(F.CLOTH,middle+d*.48,middle+d*.78,.032*size,.074*size,F.RED,9)
	for i in 12:
		var v := Vector3(sin(TAU*i/12),0,cos(TAU*i/12))*size
		for sign_y in [-1.0,1.0]:
			g.rod(F.LACQUER,middle+v*.355,middle+v*.282+d*.25*sign_y,.007,.008,F.DARK,4,true)
