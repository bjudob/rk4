extends Room

var drafted = false

func draft(d: bool):
	if d:
		candy_cost = 1
	else:
		candy_cost = 15
	
func spawn(spawn_place: Vector2, direction: EntryDirection) -> void:
	super.spawn(spawn_place, direction)
	drafted = true
	candy_cost = 1
