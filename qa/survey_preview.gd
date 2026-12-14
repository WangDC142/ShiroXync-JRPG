extends "res://game/explore_ui.gd"
## Print the in-game map without navigation markers for the offline guide.
func _draw():
	draw_rect(DUMMY,Color("101c29"))
	for j in 19:ln(38.+j*55.,.0,38.+j*55.,900.,Color("81b7d511"))
	for j in 17:ln(.0,22.+j*55.,1104.,22.+j*55.,Color("81b7d511"))
	for k in 4:draw_arc(map_center,103.+k*93.,.0,TAU,112,alpha(GLACIER,.061),1.2,true)
	illustration.paint(self)
	var north=Vector2(956.,150.)
	flare_mark(north,21.,GLACIER)
	center("N",north.x-15.,north.y-26.,31.,19,RICE,small)
