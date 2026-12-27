extends Node3D
## Four dials share one train. The local showcase starts at 10:09 without touching Journey.
var minutes := 609.0
var hour_hands: Array[Node3D] = []
var minute_hands: Array[Node3D] = []

func _ready():
	for i in 4:
		hour_hands.append($Outer/Outer/Roof.get_node("Hour_"+str(i)))
		minute_hands.append($Outer/Outer/Roof.get_node("Minute_"+str(i)))
	_set_time()

func _process(delta):
	minutes = fmod(minutes + delta / 60.0, 720.0)
	_set_time()

func _set_time():
	for i in 4:
		var face = Basis(Vector3.UP, i * PI * .5)
		hour_hands[i].basis = face * Basis(Vector3.BACK, -TAU * minutes / 720.0)
		minute_hands[i].basis = face * Basis(Vector3.BACK, -TAU * minutes / 60.0)
