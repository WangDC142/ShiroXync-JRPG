extends RefCounted
## The atlas stores real pixel counts, not padded rectangles for the renderer
## to rescale. Game geometry uses identical texel boundaries for its returns.
enum Part {
	RELAY, POST, CAGE, BRAZIER, FINGER, BELLHOUSE,
	WHEEL, FENCE, RACK, COALS, LOGS, CHEST,
	BALDAQUIN, PIER, FONT, CANDLES, PILASTER,
	CASK, CRATE, LAMP, BELL, OPEN, DESK,
	BOTTLE, BOOKS, LOAF, VISITOR, KEY, CONTROL, CANISTER
}
const TILE=192
const ACROSS=5
const SIZE=[
	Vector2i(57,94),Vector2i(39,82),Vector2i(22,58),Vector2i(39,53),Vector2i(38,63),Vector2i(59,83),
	Vector2i(151,151),Vector2i(83,42),Vector2i(77,58),Vector2i(61,33),Vector2i(39,31),Vector2i(40,32),
	Vector2i(161,83),Vector2i(22,102),Vector2i(47,54),Vector2i(33,62),Vector2i(18,101),
	Vector2i(25,31),Vector2i(27,30),Vector2i(19,32),Vector2i(53,60),Vector2i(41,44),Vector2i(55,62),
	Vector2i(9,15),Vector2i(15,15),Vector2i(13,8),Vector2i(25,13),Vector2i(7,14),Vector2i(33,14),Vector2i(11,14)
]
static func origin(id):
	return Vector2i(id%ACROSS,floori(id/float(ACROSS)))*TILE+Vector2i(8,8)
