extends RefCounted
## 25 Hz energy of the recorded line, including the gaps between syllables.
const ENVELOPE := {
	"rain":"6efffeeda75321000007dffffeedeedccccdec96432000000000000000",
	"stop":"4adeffc88ceeda78bccdddddca75321000000005accb8beeedca89b88ceedefeccbdffeddcb854310000000000000000",
	"tomorrow":"046669efffc85432149b8acc869dda8bda79dfedda65421000000000000000",
	"give":"6eeddddba864320000029febeeca9a97542100000000007ffffdbedacdcdc98bdbadedaaeedb98642000000000000000000",
	"keep":"8effc99ceececadedccb87bffffeeca8432000007efc9deeeecbbcccbcc8addca74320000000000000000",
	"thread":"38effdbeffddeeddffec8acccbbba97421100005ceefffeda9dda88ceec9cfeda8cebdc8bdcca67bb854310000000000000000",
	"hurry":"2679dfdadfffffeb96432000006eeeda9bccec999ccddddedccb8a953200000000000000000",
	"press":"48aeffd87abccbcccc9643210000000007deeffdadeaaddbbeedeeea75431000000000000000",
	"watch":"7ffcadfda7542100000000028befddddfeceeec9cca9ceea75321000000000000000",
	"locked":"38bdfda8888bdeecacddeeeeda653210048bdb9ded989cc9aefffeb7543200000000000000",
	"through":"6efffeeeefedb753237cdc9adefec854220000049ca7befebccb98ceffec8543100000000000000",
	"alive":"0247bdefeefffda75332000000005adecceb88bdddeffd86432000000000000000",
	"come":"4befebbffecba999ee98bb78cc8546bb963211000000004bffdbccb99877653200000000000478b9befe99ba77a87766641000000000000000000",
	"flowers":"06cfffeedcbdeeedabeeebacefeedc85431004aefeda9dda9dea9dec88aeffed877532000000000000000000",
	"treasure":"6dfeffffeedbabcedddcddd9addeedddb753337bdded9acbceedc8643210000000000000000",
	"north":"9ffffdddbab76acccdc85420005aefdbcccca88bdab976add99ded98984210000000000000000",
	"tea":"05afffddeecefdbeeedddca99accb842100000000007efacecaacdcabb743100000000000000000",
	"mountain":"5dffaadeddca865320000000000028effdd98bdcbceed99a98888ba73100000000000000000",
	"latch":"aeeeedbdedb9dddcb975320000000007efdceffeeecacdccca987421000006efdbaefdefecaaccbadfedeb998752100000000000000000",
	"close":"06efeffffeedddcddcacddc98765542000000000006dfebadeed9beea8cba889effec9978adb85455430000000000000000000",
	"rest":"6cffffeeecacfeddb9864349b98bca899bdcb853200000000047ceca9accd9adceeb974321000000000000000",
	"still":"7dfdeffdbcc9beffedb8653200039efdcadec9bcbcddddbadc88acb98deecbbbaa8543100000000000000000",
	"south":"06eeeeeeffeb9753200018efc88dfffea6543100000038dedbcedaaefd9bdeeeb7543200000000000000",
	"save":"49aabffda75444554238bdddedccefeeda65554216bcdddc99cddccdffffdcb75431000000000000000000",
	"way":"6dfddeda743210000007dffdbdfea75331000000000000000",
	"rafter":"6eedbeeb8533220000004bffdbeeefdaefdaceeed96432100000000000000",
	"wait":"6effffeb99deffeebdeedb88abbbaa7420000000006bddcbda79bb987974210000000000000000",
	"crank":"6efdeeeedbffffcadefcadda754210000000005ceefdaceb9ddb75442100000000000000",
	"spin":"afeddcbceddefffeb75321004bdcdedbddcdbefbaeecbcb98642100000000000000000",
	"stay":"37bdedffeefffeb86432100000006ceeddceeeda88cdedccddecb854210000000169867deeffededb9cdedc86432000000000000000",
	"rainbow":"4afffffeeddcbaaba97420000000000028dc88bdcb974331000000005bdccdbacc88cedcb7532100000000000000000",
	"tenoned":"16bdefecceedeffed964320000038cec87cedcacb99bcdfec7543200000000000000",
	"rail":"158abcacffbddcceda76aefcdddddb75322000000000000000",
	"worry":"36754200004676530005dfffedca7532106efefd9adc89cca85321000000000000000",
	"bye":"8ffeecaeffeedc964348cabcaaccbbcb98ab87776653100000000000000000",
}

static func syllable(id:String,t:float) -> float:
	var wave:String=ENVELOPE.get(id,"")
	var x:=maxf(.0,t*25.)
	var n:=floori(x)
	if n+1>=wave.length(): return .0
	return lerpf(float(wave[n].hex_to_int()),float(wave[n+1].hex_to_int()),x-n)/15.
