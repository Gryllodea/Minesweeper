class_name Game
extends Node2D

@export var camera: Camera2D
@export var frame: PanelContainer
@export var field: Field

var x: int = 10
var y: int = 20
var bombs: int = 30

func _ready() -> void:
	get_window().unresizable = true
	start()

func start() -> void:
	field.populate_field(Vector2i(x, y), bombs)
	var new_size: Vector2i = Vector2i((y * 16 + 20) * camera.zoom.x, \
		(x * 16 + 20) * camera.zoom.y)
	get_window().set_content_scale_size(new_size)
	get_window().size = new_size
	var tmp := x
	x = y
	y = tmp

func _on_field_finished(result: Field.GameResult) -> void:
	if result == Field.GameResult.WIN:
		print("You won!")
	else:
		print("F")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		start()
