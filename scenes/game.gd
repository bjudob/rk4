extends Node3D

@onready var player = get_tree().get_nodes_in_group("player")[0]
var player_starting_pos

@onready var game_ui = $GameUI
@onready var room_ui = $RoomUI
@onready var new_day_ui = $NewDayUI
@onready var tarot_ui = $TarotUI
@onready var blueprint_ui = $BlueprintUI

@onready var room_start = $Rooms/RoomStart
@onready var room_trees = $Rooms/RoomTrees
@onready var room_gingerbread = $Rooms/RoomGingerbread
@onready var room_train = $Rooms/RoomTrain
@onready var room_candles = $Rooms/RoomCandles
@onready var room_rest = $Rooms/RoomRest
@onready var room_red_button = $Rooms/RoomRedButton
@onready var room_workshop = $Rooms/RoomWorkshop
@onready var room_reverse = $Rooms/RoomReverse
@onready var room_snowman = $Rooms/RoomSnowman
@onready var room_bonfire = $Rooms/RoomBonfire
@onready var room_mini_buildings = $Rooms/RoomMiniBuildings
@onready var room_plush = $Rooms/RoomPlush
@onready var room_christmas_tree = $Rooms/RoomChristmasTree
@onready var room_hoember_moki = $Rooms/RoomHoemberMoki
@onready var room_shop_candies = $Rooms/RoomCandies
@onready var room_shop_keys = $Rooms/RoomKeys
@onready var room_shop_dices = $Rooms/RoomDices
@onready var room_library = $Rooms/RoomLibrary
@onready var room_shop_snow = $Rooms/RoomShopSnow
@onready var room_tetris = $Rooms/RoomTetris
@onready var room_kings_bed = $Rooms/RoomKingsBed
@onready var room_casino = $Rooms/RoomCasino
@onready var room_fa_szoba = $Rooms/RoomFaSzoba
@onready var room_labyrinth = $Rooms/RoomLabyrinth
@onready var room_hallway_front = $Rooms/RoomHallwayFront
@onready var room_hallway_left = $Rooms/RoomHallwayLeft
@onready var room_hallway_right = $Rooms/RoomHallwayRight
@onready var room_luxury = $Rooms/RoomLuxury
@onready var room_math_1 = $Rooms/RoomMath1
@onready var room_math_2 = $Rooms/RoomMath2
@onready var room_garage = $Rooms/RoomGarage
@onready var room_plant = $Rooms/RoomPlant
@onready var room_hallway_mega = $Rooms/RoomHallwayMega

const save_file_path = "user://rk.json"
#const save_file_path = "user://rk_demo_3.json"	
var save_data = {
	"days": 1,
	"room_start_lock": false,
	"room_plush_lock": false,
	"room_math_1_lock": false,
	"room_rest_lock": false,
	"room_kings_bed_lock": false,
	"room_math_2_lock": false,
	"room_mini_buildings_lock": false,
	"room_train_lock": false,
	"room_candles_lock": false,
	"room_library_lock": false,
	"room_gingerbread_lock": false,
	
	"room_luxury_drafted": false,
	"tarots": [],
	"paper_pieces": [false, false, false, false],
	"tetris_solved": [false, false, false, false, false]
}

# rooms
var rng
var rooms = {}
var rooms_rnd = []
var rooms_used = []
var room_total_weights = 0

# resources
var days = 1
var steps_default = 25
var steps = 25
var candies = 0
var candies_default = 0
var keys = 0
var keys_default = 0
var dices = 5
var dices_default = 5

# preload
const door_scene = preload("door.tscn")

