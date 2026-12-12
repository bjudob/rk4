extends Room

@onready var melted = $Assets/Melted
@onready var snow = $Assets/Snow

func _ready() -> void:
	super._ready()
	melted.visible = false
	snow.visible = true
	
	for item in melted.get_children():
		if item is Interactable:
			item.disable()


func burn():
	super.burn()
	melted.visible = true
	snow.visible = false
	
	for item in melted.get_children():
		if item is Interactable:
			item.enable()

func reset():
	super.reset()
	melted.visible = false
	snow.visible = true
	
	for item in melted.get_children():
		if item is Interactable:
			item.disable()
