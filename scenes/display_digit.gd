class_name DisplayDigit
extends TextureRect

@export var digit_empty: Texture2D
@export var digit_0: Texture2D
@export var digit_1: Texture2D
@export var digit_2: Texture2D
@export var digit_3: Texture2D
@export var digit_4: Texture2D
@export var digit_5: Texture2D
@export var digit_6: Texture2D
@export var digit_7: Texture2D
@export var digit_8: Texture2D
@export var digit_9: Texture2D
@export var digit_minus: Texture2D

func _ready() -> void:
	set_digit(0)

func set_digit(value: int) -> void:
	match value:
		0:
			set_texture(digit_0)
		1:
			set_texture(digit_1)
		2:
			set_texture(digit_2)
		3:
			set_texture(digit_3)
		4:
			set_texture(digit_4)
		5:
			set_texture(digit_5)
		6:
			set_texture(digit_6)
		7:
			set_texture(digit_7)
		8:
			set_texture(digit_8)
		9:
			set_texture(digit_9)
		-1:
			set_texture(digit_minus)
		_:
			set_texture(digit_empty)
