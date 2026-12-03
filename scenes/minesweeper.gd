class_name Game
extends Node2D

@export var camera: Camera2D
@export var frame: PanelContainer
@export var field: Field
@export var smiley: TextureButton
@export var bomb_display: Display
@export var timer_display: Display
@export var timer: Timer

var x: int = 10
var y: int = 20
var bombs: int = 30
var remaining_bombs: int
var time: int
var ongoing_game: bool = false

func _ready() -> void:
	get_window().unresizable = true
	start()

func start() -> void:
	field.populate_field(Vector2i(x, y), bombs)
	set_remaining_bombs(bombs)
	set_time(0)
	ongoing_game = true

func set_remaining_bombs(num: int) -> void:
	remaining_bombs = num
	bomb_display.set_number(remaining_bombs)

func set_time(num: int) -> void:
	time = num
	timer_display.set_number(time)

func _on_field_finished(result: Field.GameResult) -> void:
	ongoing_game = false
	timer.stop()
	if result == Field.GameResult.WIN:
		set_remaining_bombs(0)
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
		if timer.is_stopped():
			timer.start()
		smiley.set_default_face()

func _on_field_flagged() -> void:
	set_remaining_bombs(remaining_bombs - 1)

func _on_field_unflagged() -> void:
	set_remaining_bombs(remaining_bombs + 1)

func _on_game_timer_timeout() -> void:
	set_time(time + 1)
