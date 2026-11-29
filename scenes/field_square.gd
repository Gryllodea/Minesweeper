class_name FieldSquare
extends TextureButton

const SIZE: float = 16.0

@export var image_plain: Texture2D
@export var image_pressed: Texture2D
@export var image_flag: Texture2D
@export var image_flag_pressed: Texture2D
@export var image_bomb: Texture2D
@export var image_bomb_fail: Texture2D
@export var image_clear: Dictionary[int, Texture2D]

var pos: Vector2i = Vector2i(-1, -1)
var flagged: bool = false
var bomb: bool = false
var neighboring_bombs: int = 0

signal revealed(pos: Vector2i)

func _ready() -> void:
	set_texture_normal(image_plain)
	set_texture_pressed(image_pressed)

func _gui_input(event: InputEvent) -> void:
	if not disabled and event is InputEventMouseButton \
		and not event.pressed and is_hovered():
		match event.get_button_index():
			MOUSE_BUTTON_LEFT:
				process_left_click()
			MOUSE_BUTTON_RIGHT:
				process_right_click()

func process_left_click() -> void:
	if flagged:
		return
	reveal()
	if get_bomb():
		set_texture_disabled(image_bomb_fail)

func process_right_click() -> void:
	if flagged:
		unflag()
	else:
		flag()

func reveal() -> void:
	if bomb:
		set_texture_disabled(image_bomb)
	else:
		set_texture_disabled(image_clear[neighboring_bombs])
	disabled = true
	revealed.emit(pos)

func unflag() -> void:
	flagged = false
	set_texture_normal(image_plain)
	set_texture_pressed(image_pressed)

func flag() -> void:
	flagged = true
	set_texture_normal(image_flag)
	set_texture_pressed(image_flag_pressed)

func set_bomb(value: bool) -> void:
	bomb = value

func get_bomb() -> bool:
	return bomb
