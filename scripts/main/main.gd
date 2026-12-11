class_name Main
extends Room
## Первая комната игры: зал с цветами в Руинах.
##
## От обычной комнаты отличается тем, что при запуске игры (когда нет перехода
## из другой комнаты) начинает историю с чистого листа.

func _ready() -> void:
	if SceneChanger.next_spawn == &"":
		# Запуск игры, а не возврат из другой комнаты.
		GameManager.reset_flags()
		GameManager.clear_control_locks()
	super()
