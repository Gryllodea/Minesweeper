class_name Smiley
extends TextureButton

@export var smiley_default: Texture2D
@export var smiley_pressed: Texture2D
@export var smiley_pog: Texture2D
@export var smiley_win: Texture2D
@export var smiley_lose: Texture2D

func _ready() -> void:
	set_default_face()
	set_texture_pressed(smiley_pressed)

func _on_pressed() -> void:
	set_default_face()

func set_default_face() -> void:
	set_texture_normal(smiley_default)

func set_pog_face() -> void:
	set_texture_normal(smiley_pog)

func set_win_face() -> void:
	set_texture_normal(smiley_win)

func set_lose_face() -> void:
	set_texture_normal(smiley_lose)
