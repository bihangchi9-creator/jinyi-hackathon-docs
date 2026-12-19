// The hall can be rewound. Outside a held memory the free valley uses its
// normal clock. Do not change the engine time scale or the input/physics rate.
global uniform float recollection_time;
float field_time(float realtime) {
	return recollection_time < 0.0 ? realtime : recollection_time;
}
