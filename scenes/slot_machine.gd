extends Interactable

@onready var win_sound = $WinSound
@onready var lose_sound = $LoseSound
@onready var tarot = $"../Tarot"

func _ready():
	super._ready()
	tarot.disable()

func interact():
	if game.candies <= 0:
		lose_sound.play()
		return
	game.add_candies(-1)

	var rnd = randi_range(0, 100)
	if rnd < 20:
		tarot.enable()
		win_sound.play()
	else:
		lose_sound.play()
