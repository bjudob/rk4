extends Node3D

@onready var meow = $AudioStreamPlayer3D
@onready var victoryMusic = $VictoryMusic
@onready var tarot_ui = get_tree().get_nodes_in_group("tarot_ui")[0]

var victory = false

func _ready() -> void:
	meow.play()


func _on_audio_stream_player_3d_finished() -> void:
	if !victory:
		meow.play()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if !body.is_in_group("player"):
		return
	if victory:
		return
	for found in tarot_ui.tarots_found:
		if !found:
			return
	victory = true
	victoryMusic.play()
	$"../blue_crown".visible=true

func solve_lock(solved: bool):
	$Lock.solve()
