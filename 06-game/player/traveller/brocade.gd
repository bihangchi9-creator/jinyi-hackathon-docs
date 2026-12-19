extends RefCounted
## Original embroidery drawn directly in the clothing panels' UV space.
## Left: back and riding coat. Upper right: scarf. Lower right: shoulder piping.
const DESIGN := """<svg xmlns="http://www.w3.org/2000/svg" width="768" height="768" viewBox="0 0 768 768">
<g stroke-linecap="round" stroke-linejoin="round" fill="none">
<g stroke="#49737a" stroke-width="2" opacity=".6">
<path d="M21 634 Q72 610 86 571 L98 598 153 546 190 596 210 568 265 631 311 599 323 608 363 555 440 608 483 568"/>
<path d="M21 642 L75 616 94 590 M111 599 L155 559 166 576 182 592 M219 591 L263 642 306 611 M376 578 L429 625 475 605"/>
<path d="M93 280 H131 Q156 281 143 269 Q137 263 129 273 M123 287 H107 M364 247 H411 Q426 245 418 239 Q411 234 405 242"/>
<path d="M147 384 Q185 380 157 370 M360 362 H398 Q412 362 403 354 Q400 350 394 355 M382 371 H411"/>
</g>
<g stroke="#b4924e" stroke-width="3.2">
<path d="M32 0 V480 Q32 540 94 546 M480 0 V480 Q480 540 418 546"/>
<path d="M26 0 V474 Q26 542 75 555 M486 0 V474 Q486 542 437 555"/>
<path d="M15 707 H497 M15 730 H497"/>
<path d="M24 687 L83 627 95 643 124 612 156 655 188 626 224 659 258 632 287 665 336 612 395 669 444 634 482 670"/>
<path d="M55 668 L81 642 99 668 M109 647 L124 625 153 667 M174 651 L189 639 207 655 M307 660 L336 625 371 660"/>
<path d="M199 686 H252 Q265 679 251 675 L213 675 M42 683 H131 Q148 691 131 693 H109 M310 679 H451"/>
</g>
<g transform="translate(256 302)">
<circle r="95" fill="#142f38" stroke="#9b7950" stroke-width="2" opacity=".80"/>
<path d="M-107 -1 A107 107 0 0 1 107 -1 M-88 58 A105 105 0 0 0 88 58" stroke="#a6733f" stroke-width="4.5"/>
<path d="M-76 -54 A93 93 0 0 1 77 -52 M-80 42 A91 91 0 0 0 80 42" stroke="#dda861" stroke-width="3"/>
<circle cy="-35" cx="24" r="31" fill="#a8492a" stroke="#dc9351" stroke-width="2"/>
<path d="M-115 25 L-69 -9 -54 7 -7 -50 19 -11 29 -23 64 9 76 -1 112 29" stroke="#e2bc79" stroke-width="6"/>
<path d="M-54 6 L-17 -16 -8 -42 7 -3 36 18 M-72 18 L-64 10 -41 22 -8 -5 12 15 M34 -3 L58 19 73 12" stroke="#c9a468" stroke-width="3"/>
<path d="M-82 30 H36 Q74 32 51 42 L-16 43 M-34 54 H42 M-18 65 H16 M-6 74 H8" stroke="#d9b065" stroke-width="4"/>
<path d="M-61 -46 Q-47 -47 -45 -39 Q-41 -51 -28 -53 M55 -50 Q62 -50 64 -46 Q68 -54 76 -53" stroke="#f2d498" stroke-width="3"/>
<path d="M-153 37 H-92 Q-79 33 -85 26 Q-91 20 -95 28 M-142 44 H-72 Q-56 46 -69 53 H-100 M87 24 H142 Q151 26 144 31 H125 M117 15 H135 M-22 111 L0 123 22 111 M-16 -112 L0 -121 16 -112" stroke="#c79151" stroke-width="3"/>
<path d="M-4 133 L0 138 4 133 0 128 Z M-4 -132 L0 -127 4 -132 0 -137 Z" fill="#dd9e5b"/>
</g>
<g stroke="#cb6932" stroke-width="3">
<path d="M528 0 V768 M615 0 V768 M532 676 H613 M532 714 H613"/>
<path d="M528 152 L569 96 615 139 M528 166 L569 110 615 153 M528 548 L569 494 615 534"/>
</g>
<g stroke="#e6b659" stroke-width="3.5">
<path d="M541 623 Q560 619 567 640 Q579 617 600 622 M550 603 Q565 600 575 612 Q581 598 596 599"/>
<path d="M542 383 Q562 380 569 396 Q576 377 599 379 M552 363 Q564 359 572 371 Q578 356 593 359"/>
<path d="M636 0 V768 M758 0 V768"/>
</g>
<g stroke="#c4914c" stroke-width="2.4">
%s
</g></g></svg>"""

static func threadwork() -> ImageTexture:
	var repeat := ""
	for i in 19:
		repeat += '<path d="M%d 719 l6 -6 6 6 -6 6 z m12 0 h9"/>' % (24+i*25)
	for i in 23:
		repeat += '<path d="M653 %d h28 l15 -11 17 11 h28 m-88 5 h26 l17 12 19 -12 h26"/>' % (18+i*33)
	var swatch := Image.new()
	var result := swatch.load_svg_from_string(DESIGN % repeat)
	assert(result == OK)
	swatch.fix_alpha_edges()
	swatch.generate_mipmaps()
	return ImageTexture.create_from_image(swatch)
