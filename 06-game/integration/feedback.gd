extends CanvasLayer
## Minimal, optional engineering cues. Story and gameplay UI are supplied separately.
var hint := Label.new()
var pause_note := Label.new()
var veil := ColorRect.new()
var notice := Label.new()
var life := 0.0
var enabled := true
var near := false

func _ready() -> void:
	layer = 12
	veil.color = Color(0.014,0.023,0.041,.54)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Songti SC","STSong","PingFang SC","Microsoft YaHei"])
	for label: Label in [hint,pause_note,notice]:
		add_child(label)
		label.add_theme_font_override("font",font)
		label.add_theme_color_override("font_color",Color("fff1ce"))
		label.add_theme_color_override("font_outline_color",Color(.03,.02,.01,.78))
		label.add_theme_constant_override("outline_size",5)
		label.add_theme_font_size_override("font_size",26)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.anchor_top = .79
	notice.anchor_bottom = .17
	pause_note.text = "松 风 入 阙\n\n已暂停　　Esc 继续\n\nWASD 行走　　Shift 奔跑　　空格 起跳　　E 操作\n鼠标或方向键环视　　滚轮调距　　V 切换视角　　R 回到起点\n\nF1 清晨　　F2 午后　　F3 黄昏　　F4 画质　　F5 提示"
	pause_note.add_theme_font_size_override("font_size",32)
	pause_note.add_theme_constant_override("line_spacing",12)
	hint.visible = false
	set_paused(false)

func set_paused(paused: bool) -> void:
	veil.visible = paused
	pause_note.visible = paused
	hint.visible = enabled and near and not paused

func focus(target: Node3D) -> void:
	near = target != null
	hint.text = "按住 E　转动铜环" if target and target.has_method("highlight") and target.name=="TestRing" else "按住 E　操作"
	hint.visible = near and enabled and not get_tree().paused

func message(line: String) -> void:
	notice.text = line
	life = 1.65

func _process(dt: float) -> void:
	life = maxf(0.,life-dt)
	notice.visible = enabled and life>0.0 and not get_tree().paused
	notice.modulate.a = smoothstep(0.,.32,life)
