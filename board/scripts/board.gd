@tool
class_name Board
extends Node2D

signal unit_placed(piece: UnitPiece)
signal unit_removed(piece: UnitPiece)

@export var grid_size: Vector2i = Vector2i(6, 5):
	set(value):
		grid_size = value
		queue_redraw()

@export var cell_size: int = 80:
	set(value):
		cell_size = value
		queue_redraw()

@export var unit_piece_scene: PackedScene
@export var units_container: Node2D

var grid_state: Dictionary = {} # Vector2i -> UnitPiece
var is_setup_phase: bool = true:
	set(value):
		is_setup_phase = value
		_update_pieces_draggability()
		queue_redraw()

func _draw() -> void:
	# Highlight bottom-half player deployment zone during Setup
	if is_setup_phase:
		var start_row := get_player_deploy_start_row()
		var zone_rect := Rect2(
			0,
			start_row * cell_size,
			grid_size.x * cell_size,
			(grid_size.y - start_row) * cell_size
		)
		draw_rect(zone_rect, Color(0.2, 0.5, 1.0, 0.12), true)

	for x in range(grid_size.x + 1):
		draw_line(Vector2(x * cell_size, 0), Vector2(x * cell_size, grid_size.y * cell_size), Color.DIM_GRAY, 2.0)
	for y in range(grid_size.y + 1):
		draw_line(Vector2(0, y * cell_size), Vector2(grid_size.x * cell_size, y * cell_size), Color.DIM_GRAY, 2.0)

## Bottom half of the board (e.g., rows 3 and 4 on a 5-row board, or rows 2..4)
func get_player_deploy_start_row() -> int:
	return ceili(grid_size.y / 2.0)

func world_to_grid(world_pos: Vector2) -> Vector2i:
	var local_pos := to_local(world_pos)
	return Vector2i(floori(local_pos.x / cell_size), floori(local_pos.y / cell_size))

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * cell_size + cell_size / 2.0, grid_pos.y * cell_size + cell_size / 2.0)

func is_in_bounds(grid_pos: Vector2i) -> bool:
	return grid_pos.x >= 0 and grid_pos.x < grid_size.x and grid_pos.y >= 0 and grid_pos.y < grid_size.y

func is_valid_and_empty(grid_pos: Vector2i) -> bool:
	return is_in_bounds(grid_pos) and not grid_state.has(grid_pos)

func is_valid_player_deploy(grid_pos: Vector2i) -> bool:
	return is_valid_and_empty(grid_pos) and grid_pos.y >= get_player_deploy_start_row()

func try_place_unit(data: UnitData, faction: UnitData.Faction, grid_pos: Vector2i) -> UnitPiece:
	if faction == UnitData.Faction.PLAYER:
		if not is_valid_player_deploy(grid_pos):
			return null
	elif not is_valid_and_empty(grid_pos):
		return null

	var piece: UnitPiece = unit_piece_scene.instantiate()
	units_container.add_child(piece)
	piece.setup(data, faction)
	piece.grid_pos = grid_pos
	piece.position = grid_to_world(grid_pos)
	piece.set_draggable(is_setup_phase)
	piece.died.connect(_on_piece_died)

	grid_state[grid_pos] = piece
	unit_placed.emit(piece)
	return piece

func move_unit(from_pos: Vector2i, to_pos: Vector2i) -> bool:
	if not grid_state.has(from_pos) or not is_valid_and_empty(to_pos):
		return false

	var piece: UnitPiece = grid_state[from_pos]
	grid_state.erase(from_pos)
	grid_state[to_pos] = piece
	piece.grid_pos = to_pos
	piece.position = grid_to_world(to_pos)
	return true

func remove_unit(grid_pos: Vector2i, free_node: bool = true) -> UnitPiece:
	if not grid_state.has(grid_pos):
		return null

	var piece: UnitPiece = grid_state[grid_pos]
	grid_state.erase(grid_pos)
	unit_removed.emit(piece)
	if free_node and is_instance_valid(piece):
		piece.queue_free()
	return piece

func clear_board() -> void:
	for pos in grid_state.keys():
		remove_unit(pos, true)
	grid_state.clear()

func _on_piece_died(piece: UnitPiece) -> void:
	remove_unit(piece.grid_pos, true)

func _update_pieces_draggability() -> void:
	for pos in grid_state:
		var piece: UnitPiece = grid_state[pos]
		if is_instance_valid(piece):
			piece.set_draggable(is_setup_phase)
