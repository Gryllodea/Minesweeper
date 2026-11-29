class_name Field
extends GridContainer

@export var button_scene: PackedScene

@onready var timer: Timer = $Timer

var field_size: Vector2i
var lost: bool = false
var squares_to_open: Array[Vector2i] = []
var empty_squares: int = 0

enum GameResult {
	WIN,
	LOSS,
	TIMEOUT,
}

signal finished(result: GameResult)

func set_field_size(new_field_size: Vector2i) -> void:
	field_size = new_field_size
	columns = max(field_size.y, 1)

func get_field_size() -> Vector2i:
	return field_size

func populate_field(new_field_size: Vector2i, n: int) -> void:
	clear_field()
	set_field_size(new_field_size)
	var total: int = field_size.x * field_size.y
	var bombs: int = min(n, total - 1)
	empty_squares = total - bombs
	
	for i in field_size.x:
		for j in field_size.y:
			var square: FieldSquare = button_scene.instantiate()
			square.pos = Vector2i(i, j)
			if (randi() % total) < bombs:
				square.set_bomb(true)
				bombs -= 1
			else:
				square.set_bomb(false)
			total -= 1
			square.revealed.connect(_on_square_revealed)
			add_child(square)
	
	for i in field_size.x:
		for j in field_size.y:
			var pos: Vector2i = Vector2i(i, j)
			var square: FieldSquare = get_square(pos)
			for neighbor in get_neighbors(pos):
				if get_square(neighbor).get_bomb():
					square.neighboring_bombs += 1

func clear_field() -> void:
	var squares: Array[Node] = get_children()
	squares.pop_front()
	for square in squares:
		remove_child(square)
		square.queue_free()
	timer.stop()
	set_field_size(Vector2i(0, 0))
	lost = false
	set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_INHERITED)

func get_square(pos: Vector2i) -> FieldSquare:
	return get_children()[pos.x * field_size.y + pos.y + 1]

func get_neighbors(pos: Vector2i) -> Array[Vector2i]:
	var neighbors: Array[Vector2i] = []
	
	if pos.x > 0:
		neighbors.append(Vector2i(pos.x - 1, pos.y))
		if pos.y > 0:
			neighbors.append(Vector2i(pos.x - 1, pos.y - 1))
		if pos.y + 1 < field_size.y:
			neighbors.append(Vector2i(pos.x - 1, pos.y + 1))
	if pos.y > 0:
		neighbors.append(Vector2i(pos.x, pos.y - 1))
	if pos.y + 1 < field_size.y:
		neighbors.append(Vector2i(pos.x, pos.y + 1))
	if pos.x + 1 < field_size.x:
		neighbors.append(Vector2i(pos.x + 1, pos.y))
		if pos.y > 0:
			neighbors.append(Vector2i(pos.x + 1, pos.y - 1))
		if pos.y + 1 < field_size.y:
			neighbors.append(Vector2i(pos.x + 1, pos.y + 1))
	
	return neighbors

func _on_square_revealed(pos: Vector2i) -> void:
	empty_squares -= 1
	if not lost and (empty_squares == 0):
		finished.emit(GameResult.WIN)
		return
	
	var square: FieldSquare = get_square(pos)
	if not lost and not square.get_bomb() and square.neighboring_bombs > 0:
		return
	
	squares_to_open.append_array(get_neighbors(pos))
	if timer.is_stopped():
		set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_DISABLED)
		lost = square.get_bomb()
		timer.start()

func _on_timer_timeout() -> void:
	if squares_to_open.is_empty():
		timer.stop()
		if lost:
			finished.emit(GameResult.LOSS)
		else:
			set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_INHERITED)
		return
	
	var squares: Array[Vector2i]
	squares.append_array(squares_to_open)
	squares_to_open.clear()
	
	while not squares.is_empty():
		var square: FieldSquare = get_square(squares.pop_front())
		if not square.disabled and (lost or not square.get_bomb()):
			square.reveal()
