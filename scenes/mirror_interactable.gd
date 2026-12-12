extends Interactable

@onready var reindeer = $"../reindeer"
@onready var tarot = $"../Tarot"

func _ready():
	super._ready()
	reindeer.visible = false
	tarot.disable()

func focus():
	if game.room_labyrinth.spawned():
		reindeer.visible = true
		tarot.enable()

func unfocus():
	reindeer.visible = false

func reset():
	super.reset()
	tarot.disable()
