extends Room

var drafted = false

func draft(d: bool):
	drafted = d
	candy_cost = 1 if drafted else 15

func spawn(spawn_place: Vector2, direction: EntryDirection) -> void:
	super.spawn(spawn_place, direction)
	draft(true)
