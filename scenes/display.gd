class_name Display
extends HBoxContainer

@export var digit1: DisplayDigit
@export var digit2: DisplayDigit
@export var digit3: DisplayDigit

func _ready() -> void:
	clear()

func clear() -> void:
	set_value([10, 10, 10])

func set_number(num: int) -> void:
	if num < -99:
		num = -99
	elif num > 999:
		num = 999
	
	var first_digit: int
	if num < 0:
		first_digit = -1
		num = -num % 100
	else:
		@warning_ignore("integer_division")
		first_digit = num / 100
		num = num % 100
	
	@warning_ignore("integer_division")
	set_value([first_digit, num / 10, num % 10])

func set_value(digits: Array[int]) -> void:
	digit1.set_digit(digits[0])
	digit2.set_digit(digits[1])
	digit3.set_digit(digits[2])
