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
	var tmp := x
	x = y
	y = tmp

func _on_field_finished(result: Field.GameResult) -> void:
	if result == Field.GameResult.WIN:
		print("You won!")
	else:
		print("F")

func _on_main_frame_resized() -> void:
	get_window().set_content_scale_size(frame.size)
	get_window().size = Vector2i(int(frame.size.x * camera.zoom.x), \
		int(frame.size.y * camera.zoom.y))

func _on_smiley_pressed() -> void:
	start()
