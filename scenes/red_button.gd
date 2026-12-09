extends Interactable

@onready var room_bonfire = get_tree().get_nodes_in_group("room_bonfire")[0]

@onready var anim = $"../AnimationPlayer"
@onready var sound = $"../RedButtonPushSound"
@onready var tarot = $"../Tarot"

var pushed = false

func _ready():
	tarot.disable()
	anim.play("focus")

func interact():
	if pushed:
		return
	pushed = true
	anim.play("push")
	sound.play()
	room_bonfire.unlock_fire()
	var all_red_rooms_placed = game.red_button_pushed()
	if all_red_rooms_placed:
		tarot.enable()

func reset():
	pushed = false
	anim.play("RESET")
	tarot.disable()
