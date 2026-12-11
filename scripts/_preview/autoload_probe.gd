extends Node
## Временный пробник: проверяет, видит ли запущенная из редактора игра
## автолоады SceneChanger/DialogueUI и компилируется ли door.gd.

func _ready() -> void:
	print("PROBE root children: ", get_tree().root.get_children())
	print("PROBE SceneChanger node: ", get_node_or_null("/root/SceneChanger"))
	print("PROBE DialogueUI node: ", get_node_or_null("/root/DialogueUI"))
	var door_script: Resource = load("res://scripts/world/door.gd")
	print("PROBE door.gd loaded: ", door_script)
	if door_script is GDScript:
		print("PROBE door.gd can_instantiate: ", (door_script as GDScript).can_instantiate())
	var box_script: Resource = load("res://scripts/dialogue/dialogue_box.gd")
	print("PROBE dialogue_box.gd can_instantiate: ", box_script != null and (box_script as GDScript).can_instantiate())
	var room: Node = load("res://scenes/rooms/CaveEntrance.tscn").instantiate()
	for child in room.get_children():
		if child is Area2D:
			print("PROBE door node '", child.name, "' script=", child.get_script())
	room.free()
	print("PROBE done")
