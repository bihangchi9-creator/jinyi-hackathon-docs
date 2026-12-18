extends Control

const TITLE:Array[String]=["落 石","照 影","拂 尘","归 位","同 工","留 旧","借 光","留 缺","落 印","照 水","回 响","隔 世 同 工"]
const LABELS:Dictionary={
	"stone":"旧台缘石","pad":"木垫","lamp":"勘察灯","brush":"软刷","record":"边石存照",
	"left":"左缺口","right":"右缺口","home":"原件盘","rule":"托尺","tile_a":"甲 · 旧瓦",
	"tile_b":"乙 · 旧瓦","tile_c":"丙 · 新样","glass":"勘察透片","keep":"留用签","check":"复核签",
	"store":"试样盘","portrait":"明宣宗坐像","hunt":"明宣宗行乐图","robe":"黄缂丝十二章福寿如意衮服",
	"bar":"绢屏拉杆","visitor":"万历十一年 · 春祭","sample":"云纹补样","return":"试样盘","rail":"绢屏拉杆",
	"archive":"封存展示稿","seal":"玉印","book":"景陵勘察记","water":"雨后积水"}
@onready var g:Node3D=get_parent().get_parent()

func prompt()->Array:
	match g.phase:
		0:
			return ["轻敲木垫三下，快慢随你","明 · 宣德十年     /     景陵营建"]
		1:return ["握住铜灯，向下移","近六百年后     ·     景陵祾恩殿遗址"]
		2:return ["用软刷拂去旧石上的浮土","拖动软刷来回扫  ·  也可点取，再点石面"]
		3:
			if g.seated=="right":return ["月牙缺口应该朝哪边？","拖住石边转向  ·  或按空格翻转"]
			if g.seated=="left":return ["这块石头，底下还透着光","再拿起来试一试  ·  空格转向"]
			if g.hold=="stone":return ["比对缺口与凿痕，找到它的原位","在缺口上松开  ·  空格转向"]
			return ["阶边缺了两块，哪一处是它的原位？","点看存照  ·  拿起旧石试装  ·  空格转向"]
		4:return ["他托住了。向下抽出托尺","拖石，两双手一起移  ·  轻点旧石退回试装"]
		5:
			if g.diagnosed!=3:
				return ["把检测片覆在两件旧瓦上","景陵屋面样件    /    取左侧透片，对照甲、乙的胎体"]
			if not g.kept or not g.checked:
				return ["哪一件可以原位留用？","把留用签和复核签分别放上旧瓦"]
			return ["把多余的新样收好","将丙移入右侧试样盘"]
		6:
			if g.album!=3:return ["两幅明宣宗画像，衣着有什么不同？","点看左侧坐像和行乐图"]
			if g.portrait!=2:return ["再看这一件，来自定陵的衮服","轻触中央衣纹  ·  移动鼠标看丝线变色"]
			if g.fabric<.82:return ["衣与人，果真在这一天相遇吗？","向右拖动铜杆，移开绢屏"]
			return ["衣随屏走，谁还留在阶前？","轻点春祭来者的剪影"]
		7:
			if not g.compared:
				if g.fitted:return ["缝隙合拢了。这就足够了吗？","挪动同一根铜杆，看云纹留在哪里"]
				return ["另一处残缺，该补上这段云纹吗？","可试装新样，或直接查验  ·  空格看侧款"]
			if not g.inspected:return ["云纹出自推想，这块石头呢？","按空格或轻点新样，检查侧款"]
			if g.fitted:return ["现有记录，不能支持补上这块石头","撤回补样，放回木盘"]
			return ["把这道云，留在展示稿里","轻点朱红封存签"]
		8:return ["复看勘察记，落印为凭","把玉印移到册页上"]
		9:
			if g.lamp_down<.92:return ["把灯移到水面上","拖住铜灯，向下送出殿影"]
			return ["轻轻拨一下水",""]
	return ["",""]

func targets()->Array:
	if g.lock>0. or g.show_help:return []
	match g.phase:
		0:return ["pad"]
		1:return ["lamp"]
		2:return ["stone"] if g.hold=="brush" else ["brush"]
		3:
			if g.hold=="stone":return ["left","right"]
			if not g.record_seen:return ["record","stone"]
			return ["stone"]
		4:return ["rule"]
		5:
			if g.hold in ["keep","check","glass"]:return ["tile_a","tile_b"]
			if g.hold=="tile_c":return ["store"]
			if g.diagnosed!=3:return ["glass"]
			if not g.kept and not g.checked:return ["keep","check"]
			if not g.kept:return ["keep"]
			if not g.checked:return ["check"]
			return ["tile_c"]
		6:
			if g.album==0:return ["portrait","hunt"]
			if g.album==1:return ["hunt"]
			if g.album==2:return ["portrait"]
			if g.portrait!=2:return ["robe"]
			if g.fabric<.82:return ["bar"]
			return ["visitor"]
		7:
			if g.hold=="sample":return ["return"] if g.fitted else ["left"]
			if not g.compared:return ["rail"] if g.fitted or g.idle>7. else ["sample","rail"]
			if not g.inspected or g.fitted:return ["sample"]
			return ["archive"]
		8:return ["book"] if g.hold=="seal" else ["seal"]
		9:return ["lamp"] if g.lamp_down<.91 else []
	return []

func notes()->Array:
	match g.phase:
		0,1:
			return ["初 建","宣德十年，景陵始建。眼前是数字沙盘。","把石垫敲响三次。你可以随意停顿。","这座殿的形制是展示推想，灯移开才见遗址。","记住石匠青灰袖上的两道白补线。"]
		2,3,4:
			return ["归 安","旧件归位，要有对应的证据。","存照里，右阶边石外侧有一弯月牙缺口。","浅色斜纹是凿痕，方向应与旁边的旧痕一致。","试错可以再拿起，底下透光就再转半圈。"]
		5:
			return ["胎 与 釉","琉璃表面的釉色和胎体的状况要分开看。","先将勘察透片放上两件旧瓦，看预先记录的裂纹。","胎体尚好的原位留用，裂入胎体的请挂复核签。","本组屋面样件只用于演示，未在遗址上复建屋顶。"]
		6:
			return ["帝 与 衣","景陵的主人是明宣宗朱瞻基。左侧两幅画为拟绘。","明神宗朱翊钧曾于万历十一年闰二月十四日赴景陵春祭。","定陵出土衮服的纹样和这次春祭的记录各有出处。","《万历起居注》该日条未说明他穿了这件衮服。"]
		7,8:
			return ["留 缺","新制的石料也可能严丝合缝。先移开绢屏。","如果云纹跟着屏走，就无法凭它判定旧石形制。","查验侧款后将试样留在木盘，封存推想稿。","本关据景陵保护修缮项目复函中对散落石件的意见改编。"]
	return ["雨 后","再访景陵时，留意祾恩殿遗址的柱础和双龙御路。","保护依据  ·  北京市文物局《景陵修缮工程设计方案》相关复函","行迹与服饰  ·  《万历起居注》、故宫博物院、明十三陵","工匠、勘察线索及石件故事为虚构，殿影和衣纹为艺术推想。"]
