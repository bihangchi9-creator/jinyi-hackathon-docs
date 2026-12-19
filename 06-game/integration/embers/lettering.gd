extends RefCounted
## The printed register, field captions and the folio use the same offline face.
## Keep the OFL notice next to each original OTF, including in the export.
const SONG = preload("res://integration/embers/ui/fonts/SourceHanSerifCN-Medium.otf")
const HEI = preload("res://integration/embers/ui/fonts/SourceHanSansCN-Medium.otf")

static func typeface() -> Font:
	return SONG
