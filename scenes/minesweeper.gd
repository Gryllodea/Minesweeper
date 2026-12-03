class_name Game
extends Node2D

@export var camera: Camera2D
@export var frame: PanelContainer
@export var field: Field
@export var smiley: TextureButton

var x: int = 10
var y: int = 20
var bombs: int = 30
var ongoing_game: bool = false

func _ready() -> void:
	get_window().unresizable = true
	start()

func start() -> void:
	field.populate_field(Vector2i(x, y), bombs)
	ongoing_game = true
	var tmp := x
	x = y
	y = tmp

func _on_field_finished(result: Field.GameResult) -> void:
	ongoing_game = false
	if result == Field.GameResult.WIN:
		smiley.set_win_face()
	else:
		smiley.set_lose_face()

func _on_main_frame_resized() -> void:
	get_window().set_content_scale_size(frame.size)
	get_window().size = Vector2i(int(frame.size.x * camera.zoom.x), \
		int(frame.size.y * camera.zoom.y))

func _on_smiley_pressed() -> void:
	start()

func _on_field_pressed() -> void:
	if ongoing_game:
		smiley.set_pog_face()

func _on_field_released() -> void:
	if ongoing_game:
		smiley.set_default_face()
