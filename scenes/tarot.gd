extends Interactable

@export var number = -1
@onready var tarot_ui = get_tree().get_nodes_in_group("tarot_ui")[0]

func interact():
	disable()
	tarot_ui.new_tarot(number)
		
func disable():
	visible = false
	$CollisionShape3D.disabled = true

func enable():
	visible = true
	$CollisionShape3D.disabled = false

func reset():
	pass
