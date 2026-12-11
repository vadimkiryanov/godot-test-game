class_name SpawnPoint
extends Marker2D
## Named position where the player appears when entering a room.
##
## A room looks up the marker whose [member spawn_name] matches the name
## [code]SceneChanger[/code] carries over from the door the player used.

@export var spawn_name: StringName = &"Default"
