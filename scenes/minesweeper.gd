class_name Game
extends Node2D

@onready var field: Field = $Field

func _ready() -> void:
	field.populate_field(Vector2i(10, 20), 30)

func _on_field_finished(result: Field.GameResult) -> void:
	if result == Field.GameResult.WIN:
		print("You won!")
	else:
		print("F")
	field.populate_field(Vector2i(10, 20), 30)
