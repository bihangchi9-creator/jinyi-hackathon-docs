extends SceneTree
## Check both bundled fonts without asking the host OS for fallback glyphs.
const Lettering = preload("res://integration/embers/lettering.gd")

func _initialize() -> void:
	var ts := TextServerManager.get_primary_interface()
	var text := "定陵祾恩殿值守名册当值壹人缂丝十二章留影"
	for folder in ["res://integration/embers","res://integration/embers/ui"]:
		for filename in DirAccess.get_files_at(folder):
			if filename.get_extension()=="gd":
				text+=FileAccess.get_file_as_string(folder.path_join(filename))
	var failed := false
	for font: FontFile in [Lettering.SONG,Lettering.HEI]:
		var chars := {}
		var missing := ""
		for c in text:
			var cp := c.unicode_at(0)
			if cp<32 or chars.has(c):
				continue
			chars[c] = true
			if ts.font_get_glyph_index(font.get_rids()[0],48,cp,0)==0 or not font.has_char(cp):
				missing+=c
		print("FACE ",font.get_font_name()," glyphs ",chars.size()," U+797E ",font.has_char(0x797E)," missing ",missing.length()," ",missing)
		failed=failed or missing!="" or font.allow_system_fallback
	quit(1 if failed else 0)
