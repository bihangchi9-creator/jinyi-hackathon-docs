extends SceneTree
## Offline material bake. No scans or external textures. Keep the RNG local.
const PATH := "res://integration/embers/ui/"
var rng := RandomNumberGenerator.new()
var grain := FastNoiseLite.new()

func _initialize() -> void:
	rng.seed = 1578
	grain.seed = 1578
	grain.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	grain.frequency = .007
	grain.fractal_octaves = 5
	var w := 948
	var h := 1100
	var sheet := Image.create(w,h,false,Image.FORMAT_RGB8)
	for y in h:
		var screen := rng.randf_range(-.013,.009)+.007*sin(y*.934)
		for x in w:
			var edge := minf(mini(x,w-x),mini(y,h-y))
			var n := grain.get_noise_2d(x,y)
			var pulp := grain.get_noise_2d(x*18,y*22)
			var k := .14*n+.085*pulp+rng.randf_range(-.056,.076)+screen*.65
			k+=exp(-.022*edge)*maxf(.08,.43+.48*n+.22*pulp)
			k+=.14*exp(-.32*edge)+.011*sin(.235*x)
			var v := Color("e3d6b7").lerp(Color("ac7941"),k)
			sheet.set_pixel(x,y,v)
	# Stray strands, small foxing blooms and thin laid lines.
	for i in 21500:
		var j := Vector2(rng.randf()*w,rng.randf()*h)
		var vec := Vector2.from_angle(rng.randf()*TAU)
		var tint := Color("ffffeb") if i%2 else Color("76502d")
		for n in rng.randi_range(2,20):
			j+=vec
			vec=vec.rotated(rng.randf_range(-.24,.24))
			var at := Vector2i(j)
			if Rect2i(0,0,w,h).has_point(at):
				var c := sheet.get_pixelv(at)
				sheet.set_pixelv(at,c.lerp(tint,rng.randf_range(.04,.2)))
	for i in 460:
		var r := rng.randf_range(1.,3.) if i>20 else rng.randf_range(8.,46.)
		var x := rng.randi_range(0,w-1)
		var y := rng.randi_range(0,h-1)
		for a in range(maxi(0,x-ceili(r*1.2)),mini(w,x+ceili(r*1.2))):
			for z in range(maxi(0,y-ceili(r*1.2)),mini(h,y+ceili(r*1.2))):
				var d := Vector2(a-x,z-y).length()/r+grain.get_noise_2d(a*16,z*12)*.37
				var amount := .16 if i>20 else .037+.062*smoothstep(.73,.97,d)
				var base := sheet.get_pixel(a,z)
				sheet.set_pixel(a,z,base.lerp(Color("803f11"),amount*(1.-smoothstep(.93,1.1,d))))
	sheet.save_png(PATH+"laid.png")
	var cloth := Image.create(512,512,false,Image.FORMAT_RGB8)
	for y in 512:
		var weft := rng.randf_range(-.06,.05)
		for x in 512:
			var k := .75+weft+rng.randf_range(-.09,.07)
			k += .085*cos(x*PI*.5)+.081*sin(y*PI*.5)+.11*sin((y+x)*PI*.25)
			k += .051*grain.get_noise_2d(x*5,y*10)
			cloth.set_pixel(x,y,Color(k,k,k))
	cloth.save_png(PATH+"silk.png")
	# Flecks in dry ink follow the stroke direction and the tooth of the sheet.
	for id in ["signature","keeper"]:
		var mask := Image.new()
		if mask.load_svg_from_string(FileAccess.get_file_as_string(PATH+id+".svg"))!=OK:
			quit(1)
			return
		for y in mask.get_height():
			for x in mask.get_width():
				var c := mask.get_pixel(x,y)
				if c.a<.01:
					continue
				var stock := grain.get_noise_2d(x*11.,y*15.)
				var streak := grain.get_noise_2d(2*x+y*2,126*y+x*18)
				var dry := grain.get_noise_2d(x*7,y*12)
				var wear := rng.randf()-.55+stock*.4
				if id=="signature":
					wear+=.54*streak+.22*dry
				else:
					wear+=.2
				c.a*=1.-smoothstep(.58,.78,wear)
				var t := .97+stock*.095+rng.randf_range(-.052,.049)
				mask.set_pixel(x,y,Color(t,t,t,c.a))
		mask.save_png(PATH+id+"_print.png")
	quit()
