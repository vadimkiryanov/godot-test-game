extends Node
## Временная сцена для визуальной проверки диалогового окна.
##
## Намеренно не отправляет события ввода: захват кадров Ziva в этой среде
## падает, если за кадр проходят InputEvent'ы. Поэтому диалог открывается
## прямым вызовом Npc.interact() — тот же путь, что и при нажатии Z.

func _ready() -> void:
	var main: Node = load("res://scenes/main/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().physics_frame

	var player: Node2D = main.get_node("Player") as Node2D
	var flower: Npc = main.get_node("Flower") as Npc
	player.global_position = Vector2(118, 428)
	await get_tree().physics_frame

	flower.interact(player)
