extends Room

var drafted = false

func draft(d: bool):
	if d:
		candy_cost = 15
	else:
		candy_cost = 1
	
