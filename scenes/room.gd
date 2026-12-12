class_name Room
extends Node3D

@export var room_name: String = "noname"
@export var room_color: RoomColor = RoomColor.BLUE
@export var wall_type: Walls.Type = Walls.Type.ALL
@export var image: Texture2D = load("res://assets/room_icons/tree.png")
@export var rarity: int = 99
@export var candy_cost = 0
@export var manual_tarot_unlock = false

@onready var game = get_tree().get_nodes_in_group("game")[0]
@onready var room_00 = get_tree().get_nodes_in_group("room_00_pos")[0]

@onready var painting1 = get_node_or_null("Painting1")
@onready var painting2 = get_node_or_null("Painting2")

@onready var lock = get_node_or_null("Lock")
@onready var tarot = get_node_or_null("Tarot")

var entry_direction = EntryDirection.DOWN

enum RoomColor {
	BLUE,
	RED,
	YELLOW,
	WHITE,
	BROWN,
	PURPLE,
}

enum EntryDirection {
	LEFT,
	RIGHT,
	DOWN,
	UP,
}

const WALLS_SCENE = preload("res://scenes/walls.tscn")
var walls

var place = Vector2(-1,-1)
var room_0_place = Vector3(-1,-1,-1)
var lock_solved = false

# room effect
var is_burning = false
var is_reversed = false


func _ready() -> void:
	position.y = -100
	room_0_place = room_00.global_position
	
	# add walls
	walls = WALLS_SCENE.instantiate()
	add_child(walls)
	walls.set_type(wall_type)
	
	# setup lock
	if lock!=null and !lock.solved:
		tarot.disable()

func _process(_delta: float) -> void:
	if tarot!=null and game.is_tarot_found(tarot.number):
		tarot.disable()

func spawn(spawn_place: Vector2, direction: EntryDirection) -> void:
	entry_direction = direction
	visible = true
	place = spawn_place
	# hanyadik sor
	global_position.z = room_0_place.z - 11 * place.x
	# hanyadik a sorban
	global_position.x = room_0_place.x + 11 * place.y
	global_position.y = 0
	# honnan nyitjuk ki
	if direction == EntryDirection.DOWN:
		pass
	elif direction == EntryDirection.UP:
		rotation_degrees.y = 180
	elif direction == EntryDirection.LEFT:
		rotation_degrees.y = -90
	elif direction == EntryDirection.RIGHT:
		rotation_degrees.y = 90
	on_spawn()
	

func spawned() -> bool:
	return place.x!=-1 and place.y!=-1
	
func reset():
	if is_reversed:
		flip_room()
	is_burning = false
	is_reversed = false
	rotation_degrees.z = 0
	rotation_degrees.y = 0
	visible = false
	position.y = -100
	place = Vector2(-1,-1)
	reset_interactables()
	update_tarot()

func set_paintings(t1: Texture, t2: Texture):
	painting1.texture = t1
	painting2.texture = t2
		
func solve_lock(solved: bool):
	if !solved:
		return
	lock_solved = true
	lock.solve()
	update_tarot()

# spawn bonuses
func on_spawn():
	pass

func update_tarot():
	if tarot == null:
		return

	if game.is_tarot_found(tarot.number):
		tarot.disable()
	elif manual_tarot_unlock:
		tarot.disable()
	elif lock != null and !lock_solved:
		tarot.disable()
	else:
		tarot.enable()
		
# room effects
func burn():
	is_burning = true
	
func reverse():
	if not is_reversed:
		flip_room()

func flip_room():
	var center = Vector3(0, 3, 0)
	var pivot = to_global(center)

	var t = transform
	t.basis.y = -t.basis.y
	transform = t

	global_position += pivot - to_global(center)

	is_reversed = not is_reversed
	
func reset_interactables():
	for c1 in get_children():
		if is_instance_of(c1, Interactable):
			c1.reset()
		for c2 in c1.get_children():
			if is_instance_of(c2, Interactable):
				c2.reset()
			for c3 in c2.get_children():
				if is_instance_of(c3, Interactable):
					c3.reset()