func _ready() -> void:
	player_starting_pos = player.position
	rng = RandomNumberGenerator.new()
	rooms = {
		room_trees.room_name: room_trees,
		room_gingerbread.room_name: room_gingerbread,
		room_train.room_name: room_train,
		room_candles.room_name: room_candles,
		room_rest.room_name: room_rest,
		room_red_button.room_name: room_red_button,
		room_workshop.room_name: room_workshop,
		room_reverse.room_name: room_reverse,
		room_reverse.room_name: room_reverse,
		room_bonfire.room_name: room_bonfire,
		room_snowman.room_name: room_snowman,
		room_mini_buildings.room_name: room_mini_buildings,
		room_plush.room_name: room_plush,
		room_christmas_tree.room_name: room_christmas_tree,
		room_hoember_moki.room_name: room_hoember_moki,
		room_shop_candies.room_name: room_shop_candies,
		room_shop_keys.room_name: room_shop_keys,
		room_shop_dices.room_name: room_shop_dices,
		room_library.room_name: room_library,
		room_shop_snow.room_name: room_shop_snow,
		room_tetris.room_name: room_tetris,
		room_kings_bed.room_name: room_kings_bed,
		room_casino.room_name: room_casino,
		room_fa_szoba.room_name: room_fa_szoba,
		room_labyrinth.room_name: room_labyrinth,
		room_hallway_front.room_name: room_hallway_front,
		room_hallway_left.room_name: room_hallway_left,
		room_hallway_right.room_name: room_hallway_right,
		room_luxury.room_name: room_luxury,
		room_math_1.room_name: room_math_1,
		room_math_2.room_name: room_math_2,
		room_garage.room_name: room_garage,
		room_plant.room_name: room_plant,
		room_hallway_mega.room_name: room_hallway_mega,
	}
	for room_name in rooms:
		room_total_weights = room_total_weights + rooms[room_name].rarity
		for i in rooms[room_name].rarity:
			rooms_rnd.append(room_name)

func _process(_delta: float) -> void:
	game_ui.update(days, steps, candies, keys, dices)
	if Input.is_action_just_pressed("menu"):
		if tarot_ui.visible:
			tarot_ui.hide_ui()
		else:
			tarot_ui.show_ui()
	elif Input.is_action_just_pressed("map"):
		if blueprint_ui.visible:
			blueprint_ui.hide_ui()
		else:
			blueprint_ui.show_ui()

func add_steps(s: int):
	steps += s	
	if steps <= 0:
		show_new_day_ui()

func show_new_day_ui():
	new_day_ui.new_day(days)

func add_keys(k: int):
	keys += k

func add_candies(c: int):
	candies += c

func add_dices(d: int):
	dices += d

func new_day():
	room_ui.disable()
	room_tetris.on_call_it_a_day(rooms.values())
	steps = steps_default
	keys = keys_default
	candies = candies_default
	dices = dices_default
	days = days + 1
	player.position = player_starting_pos
	rooms_used = []
	for room_name in rooms:
		rooms[room_name].reset()
	var doors = get_tree().get_nodes_in_group("door")
	for door in doors:
		door.reset()
	var rooms_to_draw = rooms.values()
	rooms_to_draw.append(room_start)
	blueprint_ui.draw_rooms(rooms_to_draw)
	save()

func save_and_quit():
	new_day()
	get_tree().quit()

# rooms
func select_room(place: Vector2, entry_direction: Room.EntryDirection) -> void:
	var rooms_used_tmp = []
	for roomUsed in rooms_used:
		rooms_used_tmp.append(roomUsed)

	var room_used_weight = rooms_used_total_weight()
	var roomsNr = room_total_weights - room_used_weight
	var rnd1 = rng.randi_range(0, roomsNr-1)
	var room_name_1 = random_room(rnd1, rooms_used_tmp)
	rooms_used_tmp.append(room_name_1)

	roomsNr = roomsNr - rooms[room_name_1].rarity
	var rnd2 = rng.randi_range(0, roomsNr-1)
	var room_name_2 = random_room(rnd2, rooms_used_tmp)
	rooms_used_tmp.append(room_name_2)

	roomsNr = roomsNr - rooms[room_name_2].rarity
	var rnd3 = rng.randi_range(0, roomsNr-1)
	var room_name_3 = random_room(rnd3, rooms_used_tmp)

	room_ui.select_room(place, rooms[room_name_1], rooms[room_name_2], rooms[room_name_3], entry_direction)

func random_room(n: int, rUsed: Array):
	var m = 0
	for room_name in rooms_rnd:
		if room_name in rUsed:
			continue
		if m==n:
			return room_name
		m = m + 1

func rooms_used_total_weight():
	var weight = 0
	for room_name in rooms_used:
		weight = weight + rooms[room_name].rarity
	return weight

