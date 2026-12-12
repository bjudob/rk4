extends Room

@onready var scroll = $Scroll
@onready var completedSound = $AudioStreamPlayer3D

var scroll_enabled = false
var t_found = false

func _ready():
	super._ready()
	scroll.disable()
	tarot.disable()
	
func reset():
	super.reset()
	scroll.disable()
	scroll_enabled = false

func _process(delta: float):
	super._process(delta)
	var n_rooms = game.get_neighbor_rooms(place)
	var hallways = 0
	for r in n_rooms:
		if r.room_color == RoomColor.BROWN:
			hallways = hallways + 1
	if !scroll_enabled and hallways == 1:
		scroll_enabled = true
		scroll.enable()
	if !t_found and hallways == 2:
		t_found = true
		completedSound.play()
		tarot.enable()
	if hallways != 2:
		tarot.disable()
