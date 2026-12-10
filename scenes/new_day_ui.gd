extends CanvasLayer

@onready var player = get_tree().get_nodes_in_group("player")[0]
@onready var game = get_tree().get_nodes_in_group("game")[0]

@onready var next_day_button = $MarginContainer/VBoxContainer2/NextDayButton
@onready var hover_sound = $HoverSound
@onready var house = $MarginContainer/VBoxContainer2/House
@onready var txt = $MarginContainer/VBoxContainer2/DayEnded

@onready var house_default = load("res://assets/call_it/call_it_default.png")
@onready var house_red = load("res://assets/call_it/call_it_red.png")
@onready var house_white = load("res://assets/call_it/call_it_white.png")
@onready var house_yellow = load("res://assets/call_it/call_it_yellow.png")
@onready var house_small = load("res://assets/call_it/call_it_small.png")

const NORMAL_COLOR = Color(1, 1, 1, 1)
const HOVER_COLOR = Color(0.4, 0.4, 0.4, 1)

func _ready() -> void:
	visible = false
	
func new_day(day: int):
	visible = true
	set_house()
	player.lock_move()
	player.release_mouse()
	
func set_house():
	var total = 0
	var red = 0
	var yellow = 0
	var white = 0
	var brown = 0
	for room_name in game.rooms:
		var room = game.rooms[room_name]
		if !room.spawned():
			continue
		total = total + 1
		if room.room_color == Room.RoomColor.RED:
			red = red + 1
		if room.room_color == Room.RoomColor.YELLOW:
			yellow = yellow + 1
		if room.room_color == Room.RoomColor.WHITE:
			white = white + 1
		if room.room_color == Room.RoomColor.BROWN:
			brown = brown + 1
		
	if total < 5:
		house.texture = house_small
		txt.text = "Kicsi Kuckó"
	elif white >= 0 and white >= red and white >= yellow:
		house.texture = house_white
		txt.text = "Havas Hóember"
	elif yellow >= 0 and yellow >= red and yellow >= white:
		house.texture = house_yellow
		txt.text = "Business Ház"
	elif red >= 0 and red >= yellow and red >= white:
		house.texture = house_red
		txt.text = "Vörös Karácsony"
	else:
		house.texture = house_default
		txt.text = "Semmi Különös"
	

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
