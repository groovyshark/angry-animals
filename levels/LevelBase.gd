class_name Bird extends Node2D

const BIRD = preload("res://entities/bird/Bird.tscn")

@onready var bird_spawn: Marker2D = $BirdSpawn

#region Inherited

func _enter_tree() -> void:
	SignalHub.on_bird_died.connect(_spawn_bird)

func _ready() -> void:
	_spawn_bird()

#endregion

#region Class Methods

func _spawn_bird() -> void:
	var bird = BIRD.instantiate()
	bird.position = bird_spawn.position
	
	add_child(bird)

#endregion