func spawn_room(place: Vector2, room: Room, entry_direction: Room.EntryDirection) -> void:
	candies -= room.candy_cost
	rooms_used.append(room.room_name)
	room.spawn(place, entry_direction)

	var rooms_to_draw = rooms.values()
	rooms_to_draw.append(room_start)
	blueprint_ui.draw_rooms(rooms_to_draw)
	
	var r_nr = 0
	for room_name in rooms:
		if rooms[room_name].spawned():
			r_nr = r_nr + 1
	if r_nr == 24:
		tarot_ui.new_tarot(12)

	for door in get_tree().get_nodes_in_group("door"):
		door.on_room_spawn(rooms_to_draw)

func save():
	var save_file = FileAccess.open(save_file_path, FileAccess.WRITE)
	save_data.days = days

	# collectables 	
	save_data.tarots = tarot_ui.tarots_found
	save_data.paper_pieces = room_reverse.paper_pieces
	save_data.tetris_solved = room_tetris.tetris_solved

	# locks
	save_data.room_start_lock = room_start.lock_solved
	save_data.room_plush_lock = room_plush.lock_solved
	save_data.room_math_1_lock = room_math_1.lock_solved
	save_data.room_rest_lock = room_rest.lock_solved
	save_data.room_kings_bed_lock = room_kings_bed.lock_solved
	save_data.room_math_2_lock = room_math_2.lock_solved
	save_data.room_mini_buildings_lock = room_mini_buildings.lock_solved
	save_data.room_train_lock = room_train.lock_solved
	save_data.room_candles_lock = room_candles.lock_solved
	save_data.room_library_lock = room_library.lock_solved
	save_data.room_gingerbread_lock = room_gingerbread.lock_solved
	
	save_data.room_luxury_drafted = room_luxury.drafted

	save_file.store_var(save_data.duplicate())
	save_file.close()

func load_save():
	if !FileAccess.file_exists(save_file_path):
		return
	var save_file = FileAccess.open(save_file_path, FileAccess.READ)
	var data = save_file.get_var()
	save_file.close()

	var save_d = data.duplicate()
	days = save_d.days

	# collectables
	tarot_ui.render(save_d.tarots)
	room_reverse.paper_pieces = save_d.paper_pieces
	room_tetris.load(save_d.tetris_solved)

	# locks
	room_start.solve_lock(save_d.room_start_lock)
	room_plush.solve_lock(save_d.room_plush_lock)
	room_math_1.solve_lock(save_d.room_math_1_lock)
	room_rest.solve_lock(save_d.room_rest_lock)
	room_kings_bed.solve_lock(save_d.room_kings_bed_lock)
	room_math_2.solve_lock(save_d.room_math_2_lock)
	room_mini_buildings.solve_lock(save_d.room_mini_buildings_lock)
	room_train.solve_lock(save_d.room_train_lock)
	room_candles.solve_lock(save_d.room_candles_lock)
	room_library.solve_lock(save_d.room_library_lock)
	room_gingerbread.solve_lock(save_d.room_gingerbread_lock)
	
	room_luxury.draft(save_d.room_luxury_drafted)

func start(load_save: bool):
	game_ui.visible = true
	player.capture_mouse()
	room_start.spawn(Vector2(0,2), Room.EntryDirection.DOWN)

	if !load_save:
		return
	load_save()

func is_tarot_found(tarot_nr: int):
	return tarot_ui.is_found(tarot_nr)

func red_button_pushed():
	steps = 5
	candies = 0
	dices = 0
	keys = 0
	var red_rooms = 0
	for room_name in rooms:
		var room = rooms[room_name]
		if room.room_color == Room.RoomColor.RED and room.spawned():
			red_rooms = red_rooms + 1
	return red_rooms >= 4

func get_neighbor_rooms(place: Vector2):
	var p1 = place + Vector2(0,1)
	var p2 = place + Vector2(1,0)
	var p3 = place + Vector2(0,-1)
	var p4 = place + Vector2(-1,0)
	var n_rooms = []
	for room_name in rooms:
		if rooms[room_name].place == p1 || rooms[room_name].place == p2 || rooms[room_name].place == p3 || rooms[room_name].place == p4:
			n_rooms.append(rooms[room_name])

	return n_rooms
