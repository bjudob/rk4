extends CanvasLayer

@onready var player = get_tree().get_nodes_in_group("player")[0]
@onready var game = get_tree().get_nodes_in_group("game")[0]

@onready var next_day_button = $MarginContainer/VBoxContainer2/NextDayButton
@onready var hover_sound = $HoverSound

const NORMAL_COLOR = Color(1, 1, 1, 1)
const HOVER_COLOR = Color(0.4, 0.4, 0.4, 1)

func _ready() -> void:
	visible = false
	
func new_day(day: int):
	visible = true
	player.lock_move()
	player.release_mouse()

func _on_next_day_button_gui_input(event: InputEvent) -> void:
	if (event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT):
		game.new_day()
		player.unlock_move()
		player.capture_mouse()
		visible = false


func _on_next_day_button_mouse_entered() -> void:
	next_day_button.modulate = HOVER_COLOR
	hover_sound.play()


func _on_next_day_button_mouse_exited() -> void:
	next_day_button.modulate = NORMAL_COLOR
