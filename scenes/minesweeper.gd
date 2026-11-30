class_name Game
extends Node2D

@onready var field: Field = $Field

func _ready() -> void:
	start()

func start() -> void:
	field.populate_field(Vector2i(10, 20), 30)

func _on_field_finished(result: Field.GameResult) -> void:
	if result == Field.GameResult.WIN:
		print("You won!")
	else:
		print("F")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		start()
