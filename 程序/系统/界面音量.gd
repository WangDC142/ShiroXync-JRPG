extends RefCounted

# 06B 定稿。保留四项相对响度，探索和战斗共用同一增益。
const GAIN_DB = 15.0
const DB = {
	"ui_move": -17.0 + GAIN_DB,
	"ui_confirm": -13.0 + GAIN_DB,
	"ui_cancel": -14.0 + GAIN_DB,
	"ui_page": -17.0 + GAIN_DB,
}
