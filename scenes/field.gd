class_name Field
extends GridContainer

@export var button_scene: PackedScene
@export var timer: Timer

const SQUARES: String = "squares"

var field_size: Vector2i
var squares_to_open: Array[Vector2i] = []
var empty_squares: int = 0

enum GameResult {
	WIN,
	LOSS,
	TIMEOUT,
}

signal pressed
signal released
signal flagged
signal unflagged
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
			square.flagged.connect(flagged.emit)
			square.unflagged.connect(unflagged.emit)
			add_child(square)
			square.add_to_group(SQUARES)
	
	for i in field_size.x:
		for j in field_size.y:
			var pos: Vector2i = Vector2i(i, j)
			var square: FieldSquare = get_square(pos)
			var bomb_count: int = 0
			
			for neighbor in get_neighbors(pos):
				if get_square(neighbor).get_bomb():
					bomb_count += 1
			square.set_neighboring_bombs(bomb_count)

func clear_field() -> void:
	end_cascade_reveal()
	
	var squares: Array[Node] = get_tree().get_nodes_in_group(SQUARES)
	
	for square in squares:
		remove_child(square)
		square.queue_free()
	
	set_field_size(Vector2i(0, 0))

func get_square(pos: Vector2i) -> FieldSquare:
	return get_tree().get_nodes_in_group(SQUARES)[pos.x * field_size.y + pos.y]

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
	var square: FieldSquare = get_square(pos)
	
	if square.get_bomb():
		lose()
		return
	
	empty_squares -= 1
	if empty_squares == 0:
		win()
		return
	
	if square.get_neighboring_bombs() > 0:
		return
	
	# as a workaround because we block _gui_input
	# before one can release the mouse button
	released.emit()
	squares_to_open.append_array(get_neighbors(pos).filter( \
	func(elem) -> bool: return not get_square(elem).get_bomb() \
	))
	if timer.is_stopped():
		start_cascade_reveal()

func win() -> void:
	set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_DISABLED)
	get_tree().call_group(SQUARES, "flag")
	finished.emit(GameResult.WIN)

func lose() -> void:
	set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_DISABLED)
	
	var squares: Array[Node] = get_tree().get_nodes_in_group(SQUARES)
	for square in squares:
		if square.get_bomb():
			square.disable()
	
	finished.emit(GameResult.LOSS)

func start_cascade_reveal() -> void:
	set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_DISABLED)
	timer.start()

func end_cascade_reveal() -> void:
	timer.stop()
	set_mouse_behavior_recursive(MouseBehaviorRecursive.MOUSE_BEHAVIOR_INHERITED)

func _on_timer_timeout() -> void:
	if squares_to_open.is_empty():
		end_cascade_reveal()
		return
	
	var squares: Array[Vector2i]
	squares.append_array(squares_to_open)
	squares_to_open.clear()
	
	for pos in squares:
		get_square(pos).reveal()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
		and event.get_button_index() == MOUSE_BUTTON_LEFT:
		if event.pressed:
			pressed.emit()
		else:
			released.emit()
