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
var is_flagged: bool = false
var bomb: bool = false
var neighboring_bombs: int = 0

signal flagged
signal unflagged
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
	if is_flagged:
		return
	
	if get_bomb():
		set_texture_disabled(image_bomb_fail)
	reveal()

func process_right_click() -> void:
	if is_flagged:
		unflag()
	else:
		flag()

func reveal() -> void:
	if disabled:
		return
	
	disabled = true
	revealed.emit(pos)

func disable() -> void:
	disabled = true

func unflag() -> void:
	if not disabled and is_flagged:
		is_flagged = false
		set_texture_normal(image_plain)
		set_texture_pressed(image_pressed)
		unflagged.emit()

func flag() -> void:
	if not disabled and not is_flagged:
		is_flagged = true
		set_texture_normal(image_flag)
		set_texture_pressed(image_flag_pressed)
		flagged.emit()

func set_bomb(value: bool) -> void:
	bomb = value

func get_bomb() -> bool:
	return bomb

func set_neighboring_bombs(value: int) -> void:
	neighboring_bombs = value
	if bomb:
		set_texture_disabled(image_bomb)
	else:
		set_texture_disabled(image_clear[neighboring_bombs])

func get_neighboring_bombs() -> int:
	return neighboring_bombs
