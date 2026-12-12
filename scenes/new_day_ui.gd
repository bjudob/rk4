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
@onready var house_purple = load("res://assets/call_it/house_purple.png")
@onready var house_mix = load("res://assets/call_it/house_mix.png")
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
	var purple = 0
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
		if room.room_color == Room.RoomColor.PURPLE:
			purple = purple + 1
		
	if total < 5:
		house.texture = house_small
		txt.text = "Kicsi Kuckó"
	elif (white > 0 and white < 3) and (yellow > 0 and yellow < 3) and (red > 0 and red < 3) and (purple > 0 and purple < 3):
		house.texture = house_mix
		txt.text = "Kicsi ez kicsi az"
	elif white >= 0 and white >= red and white >= yellow and white > purple:
		house.texture = house_white
		txt.text = "Havas Hóember"
	elif yellow >= 0 and yellow >= red and yellow >= white and yellow > purple:
		house.texture = house_yellow
		txt.text = "Business Ház"
	elif red >= 0 and red >= yellow and red >= white and red > purple:
		house.texture = house_red
		txt.text = "Vörös Karácsony"
	elif purple >= 0 and purple >= yellow and purple >= white and purple > red:
		house.texture = house_purple
		txt.text = "Pihenőhely"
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
