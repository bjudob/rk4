extends Room

@onready var tetris_0_l = $tetris_l
@onready var tetris_1_z = $tetris_z
@onready var tetris_2_box = $tetris_box
@onready var tetris_3_line = $tetris_line
@onready var tetris_4_t = $tetris_t

var tetris_solved = [false, false, false, false, false]

func _ready():
	super._ready()
	update_tetris()

func on_call_it_a_day(rooms):
	var room_places = []
	for room in rooms:
		if !room.spawned():
			continue
		room_places.append(room.place)
	if len(room_places) != 3:
		return
	
	# 1 - L
	if arrays_equal(room_places, [Vector2(0,3), Vector2(1,2), Vector2(2,2)]):
		tetris_solved[0] = true
	
	update_tetris()

func update_tetris():
	var red = StandardMaterial3D.new()
	red.albedo_color = Color.RED
	var green = StandardMaterial3D.new()
	green.albedo_color = Color.RED
	
	if tetris_solved[0]:
		tetris_0_l.get_children()[0].material_override = green
	else:
		tetris_0_l.get_children()[0].material_override = red
		
	if tetris_solved[1]:
		tetris_1_z.get_children()[0].material_override = green
	else:
		tetris_1_z.get_children()[0].material_override = red
		
	if tetris_solved[2]:
		tetris_2_box.get_children()[0].material_override = green
	else:
		tetris_2_box.get_children()[0].material_override = red
		
	if tetris_solved[3]:
		tetris_3_line.get_children()[0].material_override = green
	else:
		tetris_3_line.get_children()[0].material_override = red
		
	if tetris_solved[4]:
		tetris_4_t.get_children()[0].material_override = green
	else:
		tetris_4_t.get_children()[0].material_override = red

func load(t_s):
	tetris_solved = t_s
	update_tetris()

func arrays_equal(a: Array, b: Array) -> bool:
	var are_equal = a[0] in b and a[1] in b and a[2] in b
	return are_equal
