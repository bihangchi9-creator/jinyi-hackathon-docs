extends RefCounted
## Textures are loaded once per project. The same seamless weather field drives clouds and ground shadows.
const BASE := "res://world/materials/"
static var weather: ImageTexture
static var materials: Dictionary = {}

static func noise_texture() -> ImageTexture:
	if weather:
		return weather
	var noise := FastNoiseLite.new()
	noise.seed = 972
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.013
	noise.fractal_octaves = 6
	noise.fractal_gain = 0.51
	var img := noise.get_seamless_image(512,512,false,false,0.16,true)
	img.generate_mipmaps()
	weather = ImageTexture.create_from_image(img)
	return weather

static func surface(shader: Shader, maps: Dictionary = {}) -> ShaderMaterial:
	if materials.has(shader):
		return materials[shader]
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("weather",noise_texture())
	for key in maps:
		var tex: String = maps[key]
		mat.set_shader_parameter(key,load(BASE+tex+"_Diffuse.jpg"))
		if tex != "aerial_rocks_02":
			mat.set_shader_parameter(key+"_n",load(BASE+tex+"_nor_gl.jpg"))
		if tex != "aerial_rocks_02" and tex != "lichen_rock":
			mat.set_shader_parameter(key+"_arm",load(BASE+tex+"_arm.jpg"))
	materials[shader] = mat
	return mat
